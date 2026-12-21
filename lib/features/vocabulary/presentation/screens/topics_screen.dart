// The Vocabulary tab: the topics of each level as constellations, opened at the learner's own level.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/constellation.dart';
import '../../../../l10n/l10n.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/profile_providers.dart';
import '../../../profile/presentation/widgets/level_picker.dart';
import '../../../words/presentation/saved_words_providers.dart';
import '../../domain/entities/vocabulary_topic.dart';
import '../topic_shapes.dart';
import '../vocabulary_providers.dart';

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
    final lit = {
      for (final t in topics)
        t.id: {
          for (final (i, w) in t.words.indexed)
            if (saved.contains(w.key)) i,
        },
    };
    // Uni waits at the topic closest to done, or at the first one.
    VocabularyTopic? current;
    for (final t in topics) {
      if (lit[t.id]!.length == t.words.length) continue;
      if (current == null || lit[t.id]!.length > lit[current.id]!.length) current = t;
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
                    lit: lit[t.id]!,
                    current: t == current,
                    drawing: math.min(width / columns - Space.lg, 240),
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
  const _Topic({required this.topic, required this.lit, required this.current, required this.drawing});

  final VocabularyTopic topic;
  final Set<int> lit;
  final bool current;

  /// The width of the picture.
  final double drawing;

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Constellation(
                  StarShape.parse(topicShapes[topic.id]!),
                  width: drawing,
                  lit: lit,
                  uniSize: current ? 42 : null,
                ),
                const SizedBox(height: 6),
                Text(topic.title, style: text.titleMedium),
                if (lit.isNotEmpty)
                  Text(
                    '${lit.length}/$total',
                    style: text.bodySmall,
                    semanticsLabel: context.l10n.wordsSaved(lit.length, total),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
