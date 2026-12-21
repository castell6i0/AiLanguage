// Saved words for local mode: one JSON map per user in shared_preferences, keyed by the lower-case word.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/saved_word.dart';
import '../domain/entities/word_card.dart';
import '../domain/repositories/saved_words_repository.dart';

class LocalSavedWordsRepository implements SavedWordsRepository {
  LocalSavedWordsRepository(this._prefs, String uid) : _key = 'localWords.$uid';

  final SharedPreferences _prefs;
  final String _key;

  // Unreadable data throws, so `add` fails instead of overwriting the learner's words.
  Map<String, dynamic> _read() => jsonDecode(_prefs.getString(_key) ?? '{}') as Map<String, dynamic>;

  @override
  Future<Result<bool>> add(WordCard card, WordSource source) => guard(() async {
    final words = _read();
    if (words.containsKey(card.key)) return false;
    words[card.key] = {...card.toJson(), 'source': source.name};
    await _prefs.setString(_key, jsonEncode(words));
    return true;
  }, (e) => DataFailure(e.toString()));

  @override
  Future<Result<List<SavedWord>>> list() => guard(() async {
    final words = _read().values.cast<Map<String, dynamic>>();
    return [
      for (final w in words.where((w) => w['status'] == null).followedBy(words.where((w) => w['status'] != null)))
        (card: WordCard.fromJson(w), known: w['status'] == 'known'),
    ];
  }, (e) => DataFailure(e.toString()));

  @override
  Future<Result<void>> review(WordCard card, {required bool known}) => guard(() async {
    final words = _read();
    // Moved to the end: the map's order is the order of the last review.
    words[card.key] = {...words.remove(card.key) as Map<String, dynamic>, 'status': known ? 'known' : 'learning'};
    await _prefs.setString(_key, jsonEncode(words));
  }, (e) => DataFailure(e.toString()));
}
