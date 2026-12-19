// Speech to text on Android: Silero VAD finds the learner's voice, Moonshine (sherpa-onnx) transcribes it on the device.
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import '../../../../core/error/failure.dart';
import '../../domain/services/speech_to_text_service.dart';
import '../model_files.dart';
import 'unsupported_stt.dart';

typedef _Models = ({sherpa.OfflineRecognizer recognizer, sherpa.VoiceActivityDetector vad});

class SherpaMoonshineStt implements SpeechToTextService {
  static const _rate = 16000;

  late final _recorder = AudioRecorder();
  final _level = StreamController<double>.broadcast();
  final _silence = StreamController<void>.broadcast();
  Future<_Models>? _models;
  Future<void>? _starting;
  Future<void>? _micDone;
  sherpa.VoiceActivityDetector? _vad;
  var _ended = false;

  @override
  Future<void> warmUp() => _load();

  @override
  Future<void> start() => _starting = _begin();

  Future<void> _begin() async {
    if (!await _recorder.hasPermission()) throw const SpeechFailure(SpeechError.micDenied);
    _vad = (await _load()).vad..reset();
    _ended = false;
    final mic = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _rate,
        numChannels: 1,
        autoGain: true,
        echoCancel: true,
        noiseSuppress: true,
      ),
    );
    _micDone = mic.listen(_onChunk).asFuture<void>();
  }

  @override
  Future<String> stop() async {
    // A stop tapped while the model still loads must wait, or the mic would open after it and never close.
    await _starting?.catchError((_) {});
    _starting = null;
    await _recorder.stop();
    await _micDone?.timeout(const Duration(seconds: 1), onTimeout: () {});
    _micDone = null;
    _level.add(0);
    final vad = _vad;
    _vad = null;
    if (vad == null) return '';
    vad.flush();
    final speech = <Float32List>[];
    while (!vad.isEmpty()) {
      speech.add(vad.front().samples);
      vad.pop();
    }
    // Moonshine invents words like "You" from silence, so it only gets what Silero heard as a voice.
    if (speech.isEmpty) return '';
    final recognizer = (await _load()).recognizer;
    final stream = recognizer.createStream();
    try {
      stream.acceptWaveform(samples: Float32List.fromList([for (final s in speech) ...s]), sampleRate: _rate);
      recognizer.decode(stream);
      return recognizer.getResult(stream).text.trim();
    } finally {
      stream.free();
    }
  }

  @override
  Stream<double> get level => _level.stream;

  @override
  Stream<void> get silence => _silence.stream;

  void _onChunk(Uint8List bytes) {
    final samples = samplesOf(bytes);
    _level.add(levelOf(samples));
    final vad = _vad;
    if (vad == null) return;
    vad.acceptWaveform(samples);
    if (!_ended && !vad.isEmpty() && !vad.isDetected()) {
      _ended = true;
      _silence.add(null);
    }
  }

  static double levelOf(Float32List samples) {
    if (samples.isEmpty) return 0;
    var sum = 0.0;
    for (final v in samples) {
      sum += v * v;
    }
    return min(1, sqrt(sum / samples.length) * 8);
  }

  static Float32List samplesOf(Uint8List pcm) {
    final data = ByteData.sublistView(pcm);
    return Float32List.fromList([for (var i = 0; i + 1 < pcm.length; i += 2) data.getInt16(i, Endian.little) / 32768]);
  }

  Future<_Models> _load() => _models ??= _create().catchError((Object e) {
    _models = null;
    throw SpeechFailure(SpeechError.modelLoad, '$e');
  });

  static Future<_Models> _create() async {
    final vadDir = await modelFiles('silero-vad');
    final dir = await modelFiles('moonshine-tiny-en-2026-02-27');
    sherpa.initBindings();
    final vad = sherpa.VoiceActivityDetector(
      config: sherpa.VadModelConfig(
        // 1.5 s of quiet ends a turn, like the web; a long answer is never cut while the learner still talks.
        sileroVad: sherpa.SileroVadModelConfig(
          model: '$vadDir/silero_vad.onnx',
          minSilenceDuration: 1.5,
          maxSpeechDuration: 30,
        ),
        debug: false,
      ),
      bufferSizeInSeconds: 60,
    );
    final recognizer = await sherpa.OfflineRecognizer.createAsync(
      sherpa.OfflineRecognizerConfig(
        model: sherpa.OfflineModelConfig(
          moonshine: sherpa.OfflineMoonshineModelConfig(
            encoder: '$dir/encoder_model.ort',
            mergedDecoder: '$dir/decoder_model_merged.ort',
          ),
          tokens: '$dir/tokens.txt',
          numThreads: 2,
          debug: false,
        ),
      ),
    );
    return (recognizer: recognizer, vad: vad);
  }
}

SpeechToTextService createPlatformStt() => Platform.isAndroid ? SherpaMoonshineStt() : const UnsupportedStt();
