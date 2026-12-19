// The device's own English text-to-speech through flutter_tts: Uni's voice off Android, and the backup when Supertonic fails.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/services/text_to_speech_service.dart';

class NativeTts implements TextToSpeechService {
  NativeTts() {
    _ready = Future(() async {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.5);
      await _tts.awaitSpeakCompletion(true);
    }).catchError((Object e) => debugPrint('tts: $e'));
  }

  final _tts = FlutterTts();
  late final Future<void> _ready;

  @override
  Future<void> speak(String text) async {
    await _ready;
    try {
      // A missing or stuck engine must never keep the mic locked.
      await _tts.speak(text).timeout(Duration(milliseconds: 3000 + text.length * 120));
    } catch (e) {
      debugPrint('tts: $e');
    }
  }

  @override
  Future<void> stop() async => _tts.stop();
}
