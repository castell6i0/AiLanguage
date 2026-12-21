// The learner's finished quiz rounds.
import '../../../../core/result/result.dart';
import '../entities/quiz_attempt.dart';

abstract interface class QuizRepository {
  Future<Result<void>> save(QuizAttempt attempt);

  /// The latest [count] rounds, newest first.
  Future<Result<List<QuizAttempt>>> recent(int count);
}
