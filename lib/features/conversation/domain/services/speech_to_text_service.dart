abstract interface class SpeechToTextService {
  /// Loads the model ahead of time. Throws [SpeechFailure] when speech can't work here.
  Future<void> warmUp();

  /// Starts listening. Throws [SpeechFailure] (for example when the mic is blocked).
  Future<void> start();

  /// Stops listening and returns what was heard ('' when nothing).
  Future<String> stop();

  /// Mic loudness, 0..1, while listening.
  Stream<double> get level;

  /// Emits once when the learner has been silent long enough to stop by itself.
  Stream<void> get silence;
}
