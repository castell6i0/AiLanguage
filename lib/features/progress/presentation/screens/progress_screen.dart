// The Progress tab: the streak and today's goal, the last five weeks as stars, and the words saved at each level.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/constellation.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../l10n/l10n.dart';
import '../../../activity/domain/entities/activity.dart';
import '../../../activity/presentation/activity_providers.dart';
import '../../../home/presentation/widgets/space_backdrop.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/profile_providers.dart';
import '../../../profile/presentation/widgets/level_picker.dart';
import '../../../vocabulary/domain/entities/vocabulary_topic.dart';
import '../../../vocabulary/presentation/vocabulary_providers.dart';
import '../../../words/presentation/saved_words_providers.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final activity = ref.watch(activitySummaryProvider);
    final goal = ref.watch(currentProfileProvider).value?.dailyGoal ?? UserProfile.defaultDailyGoal;
    final topics = ref.watch(vocabularyProvider).value;
    final words = ref.watch(savedWordsProvider).value;
    final saved = words?.fold((_) => null, (all) => {for (final w in all) w.card.key});
    final failure = activity.error ?? words?.fold<Failure?>((f) => f, (_) => null);
    if (failure == null && (activity.value == null || topics == null || saved == null)) {
      return const PageShell(uniBehind: true, scrollable: false, child: Center(child: CircularProgressIndicator()));
    }
    return PageShell(
      uniBehind: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure is Failure) ...[
            ErrorBanner(message: l.failure(failure)),
            AppLinkButton(
              label: l.convRetry,
              onPressed: () => ref
                ..invalidate(activitySummaryProvider)
                ..invalidate(savedWordsProvider),
            ),
          ],
          if (activity.value case final summary?) _Days(summary, goal: goal),
          if (topics != null && saved != null) _Words(topics, saved: saved),
        ],
      ),
    );
  }
}

class _Days extends StatelessWidget {
  const _Days(this.summary, {required this.goal});

  final ActivitySummary summary;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final ActivitySummary(:streak, :doneToday, :lastDays) = summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Space.md,
          children: [
            Semantics(header: true, child: Text(l.streakDays(streak), style: text.titleMedium)),
            Text(
              l.progressToday(doneToday, goal),
              style: text.bodySmall,
              semanticsLabel: '${l.dailyGoalTitle}: ${l.dailyGoalProgress(doneToday, goal)}',
            ),
          ],
        ),
        const SizedBox(height: Space.md),
        _Bar(doneToday / goal, height: 8),
        const SizedBox(height: 28),
        Semantics(
          container: true,
          excludeSemantics: true,
          label: l.progressDays(
            lastDays.where((n) => n > 0).length,
            lastDays.length,
            lastDays.where((n) => n >= goal).length,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StarDays(lastDays, goal: goal, weekday: vnDay(DateTime.now()).weekday),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xl,
                runSpacing: Space.xs,
                children: [
                  for (final (size, label) in [(11.0, l.progressStudied), (18.0, l.progressGoalMet)])
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        WordStar(lit: true, size: size),
                        const SizedBox(width: Space.sm),
                        Flexible(child: Text(label, style: text.bodySmall)),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How many words of each level's topics are saved; words from talks belong to no level.
class _Words extends StatelessWidget {
  const _Words(this.topics, {required this.saved});

  final List<VocabularyTopic> topics;
  final Set<String> saved;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    TableRow row(LearnerLevel level) {
      final words = [
        for (final t in topics)
          if (t.level == level) ...t.words,
      ];
      final count = words.where((w) => saved.contains(w.key)).length;
      return TableRow(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: Text(level.label(l), style: text.bodyMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: _Bar(count / math.max(words.length, 1), height: 6),
          ),
          Text(
            '$count/${words.length}',
            textAlign: TextAlign.end,
            style: text.bodySmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            semanticsLabel: l.wordsSaved(count, words.length),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l.progressWords),
        Table(
          columnWidths: const {0: IntrinsicColumnWidth(), 2: IntrinsicColumnWidth()},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [for (final level in LearnerLevel.values) row(level)],
        ),
      ],
    );
  }
}

/// The numbers beside it say the same, so screen readers skip it.
class _Bar extends StatelessWidget {
  const _Bar(this.value, {required this.height});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: height,
      borderRadius: BorderRadius.circular(height / 2),
      color: SpacePalette.of(context).stars.last,
      backgroundColor: context.colors.surfaceSoft,
    ),
  );
}
