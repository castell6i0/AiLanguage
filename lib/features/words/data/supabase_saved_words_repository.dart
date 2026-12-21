// Saved words in the Supabase `user_words` table, where a unique index keeps each word once per user.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/word_card.dart';
import '../domain/repositories/saved_words_repository.dart';

class SupabaseSavedWordsRepository implements SavedWordsRepository {
  SupabaseSavedWordsRepository(this._client);

  static const _uniqueViolation = '23505';

  final SupabaseClient _client;

  @override
  Future<Result<bool>> add(WordCard card, WordSource source) => _guard(() async {
    try {
      await _client.from('user_words').insert({...card.toJson(), 'source': source.name});
      return true;
    } on PostgrestException catch (e) {
      if (e.code == _uniqueViolation) return false;
      rethrow;
    }
  });

  // shortcut: Supabase returns at most 1000 rows, so past 1000 words some show "Add" again (adding stays safe); page through then.
  @override
  Future<Result<Set<String>>> keys() => _guard(() async {
    final rows = await _client.from('user_words').select('word');
    return {for (final r in rows) (r['word'] as String).toLowerCase()};
  });

  Future<Result<T>> _guard<T>(Future<T> Function() run) => guard(
    run,
    (e) => e is PostgrestException ? DataFailure('${e.code}: ${e.message}') : UnexpectedFailure(e.toString()),
  );
}
