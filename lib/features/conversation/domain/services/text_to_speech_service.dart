abstract interface class TextToSpeechService {
  /// Speaks [text] in English and completes when it has finished (or failed).
  Future<void> speak(String text);

  Future<void> stop();
}
