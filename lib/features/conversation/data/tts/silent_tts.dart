import '../../domain/services/text_to_speech_service.dart';

/// Platforms without a voice yet: Uni only writes.
class SilentTts implements TextToSpeechService {
  const SilentTts();

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

TextToSpeechService createPlatformTts() => const SilentTts();
