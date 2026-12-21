// Saving a word: once per word, counted once as an activity, and never at the cost of words already saved.
import 'package:ai_language/core/config/backend_mode.dart';
import 'package:ai_language/core/di/core_providers.dart';
import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/activity/presentation/activity_providers.dart';
import 'package:ai_language/features/auth/domain/entities/app_user.dart';
import 'package:ai_language/features/auth/presentation/auth_providers.dart';
import 'package:ai_language/features/words/data/local_saved_words_repository.dart';
import 'package:ai_language/features/words/domain/entities/saved_word.dart';
import 'package:ai_language/features/words/domain/entities/word_card.dart';
import 'package:ai_language/features/words/presentation/saved_words_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

WordCard _card(String word) =>
    WordCard(word: word, ipa: '/x/', partOfSpeech: 'noun', definition: 'A thing.', example: 'One $word.');

/// The saved words in review order, with a tick on the known ones.
Future<List<String>> _words(LocalSavedWordsRepository repo) async => [
  for (final w in (await repo.list() as Ok<List<SavedWord>>).value) w.known ? '${w.card.word} ✓' : w.card.word,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> prefs([Map<String, Object> values = const {}]) {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  test('a word is saved once in any case, per user', () async {
    final p = await prefs();
    final repo = LocalSavedWordsRepository(p, 'u1');
    expect((await repo.add(_card('Recipe'), WordSource.vocab) as Ok<bool>).value, isTrue);
    expect((await repo.add(_card('recipe'), WordSource.feedback) as Ok<bool>).value, isFalse);
    expect(await _words(LocalSavedWordsRepository(p, 'u1')), ['Recipe']);
    expect(await _words(LocalSavedWordsRepository(p, 'u2')), isEmpty);
  });

  test('words come back in review order: new ones first, then the longest ago', () async {
    final p = await prefs();
    final repo = LocalSavedWordsRepository(p, 'u1');
    for (final w in ['a', 'b', 'c']) {
      await repo.add(_card(w), WordSource.vocab);
    }
    expect((await repo.review(_card('a'), known: true)).isOk, isTrue);
    await repo.review(_card('b'), known: false);
    await repo.add(_card('d'), WordSource.vocab);
    expect(await _words(repo), ['c', 'd', 'a ✓', 'b']);
    await repo.review(_card('a'), known: false);
    expect(await _words(repo), ['c', 'd', 'b', 'a']);
    expect((await repo.review(_card('gone'), known: true)).isOk, isFalse);
    expect(await _words(repo), ['c', 'd', 'b', 'a']);
  });

  test('unreadable data is reported and left alone', () async {
    final p = await prefs({'localWords.u1': '{oops'});
    final repo = LocalSavedWordsRepository(p, 'u1');
    expect((await repo.list() as Err).failure, isA<DataFailure>());
    expect((await repo.add(_card('tea'), WordSource.vocab) as Err).failure, isA<DataFailure>());
    expect(p.getString('localWords.u1'), '{oops');
  });

  test('a new word counts as one activity, a repeated one does not', () async {
    final p = await prefs();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(p),
        backendModeProvider.overrideWithValue(BackendMode.local),
        authStateProvider.overrideWith((ref) => Stream.value(const AppUser(uid: 'u1', email: 'a@example.com'))),
      ],
    );
    addTearDown(c.dispose);
    c.listen(savedWordKeysProvider, (_, _) {});
    c.listen(activitySummaryProvider, (_, _) {});
    await c.read(authStateProvider.future);

    await c.read(saveWordProvider)(_card('tea'), WordSource.vocab);
    await c.read(saveWordProvider)(_card('Tea'), WordSource.vocab);
    await pumpEventQueue();
    expect(await c.read(savedWordKeysProvider.future), {'tea'});
    expect((await c.read(activitySummaryProvider.future)).doneToday, 1);

    await c.read(reviewWordProvider)(_card('tea'), known: true);
    await pumpEventQueue();
    expect((await c.read(savedWordsProvider.future) as Ok<List<SavedWord>>).value.single.known, isTrue);
    expect((await c.read(activitySummaryProvider.future)).doneToday, 2, reason: 'a reviewed card counts too');
  });
}
