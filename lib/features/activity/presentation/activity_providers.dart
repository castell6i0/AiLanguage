// Activity repository per backend, today's summary for Home, and the logger every feature calls.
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
  if (ref.watch(authStateProvider).value == null) return ActivitySummary.none;
  final now = DateTime.now();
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
  return ActivitySummary.from(counts.fold((_) => const {}, (c) => c), now);
});

final logActivityProvider = Provider(
  (ref) => (ActivityKind kind, {String? about}) async {
    final result = await ref.read(activityRepositoryProvider).log(kind, ref: about);
    if (result.isOk) ref.invalidate(activitySummaryProvider);
  },
);
