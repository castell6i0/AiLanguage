// Activity repository per backend, the summary for Home and Progress, and the logger every feature calls.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/backend_mode.dart';
import '../../../core/di/core_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/local_activity_repository.dart';
import '../data/supabase_activity_repository.dart';
import '../domain/entities/activity.dart';
import '../domain/repositories/activity_repository.dart';

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => SupabaseActivityRepository(ref.watch(supabaseClientProvider)),
    BackendMode.local => LocalActivityRepository(
        ref.watch(sharedPreferencesProvider),
        ref.watch(authStateProvider).value?.uid ?? '',
      ),
  },
);

final activitySummaryProvider = FutureProvider<ActivitySummary>((ref) async {
  final now = DateTime.now();
  if (ref.watch(authStateProvider).value == null) return ActivitySummary.from(const {}, now);
  final midnight = Timer(untilNextVnDay(now), ref.invalidateSelf);
  final lifecycle = AppLifecycleListener(onResume: () {
    if (vnDay(DateTime.now()) != vnDay(now)) ref.invalidateSelf();
  });
  ref.onDispose(() {
    midnight.cancel();
    lifecycle.dispose();
  });
  // shortcut: the streak stops growing past 365 days, ask for more days when someone gets there.
  final counts = await ref.watch(activityRepositoryProvider).dailyCounts(365);
  // Offline is an error, not a day without learning: Home keeps the last summary and Progress says so.
  return ActivitySummary.from(counts.fold((failure) => throw failure, (c) => c), now);
}, retry: (_, _) => null);

final logActivityProvider = Provider(
  (ref) => (ActivityKind kind, {String? about}) async {
    final result = await ref.read(activityRepositoryProvider).log(kind, ref: about);
    if (result.isOk) ref.invalidate(activitySummaryProvider);
  },
);
