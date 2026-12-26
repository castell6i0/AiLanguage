// The learner's cards in two piles, still to learn and known, and the way into a review.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/speech_bubble.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../../../words/domain/entities/saved_word.dart';
import '../../../words/presentation/saved_words_providers.dart';

final flashcardColor = UniPalette.of(UniTone.mint).ocean;
const flashcardShade = Color(0xFF97D7BC);
final flashcardEdge = AppColors.light.textPrimary.withValues(alpha: 0.22);

class FlashcardsScreen extends ConsumerWidget {
  const FlashcardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    Widget page(Widget child, {List<Widget> buttons = const []}) => PageShell(
      uniBehind: true,
      leading: const AppBackButton(fallback: AppRoutes.home, plain: true),
      title: l.featureFlashcards,
      fill: true,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: buttons),
      ),
      child: child,
    );

    return switch (ref.watch(savedWordsProvider).value) {
      null => page(const Center(child: CircularProgressIndicator())),
      final result => result.fold(
        (failure) => page(
          Center(child: ErrorBanner(message: l.failure(failure))),
          buttons: [
            AppButton(
              label: l.convRetry,
              icon: CuteIcons.arrowClockwise,
              onPressed: () => ref.invalidate(savedWordsProvider),
            ),
          ],
        ),
        (words) {
          if (words.isEmpty) {
            return page(
              Center(child: UniSays(size: 88, child: Text(l.flashEmpty))),
              buttons: [
                AppButton(label: l.flashOpenVocabulary, onPressed: () => context.go(AppRoutes.learn('vocabulary'))),
              ],
            );
          }
          final learning = words.where((w) => !w.known).toList();
          final known = words.where((w) => w.known).toList();
          void review({required bool all}) => context.push(AppRoutes.flashcardReview(all: all));
          return page(
            Column(
              children: [
                const Spacer(),
                _Piles(learning: learning, known: known),
                const Spacer(),
              ],
            ),
            buttons: [
              if (learning.isNotEmpty)
                AppButton(label: l.flashReviewLearning(learning.length), onPressed: () => review(all: false)),
              if (learning.isEmpty)
                AppButton(label: l.flashReviewAll(words.length), onPressed: () => review(all: true))
              else if (known.isNotEmpty)
                AppLinkButton(label: l.flashReviewAll(words.length), onPressed: () => review(all: true)),
            ],
          );
        },
      ),
    };
  }
}

class _Piles extends StatelessWidget {
  const _Piles({required this.learning, required this.known});

  final List<SavedWord> learning;
  final List<SavedWord> known;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final knownHeight = math.min(132.0 + 8 * (known.length ~/ 5), 172.0);
    return Column(
      children: [
        // Drawn at one size, and smaller only where the page is too narrow.
        ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 327,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Pile(
                    size: const Size(152, 224),
                    count: learning.length,
                    word: learning.firstOrNull?.card.word,
                    face: flashcardColor,
                    under: flashcardShade,
                    edge: flashcardEdge,
                    ink: AppColors.light.textPrimary,
                  ),
                  Column(
                    children: [
                      // Behind the top edge of the pile, which is painted after Uni.
                      Transform.translate(
                        offset: const Offset(0, 8),
                        child: const Uni(size: 88, orbit: false, face: UniFace(joy: 0.6)),
                      ),
                      _Pile(
                        size: Size(144, knownHeight),
                        count: known.length,
                        word: known.lastOrNull?.card.word,
                        face: c.surface,
                        under: c.surface,
                        edge: c.line,
                        ink: c.textPrimary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: Space.xxl),
        SizedBox(
          width: 327,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 183, child: _Count(learning.length, l.flashLearning)),
              Expanded(flex: 144, child: _Count(known.length, l.flashKnown)),
            ],
          ),
        ),
      ],
    );
  }
}

/// The more cards, the more layers under the top one; an outline when there is none.
class _Pile extends StatelessWidget {
  const _Pile({
    required this.size,
    required this.count,
    required this.word,
    required this.face,
    required this.under,
    required this.edge,
    required this.ink,
  });

  final Size size;
  final int count;
  final String? word;
  final Color face;
  final Color under;
  final Color edge;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    BoxDecoration card(Color? color, Color border) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(Radii.control),
      border: Border.all(color: border, width: 1.5),
    );
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          for (var i = math.min((count / 5).ceil(), 5); i > 0; i--)
            Transform.translate(
              offset: Offset(4.0 * i, 5.0 * i),
              child: Transform.rotate(
                angle: i * 1.4 * math.pi / 180,
                child: DecoratedBox(decoration: card(under, edge)),
              ),
            ),
          if (word case final word?)
            Container(
              decoration: card(face, edge),
              padding: const EdgeInsets.all(Space.lg),
              alignment: Alignment.bottomLeft,
              // One word a line, smaller when it is long; never split.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  word.replaceAll(' ', '\n'),
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ink, height: 1.2),
                ),
              ),
            )
          else
            DecoratedBox(decoration: card(null, context.colors.line)),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count, this.label);

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$count', style: text.titleLarge),
          TextSpan(text: '  $label', style: text.bodyMedium),
        ],
      ),
      semanticsLabel: '$count $label',
    );
  }
}
