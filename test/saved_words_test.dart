// Saving a word: once per word, counted once as an activity, and never at the cost of words already saved.
import 'package:ai_language/core/config/backend_mode.dart';
import 'package:ai_language/core/di/core_providers.dart';
import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/activity/presentation/activity_providers.dart';
import 'package:ai_language/features/auth/domain/entities/app_user.dart';
import 'package:ai_language/features/auth/presentation/auth_providers.dart';
import 'package:ai_language/features/words/data/local_saved_words_repository.dart';
import 'package:ai_language/features/words/domain/entities/word_card.dart';
import 'package:ai_language/features/words/presentation/saved_words_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

WordCard _card(String word) =>
    WordCard(word: word, ipa: '/x/', partOfSpeech: 'noun', definition: 'A thing.', example: 'One $word.');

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
    expect((await LocalSavedWordsRepository(p, 'u1').keys() as Ok<Set<String>>).value, {'recipe'});
    expect((await LocalSavedWordsRepository(p, 'u2').keys() as Ok<Set<String>>).value, isEmpty);
  });

  test('unreadable data is reported and left alone', () async {
    final p = await prefs({'localWords.u1': '{oops'});
    final repo = LocalSavedWordsRepository(p, 'u1');
    expect((await repo.keys() as Err).failure, isA<DataFailure>());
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
  });
}
