// The Vocabulary tab: the topics of each level as stars, opened at the learner's own level.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/profile_providers.dart';
import '../../../profile/presentation/widgets/level_picker.dart';
import '../../../words/presentation/saved_words_providers.dart';
import '../../domain/entities/vocabulary_topic.dart';
import '../vocabulary_providers.dart';
import '../widgets/topic_star.dart';

class TopicsScreen extends ConsumerWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final level = ref.watch(currentProfileProvider.select((p) => p.value?.level)) ?? UserProfile.defaultLevel;
    final topics = ref.watch(vocabularyProvider).value ?? const [];
    final saved = ref.watch(savedWordKeysProvider).value ?? const {};
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: DefaultTabController(
              // A new level in the profile starts the tab over at that level.
              key: ValueKey(level),
              length: LearnerLevel.values.length,
              initialIndex: level.index,
              child: Column(
                children: [
                  const SizedBox(height: Space.md),
                  TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: const EdgeInsets.symmetric(horizontal: Space.md),
                    labelPadding: const EdgeInsets.symmetric(horizontal: Space.md),
                    labelStyle: text.labelMedium,
                    labelColor: c.textPrimary,
                    unselectedLabelColor: c.textSecondary,
                    indicatorColor: c.primary,
                    dividerColor: c.line,
                    splashBorderRadius: BorderRadius.circular(Radii.control),
                    tabs: [for (final l in LearnerLevel.values) Tab(height: 48, text: l.label(context.l10n))],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        for (final l in LearnerLevel.values)
                          _Topics(topics: topics.where((t) => t.level == l).toList(), saved: saved),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Topics extends StatelessWidget {
  const _Topics({required this.topics, required this.saved});

  final List<VocabularyTopic> topics;
  final Set<String> saved;

  @override
  Widget build(BuildContext context) {
    final done = {for (final t in topics) t.id: t.words.where((w) => saved.contains(w.key)).length};
    // Uni waits at the topic closest to done, or at the first one.
    VocabularyTopic? current;
    for (final t in topics) {
      if (done[t.id] == t.words.length) continue;
      if (current == null || done[t.id]! > done[current.id]!) current = t;
    }
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth - 2 * Space.lg;
        final columns = width >= 600
            ? 3
            : width / 2 - Space.lg >= MediaQuery.textScalerOf(context).scale(116)
            ? 2
            : 1;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xxxl),
          child: Wrap(
            runSpacing: Space.lg,
            children: [
              for (final t in topics)
                SizedBox(
                  width: width / columns,
                  child: _Topic(
                    topic: t,
                    done: done[t.id]!,
                    current: t == current,
                    radius: math.min(width / columns * 0.3, 52),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Topic extends StatelessWidget {
  const _Topic({required this.topic, required this.done, required this.current, required this.radius});

  final VocabularyTopic topic;
  final int done;
  final bool current;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = topic.words.length;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => context.go(AppRoutes.vocabularyTopic(topic.id)),
          borderRadius: BorderRadius.circular(Radii.control),
          child: Padding(
            padding: const EdgeInsets.all(Space.sm),
            child: Column(
              children: [
                TopicStar(topicId: topic.id, saved: done, total: total, radius: radius, uniSize: current ? 36 : null),
                const SizedBox(height: Space.sm),
                Text(topic.title, style: text.titleMedium, textAlign: TextAlign.center),
                if (done > 0)
                  Text('$done/$total', style: text.bodySmall, semanticsLabel: context.l10n.wordsSaved(done, total)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
