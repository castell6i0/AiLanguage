// The words of one topic under its star, with a gold mark on the ones already saved.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/constellation.dart';
import '../../../../core/widgets/learn_row.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../l10n/l10n.dart';
import '../../../words/presentation/saved_words_providers.dart';
import '../vocabulary_providers.dart';
import '../widgets/topic_star.dart';

class TopicScreen extends ConsumerWidget {
  const TopicScreen({super.key, required this.topicId});

  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final topic = ref.watch(vocabularyProvider).value?.where((t) => t.id == topicId).firstOrNull;
    final saved = ref.watch(savedWordKeysProvider).value;
    final words = topic?.words ?? const [];
    final lit = {
      for (final (i, w) in words.indexed)
        if (saved?.contains(w.key) ?? false) i,
    };
    return PageShell(
      uniBehind: true,
      leading: AppBackButton(fallback: AppRoutes.learn('vocabulary'), plain: true),
      title: topic?.title ?? '',
      actions: [
        if (topic != null && saved != null)
          Text(
            '${lit.length}/${words.length}',
            style: Theme.of(context).textTheme.bodySmall,
            semanticsLabel: l.wordsSaved(lit.length, words.length),
          ),
      ],
      inset: Space.xl - LearnRow.inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (topic != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.md),
              child: Center(
                child: TopicStar(topicId: topicId, saved: lit.length, total: words.length, radius: 64),
              ),
            ),
          for (final (i, w) in words.indexed)
            LearnRow(
              leading: Semantics(
                label: lit.contains(i) ? l.wordSaved : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                  child: WordStar(lit: lit.contains(i)),
                ),
              ),
              title: w.word,
              body: w.definition,
              onTap: () => context.go(AppRoutes.vocabularyWord(topicId, w.word)),
            ),
        ],
      ),
    );
  }
}
