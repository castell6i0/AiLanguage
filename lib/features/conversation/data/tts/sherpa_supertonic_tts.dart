// Uni's voice on Android: Supertonic (sherpa-onnx) from the model in the APK, played by AudioTrack; the phone's own voice only if it fails.
import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import '../../../settings/data/settings_store.dart';
import '../../domain/services/text_to_speech_service.dart';
import '../model_files.dart';
import 'native_tts.dart';

class SherpaSupertonicTts implements TextToSpeechService {
  SherpaSupertonicTts(this._voice) : _worker = _start() {
    _worker.then<void>((_) {}, onError: (Object e) => debugPrint('tts: $e'));
  }

  static const _player = MethodChannel('ailanguage/pcm');

  final UniVoice Function() _voice;
  final Future<SendPort> _worker;
  final _fallback = NativeTts();
  var _turn = 0;

  @override
  Future<void> speak(String text) async {
    final parts = sentencesOf(text);
    if (parts.isEmpty) return;
    final turn = ++_turn;
    final speaker = switch (_voice()) { UniVoice.male => 9, UniVoice.female => 1 };
    var spoken = 0;
    Future<(Float32List, int)>? next;
    try {
      // Waits for Uni's own voice to finish loading rather than switching voices mid-conversation.
      final worker = await _worker.timeout(const Duration(seconds: 8));
      if (turn != _turn) return;
      next = _say(worker, parts.first, speaker);
      for (var i = 0; i < parts.length; i++) {
        final (samples, rate) = await next!;
        if (turn != _turn) return;
        if (i + 1 < parts.length) next = _say(worker, parts[i + 1], speaker);
        await _player
            .invokeMethod<void>('play', {'samples': samples, 'rate': rate})
            .timeout(Duration(milliseconds: 2000 + samples.length * 1000 ~/ rate));
        spoken = i + 1;
      }
    } catch (e) {
      debugPrint('tts: $e');
      next?.ignore();
      if (turn != _turn) return;
      await _player.invokeMethod<void>('stop').catchError((_) {});
      await _fallback.speak(parts.skip(spoken).join(' '));
    }
  }

  @override
  Future<void> stop() async {
    _turn++;
    await _player.invokeMethod<void>('stop').catchError((_) {});
    await _fallback.stop();
  }

  /// Uni's reply split into sentences, so the first one plays while the next is generated.
  @visibleForTesting
  static List<String> sentencesOf(String text) => [
    for (final s in text.split(RegExp(r'(?<=[.!?])\s+'))) if (s.trim().isNotEmpty) s.trim(),
  ];

  /// Supertonic speaks at about -28 dBFS: raise each sentence until its peak is 0.9, at most x8 so near-silence stays quiet.
  @visibleForTesting
  static Float32List louder(Float32List samples) {
    var peak = 0.0;
    for (final v in samples) {
      peak = max(peak, v.abs());
    }
    if (peak == 0) return samples;
    final gain = min(0.9 / peak, 8.0);
    for (var i = 0; i < samples.length; i++) {
      samples[i] *= gain;
    }
    return samples;
  }

  static Future<(Float32List, int)> _say(SendPort worker, String text, int speaker) async {
    final reply = ReceivePort();
    try {
      worker.send((text, speaker, reply.sendPort));
      final msg = await reply.first.timeout(const Duration(seconds: 10));
      if (msg is! (TransferableTypedData, int)) throw StateError('$msg');
      return (msg.$1.materialize().asFloat32List(), msg.$2);
    } finally {
      reply.close();
    }
  }

  static Future<SendPort> _start() async {
    final dir = await modelFiles('supertonic-int8-2026-03-06');
    final ready = ReceivePort();
    await Isolate.spawn(_serve, (ready.sendPort, dir), onError: ready.sendPort);
    final first = await ready.first;
    if (first is! SendPort) throw StateError('tts worker: $first');
    return first;
  }

  static void _serve((SendPort, String) args) {
    final (out, dir) = args;
    sherpa.initBindings();
    final tts = sherpa.OfflineTts(
      sherpa.OfflineTtsConfig(
        model: sherpa.OfflineTtsModelConfig(
          supertonic: sherpa.OfflineTtsSupertonicModelConfig(
            durationPredictor: '$dir/duration_predictor.int8.onnx',
            textEncoder: '$dir/text_encoder.int8.onnx',
            vectorEstimator: '$dir/vector_estimator.int8.onnx',
            vocoder: '$dir/vocoder.int8.onnx',
            ttsJson: '$dir/tts.json',
            unicodeIndexer: '$dir/unicode_indexer.bin',
            voiceStyle: '$dir/voice.bin',
          ),
          numThreads: 2,
          debug: false,
        ),
      ),
    );
    final inbox = ReceivePort();
    out.send(inbox.sendPort);
    inbox.listen((m) {
      final (text, speaker, reply) = m as (String, int, SendPort);
      try {
        final a = tts.generateWithConfig(
          text: text,
          config: sherpa.OfflineTtsGenerationConfig(sid: speaker, numSteps: 5, extra: const {'lang': 'en'}),
        );
        reply.send((TransferableTypedData.fromList([louder(a.samples)]), a.sampleRate));
      } catch (e) {
        reply.send('$e');
      }
    });
  }
}

TextToSpeechService createPlatformTts(UniVoice Function() voice) =>
    Platform.isAndroid ? SherpaSupertonicTts(voice) : NativeTts();
