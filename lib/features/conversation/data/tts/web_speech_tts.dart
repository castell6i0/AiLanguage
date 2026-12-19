import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../settings/data/settings_store.dart';
import '../../domain/services/text_to_speech_service.dart';

/// Uni's voice in the browser: the free Web Speech API, en-US.
class WebSpeechTts implements TextToSpeechService {
  Completer<void>? _talk;

  web.SpeechSynthesis get _synth => web.window.speechSynthesis;

  @override
  Future<void> speak(String text) {
    _finish();
    _synth.cancel();
    final talk = _talk = Completer<void>();
    final voices = _synth.getVoices().toDart;
    final us = voices.where((v) => v.lang == 'en-US');
    final utterance = web.SpeechSynthesisUtterance(text)
      ..lang = 'en-US'
      ..rate = 0.95
      ..voice = us.where((v) => v.name.contains('Natural')).firstOrNull ??
          us.firstOrNull ??
          voices.where((v) => v.lang.startsWith('en')).firstOrNull
      ..onend = ((web.Event _) => _finish(talk)).toJS
      ..onerror = ((web.Event _) => _finish(talk)).toJS;
    _synth.speak(utterance);
    // Some browsers never fire onend (e.g. no voice installed): don't keep the mic locked forever.
    return talk.future.timeout(Duration(milliseconds: 3000 + text.length * 90), onTimeout: () => _finish(talk));
  }

  @override
  Future<void> stop() async {
    _synth.cancel();
    _finish();
  }

  void _finish([Completer<void>? talk]) {
    final t = talk ?? _talk;
    if (t != null && !t.isCompleted) t.complete();
  }
}

TextToSpeechService createPlatformTts(UniVoice Function() voice) => WebSpeechTts();
