// The grammar questions, the quiz repository per backend, and the learner's latest rounds.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/backend_mode.dart';
import '../../../core/di/core_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/grammar_asset.dart';
import '../data/local_quiz_repository.dart';
import '../data/supabase_quiz_repository.dart';
import '../domain/entities/quiz_attempt.dart';
import '../domain/repositories/quiz_repository.dart';

final grammarQuestionsProvider = FutureProvider((ref) => loadGrammar(rootBundle));

final quizRepositoryProvider = Provider<QuizRepository>(
  (ref) => switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => SupabaseQuizRepository(ref.watch(supabaseClientProvider)),
    BackendMode.local => LocalQuizRepository(
      ref.watch(sharedPreferencesProvider),
      ref.watch(authStateProvider).value?.uid ?? '',
    ),
  },
);

/// The last three rounds, newest first: the next round asks none of their questions again.
final recentRoundsProvider = FutureProvider<List<QuizAttempt>>((ref) async {
  if (ref.watch(authStateProvider).value == null) return const [];
  final rounds = await ref.watch(quizRepositoryProvider).recent(3);
  return rounds.fold((_) => const [], (r) => r);
});
