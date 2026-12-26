// A review: one card at a time to flip and swipe, right for remembered and left for not yet, then how it went.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/speech_bubble.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../../../conversation/presentation/widgets/recast_text.dart';
import '../../../conversation/presentation/widgets/speak_button.dart';
import '../../../words/domain/entities/saved_word.dart';
import '../../../words/domain/entities/word_card.dart';
import '../../../words/presentation/saved_words_providers.dart';
import 'flashcards_screen.dart';

class FlashcardReviewScreen extends ConsumerStatefulWidget {
  const FlashcardReviewScreen({super.key, required this.all});

  /// Known cards too, not only the ones still to learn.
  final bool all;

  @override
  ConsumerState<FlashcardReviewScreen> createState() => _FlashcardReviewScreenState();
}

class _FlashcardReviewScreenState extends ConsumerState<FlashcardReviewScreen> with SingleTickerProviderStateMixin {
  /// How far the card is dragged to the right, in pixels.
  late final _drag = AnimationController.unbounded(vsync: this, value: 0);
  final _keys = FocusNode(debugLabel: 'flashcard keys', skipTraversal: true);

  var _cards = const <WordCard>[];
  final _forgotten = <WordCard>[];
  var _at = 0;
  var _flipped = false;
  var _leaving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final result = await ref.read(savedWordsProvider.future);
    if (!mounted) return;
    final words = result.fold((_) => const <SavedWord>[], (all) => all);
    final due = [
      for (final w in words)
        if (widget.all || !w.known) w.card,
    ];
    // The page was reloaded with nothing left to review.
    if (due.isEmpty) return context.go(AppRoutes.flashcards);
    setState(() => _cards = due);
  }

  @override
  void dispose() {
    _drag.dispose();
    _keys.dispose();
    super.dispose();
  }

  void _flip() {
    if (!_leaving) setState(() => _flipped = !_flipped);
  }

  Future<void> _grade(bool known) async {
    if (_leaving || _at == _cards.length) return;
    _leaving = true;
    final card = _cards[_at];
    unawaited(_save(card, known));
    if (MotionScope.of(context)) {
      await _drag.animateTo(known ? _exit : -_exit, duration: Motion.medium, curve: Curves.easeIn);
      if (!mounted) return;
    }
    setState(() {
      if (!known) _forgotten.add(card);
      _at++;
      _flipped = false;
      _leaving = false;
    });
    _drag.value = 0;
  }

  Future<void> _save(WordCard card, bool known) async {
    final result = await ref.read(reviewWordProvider)(card, known: known);
    if (!mounted) return;
    result.fold(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.failure(failure)))),
      (_) {},
    );
  }

  double get _exit => math.min(MediaQuery.sizeOf(context).width, kContentMaxWidth);

  void _release(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (_drag.value.abs() > 96 || speed.abs() > 700 && speed * _drag.value > 0) {
      unawaited(_grade(_drag.value > 0));
    } else if (MotionScope.of(context)) {
      unawaited(_drag.animateTo(0, duration: Motion.medium, curve: Curves.easeOutCubic));
    } else {
      _drag.value = 0;
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        unawaited(_grade(false));
      case LogicalKeyboardKey.arrowRight:
        unawaited(_grade(true));
      case LogicalKeyboardKey.space when node.hasPrimaryFocus:
        _flip();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _again() => setState(() {
    _cards = [..._forgotten];
    _forgotten.clear();
    _at = 0;
  });

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.flashcards);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    const back = AppBackButton(fallback: AppRoutes.flashcards, plain: true);
    final total = _cards.length;
    if (total == 0) return const PageShell(leading: back, title: '', child: SizedBox.shrink());
    if (_at == total) return _result(context, back);
    return Focus(
      focusNode: _keys,
      autofocus: true,
      onKeyEvent: _onKey,
      child: PageShell(
        uniBehind: true,
        leading: back,
        header: ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: (_at + 1) / total,
              minHeight: 4,
              color: Theme.of(context).brightness == Brightness.dark ? flashcardColor : c.success,
              backgroundColor: c.surfaceSoft,
            ),
          ),
        ),
        actions: [Text('${_at + 1}/$total', style: Theme.of(context).textTheme.bodySmall)],
        scrollable: false,
        footer: Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, 40),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l.flashNotYet,
                  tone: ButtonTone.secondary,
                  onPressed: () => unawaited(_grade(false)),
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: AppButton(label: l.flashGotIt, onPressed: () => unawaited(_grade(true))),
              ),
            ],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 64 + 480 + 14),
            child: AnimatedBuilder(animation: _drag, builder: (context, _) => _stage(context)),
          ),
        ),
      ),
    );
  }

  Widget _stage(BuildContext context) {
    final x = _drag.value;
    final feeling = (x / 120).clamp(-1.0, 1.0);
    // The next card grows into place while this one leaves.
    final near = (x.abs() / _exit).clamp(0.0, 1.0);
    final card = _cards[_at];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: 28,
          top: 0,
          child: ExcludeSemantics(
            child: Uni(
              size: 96,
              orbit: false,
              face: UniFace(joy: math.max(feeling, 0), sorrow: math.max(-feeling, 0) * 0.3),
            ),
          ),
        ),
        if (_at + 1 < _cards.length)
          Positioned(
            left: 12 * (1 - near),
            right: 12 * (1 - near),
            top: 64 + 14 * (1 - near),
            bottom: 14 * near,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.lerp(flashcardShade, flashcardColor, near),
                borderRadius: BorderRadius.circular(Radii.card),
                border: Border.all(color: flashcardEdge),
              ),
            ),
          ),
        Positioned.fill(
          top: 64,
          bottom: 14,
          child: Transform.translate(
            offset: Offset(x, 0),
            child: Transform.rotate(
              angle: x / 2400,
              child: Opacity(
                opacity: 1 - math.max(near * 2 - 1, 0),
                child: GestureDetector(
                  onHorizontalDragUpdate: _leaving ? null : (d) => _drag.value += d.delta.dx,
                  onHorizontalDragEnd: _leaving ? null : _release,
                  child: _Card(key: ValueKey(card.key), card: card, flipped: _flipped, onTap: _flip),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _result(BuildContext context, Widget back) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final total = _cards.length;
    final known = total - _forgotten.length;
    return PageShell(
      uniBehind: true,
      leading: back,
      title: l.featureFlashcards,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_forgotten.isEmpty)
              AppButton(label: l.reviewDone, onPressed: _leave)
            else ...[
              AppButton(label: l.flashAgain(_forgotten.length), onPressed: _again),
              AppLinkButton(label: l.reviewDone, onPressed: _leave),
            ],
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: UniSays(joy: known / total, child: Text(l.flashResult(known, total))),
          ),
          if (_forgotten.isNotEmpty) SectionHeading(l.flashNotYet),
          for (final card in _forgotten)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card.word, style: text.titleMedium),
                        Text(card.definition, style: text.bodyMedium),
                      ],
                    ),
                  ),
                  SpeakButton(card.word),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The word on the front, its meaning on the back; tap to flip.
class _Card extends StatefulWidget {
  const _Card({super.key, required this.card, required this.flipped, required this.onTap});

  final WordCard card;
  final bool flipped;
  final VoidCallback onTap;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  // The card is mint in both themes, so what is on it always wears the light one.
  static final _onMint = AppTheme.light();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: widget.flipped ? 1 : 0),
    duration: MotionScope.of(context) ? Motion.medium : Duration.zero,
    curve: Curves.easeInOut,
    builder: (context, turn, _) {
      final back = turn > 0.5;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0008)
          ..rotateY(math.pi * (back ? turn - 1 : turn)),
        child: Theme(
          data: _onMint,
          child: Material(
            color: flashcardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.card),
              side: BorderSide(color: flashcardEdge),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              hoverColor: Colors.transparent,
              child: Padding(padding: const EdgeInsets.all(Space.xl), child: back ? _back() : _front()),
            ),
          ),
        ),
      );
    },
  );

  Widget _front() {
    final text = _onMint.textTheme;
    final WordCard(:word, :ipa) = widget.card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        // A long word gets smaller; it is never split.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(word, style: text.displaySmall?.copyWith(fontSize: 34)),
        ),
        Text(ipa, style: text.bodyLarge?.copyWith(color: AppColors.light.textSecondary)),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.flashFlip,
                style: text.labelMedium?.copyWith(color: AppColors.light.textSecondary),
              ),
            ),
            const SizedBox(width: Space.sm),
            _Listen(word),
          ],
        ),
      ],
    );
  }

  Widget _back() {
    final text = _onMint.textTheme;
    final card = widget.card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(card.definition, style: text.bodyLarge?.copyWith(fontSize: 20, height: 1.4)),
                  const SizedBox(height: Space.lg),
                  RecastText(
                    recast: card.example,
                    fixedWords: [?card.usedInExample],
                    mark: const TextStyle(fontWeight: FontWeight.w800),
                    style: text.bodyLarge?.copyWith(color: AppColors.light.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        Align(alignment: Alignment.centerRight, child: _Listen(card.example)),
      ],
    );
  }
}

class _Listen extends StatelessWidget {
  const _Listen(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.light.textPrimary.withValues(alpha: 0.1)),
    child: Padding(padding: const EdgeInsets.all(Space.xs), child: SpeakButton(text)),
  );
}
