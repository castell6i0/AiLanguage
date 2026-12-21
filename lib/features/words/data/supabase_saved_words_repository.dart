// Saved words in the Supabase `user_words` table, where a unique index keeps each word once per user.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/saved_word.dart';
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

  // shortcut: Supabase returns at most 1000 rows, so words past that are not reviewed and show "Add" again (adding stays safe); page through then.
  @override
  Future<Result<List<SavedWord>>> list() => _guard(() async {
    final rows = await _client
        .from('user_words')
        .select()
        .order('last_reviewed_at', ascending: true, nullsFirst: true)
        .order('id', ascending: true);
    return [for (final r in rows) (card: WordCard.fromJson(r), known: r['status'] == 'known')];
  });

  @override
  Future<Result<void>> review(WordCard card, {required bool known}) => _guard(
    () => _client
        .from('user_words')
        .update({'status': known ? 'known' : 'learning', 'last_reviewed_at': DateTime.now().toUtc().toIso8601String()})
        .eq('word', card.word),
  );

  Future<Result<T>> _guard<T>(Future<T> Function() run) => guard(
    run,
    (e) => e is PostgrestException ? DataFailure('${e.code}: ${e.message}') : UnexpectedFailure(e.toString()),
  );
}
