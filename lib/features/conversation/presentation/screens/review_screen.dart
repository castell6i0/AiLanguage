// After a talk: the mistakes Uni marked (shown at once), then the AI's natural phrasings and words to learn.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/speech_bubble.dart';
import '../../../../l10n/l10n.dart';
import '../../../words/domain/entities/word_card.dart';
import '../../../words/presentation/widgets/word_card_view.dart';
import '../../domain/entities/chat_turn.dart';
import '../../domain/entities/conversation_feedback.dart';
import '../../domain/entities/correction.dart';
import '../../domain/entities/talk.dart';
import '../conversation_providers.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/corrected_text.dart';
import '../widgets/speak_button.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.talk});

  final Talk talk;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  late Future<Result<ConversationFeedback>> _review = _ask();

  Future<Result<ConversationFeedback>> _ask() => ref.read(reviewTalkProvider)(widget.talk);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final history = widget.talk.history;
    // Uni checks a sentence by answering it, so one still waiting for its answer is neither right nor wrong.
    final unchecked = history.last is UserTurn;
    final checked = history.whereType<UserTurn>().toList();
    if (unchecked) checked.removeLast();
    final wrong = checked.where((t) => t.corrections.isNotEmpty).toList();
    final right = checked.length - wrong.length;
    final picker = AppRoutes.learn('conversation');
    return PageShell(
      leading: AppBackButton(fallback: picker, plain: true),
      title: widget.talk.scenario.title,
      footer: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.lg),
          child: AppButton(label: l.reviewDone, onPressed: () => context.canPop() ? context.pop() : context.go(picker)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UniSays(
            joy: wrong.isEmpty && !unchecked ? 1 : 0.3,
            child: Text(
              [
                if (checked.isNotEmpty)
                  wrong.isEmpty
                      ? l.reviewNoMistakes
                      : right == 0
                      ? l.reviewFixes(wrong.expand((t) => t.corrections).length)
                      : l.reviewSummary(right, checked.length),
                if (unchecked) l.reviewUnchecked,
              ].join('\n'),
            ),
          ),
          if (wrong.isNotEmpty) ...[_Heading(l.reviewMistakes), for (final t in wrong) _Mistakes(turn: t)],
          FutureBuilder(
            future: _review,
            builder: (context, snapshot) {
              final result = snapshot.connectionState == ConnectionState.done ? snapshot.data : null;
              if (result == null) return const _Loading();
              return result.fold(
                (failure) => Padding(
                  padding: const EdgeInsets.only(top: Space.xl),
                  child: Column(
                    children: [
                      ErrorBanner(message: l.failure(failure)),
                      const SizedBox(height: Space.md),
                      AppButton(
                        label: l.convRetry,
                        icon: CuteIcons.arrowClockwise,
                        tone: ButtonTone.secondary,
                        onPressed: () => setState(() {
                          _review = _ask();
                        }),
                      ),
                    ],
                  ),
                ),
                (feedback) => _Feedback(feedback: feedback),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.xl, bottom: Space.xs),
    child: Semantics(
      header: true,
      child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.colors.textMuted)),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.reviewLoading;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: Row(
        children: [
          // The dots already say the label to a screen reader.
          SizedBox(width: 80, child: TypingBubble(label: label)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: Space.md),
              child: ExcludeSemantics(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
            ),
          ),
        ],
      ),
    );
  }
}

/// One sentence with its mistakes marked, then each fix and why.
class _Mistakes extends StatelessWidget {
  const _Mistakes({required this.turn});

  final UserTurn turn;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CorrectedText(text: turn.text, corrections: turn.corrections, style: text.bodyLarge?.copyWith(fontSize: 17)),
          for (final Correction(:wrong, :fix, :noteVi) in turn.corrections) ...[
            const SizedBox(height: Space.sm),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: wrong,
                    style: TextStyle(color: context.colors.danger, decoration: TextDecoration.lineThrough),
                  ),
                  const TextSpan(text: '   '),
                  TextSpan(
                    text: fix,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              semanticsLabel: '$wrong → $fix',
              style: text.bodyLarge,
            ),
            Text(noteVi, style: text.bodyMedium?.copyWith(fontSize: 14)),
          ],
        ],
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.feedback});

  final ConversationFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final ConversationFeedback(:phrases, :vocab) = feedback;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (phrases.isNotEmpty) _Heading(l.reviewPhrases),
        for (final (:said, :natural) in phrases)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(said, style: text.bodySmall),
                      Text(natural, style: text.titleMedium),
                    ],
                  ),
                ),
                SpeakButton(natural),
              ],
            ),
          ),
        if (vocab.isNotEmpty) _Heading(l.reviewVocab),
        for (final w in vocab)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: WordCardView(card: w, source: WordSource.feedback),
          ),
      ],
    );
  }
}
