// Quiz rounds in the Supabase `quiz_attempts` table.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/quiz_attempt.dart';
import '../domain/repositories/quiz_repository.dart';

class SupabaseQuizRepository implements QuizRepository {
  SupabaseQuizRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Result<void>> save(QuizAttempt attempt) => _guard(
    () => _client.from('quiz_attempts').insert({
      'score': attempt.score,
      'total': attempt.answers.length,
      'answers': attempt.toJson(),
    }),
  );

  @override
  Future<Result<List<QuizAttempt>>> recent(int count) => _guard(() async {
    final rows = await _client
        .from('quiz_attempts')
        .select('answers')
        .order('created_at', ascending: false)
        .limit(count);
    return [for (final r in rows) QuizAttempt.fromJson(r['answers'] as List)];
  });

  Future<Result<T>> _guard<T>(Future<T> Function() run) => guard(
    run,
    (e) => e is PostgrestException ? DataFailure('${e.code}: ${e.message}') : UnexpectedFailure(e.toString()),
  );
}
