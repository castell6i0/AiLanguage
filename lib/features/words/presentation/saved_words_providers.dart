// Saved words per backend, which words are saved already, and the one way screens save or review a word.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/backend_mode.dart';
import '../../../core/di/core_providers.dart';
import '../../../core/result/result.dart';
import '../../activity/domain/entities/activity.dart';
import '../../activity/presentation/activity_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/local_saved_words_repository.dart';
import '../data/supabase_saved_words_repository.dart';
import '../domain/entities/saved_word.dart';
import '../domain/entities/word_card.dart';
import '../domain/repositories/saved_words_repository.dart';

final savedWordsRepositoryProvider = Provider<SavedWordsRepository>(
  (ref) => switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => SupabaseSavedWordsRepository(ref.watch(supabaseClientProvider)),
    BackendMode.local => LocalSavedWordsRepository(
      ref.watch(sharedPreferencesProvider),
      ref.watch(authStateProvider).value?.uid ?? '',
    ),
  },
);

final savedWordsProvider = FutureProvider<Result<List<SavedWord>>>((ref) async {
  if (ref.watch(authStateProvider).value == null) return const Ok([]);
  return ref.watch(savedWordsRepositoryProvider).list();
});

/// The [WordCard.key] of every saved word.
final savedWordKeysProvider = FutureProvider<Set<String>>((ref) async {
  final words = await ref.watch(savedWordsProvider.future);
  return words.fold((_) => const {}, (all) => {for (final w in all) w.card.key});
});

final saveWordProvider = Provider(
  (ref) => (WordCard card, WordSource source) async {
    final result = await ref.read(savedWordsRepositoryProvider).add(card, source);
    if (result case Ok(value: final added)) {
      ref.invalidate(savedWordsProvider);
      if (added) unawaited(ref.read(logActivityProvider)(ActivityKind.word, about: card.word));
    }
    return result;
  },
);

final reviewWordProvider = Provider(
  (ref) => (WordCard card, {required bool known}) async {
    final result = await ref.read(savedWordsRepositoryProvider).review(card, known: known);
    if (result.isOk) {
      ref.invalidate(savedWordsProvider);
      unawaited(ref.read(logActivityProvider)(ActivityKind.card, about: card.word));
    }
    return result;
  },
);
