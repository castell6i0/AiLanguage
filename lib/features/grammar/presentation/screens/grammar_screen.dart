// The Grammar tab: the last score, then ten questions answered one by one with Uni explaining, then the result.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/constellation.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/fix_note.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/speech_bubble.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../../../activity/domain/entities/activity.dart';
import '../../../activity/presentation/activity_providers.dart';
import '../../domain/entities/grammar_question.dart';
import '../../domain/entities/quiz_attempt.dart';
import '../grammar_providers.dart';

class GrammarScreen extends ConsumerStatefulWidget {
  const GrammarScreen({super.key});

  @override
  ConsumerState<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends ConsumerState<GrammarScreen> {
  final _keys = FocusNode(debugLabel: 'quiz keys', skipTraversal: true);
  final _uni = GlobalKey();

  var _round = const <GrammarQuestion>[];
  var _answers = const <QuizAnswer>[];
  var _at = 0;

  bool get _asking => _at < _round.length;
  bool get _answered => _answers.length > _at;

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  void _start(List<GrammarQuestion> round) {
    setState(() {
      _round = round;
      _answers = const [];
      _at = 0;
    });
    _keys.requestFocus();
  }

  void _choose(int option) {
    if (!_asking || _answered) return;
    final question = _round[_at];
    setState(() => _answers = [..._answers, (id: question.id, chosen: option, right: option == question.answer)]);
    unawaited(ref.read(logActivityProvider)(ActivityKind.quiz, about: question.id));
    if (_answers.length == _round.length) unawaited(_save(QuizAttempt(_answers)));
    // So Enter goes on to the next question.
    _keys.requestFocus();
    final moves = MotionScope.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uni = _uni.currentContext;
      if (uni == null) return;
      unawaited(
        Scrollable.ensureVisible(
          uni,
          duration: moves ? Motion.medium : Duration.zero,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
  }

  Future<void> _save(QuizAttempt attempt) async {
    final result = await ref.read(quizRepositoryProvider).save(attempt);
    if (!mounted) return;
    ref.invalidate(recentRoundsProvider);
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failure(failure)))),
      (_) {},
    );
  }

  void _next() {
    setState(() => _at++);
    _keys.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !_asking) return KeyEventResult.ignored;
    final number = int.tryParse(event.character ?? '') ?? 0;
    if (number >= 1 && number <= _round[_at].options.length) {
      _choose(number - 1);
    } else if (event.logicalKey == LogicalKeyboardKey.enter && node.hasPrimaryFocus && _answered) {
      _next();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _keys,
    onKeyEvent: _onKey,
    child: _round.isEmpty
        ? _intro()
        : _asking
        ? _question()
        : _result(),
  );

  Widget _page({required AppButton button, required List<Widget> children, Key? key}) => PageShell(
    uniBehind: true,
    key: key,
    fill: true,
    footer: Padding(padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, 40), child: button),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );

  AppButton _startButton(String label) {
    final questions = ref.watch(grammarQuestionsProvider).value;
    final recent = ref.watch(recentRoundsProvider).value ?? const [];
    return AppButton(
      label: label,
      // The round just finished may not be among the recent ones yet.
      onPressed: questions == null ? null : () => _start(pickRound(questions, [QuizAttempt(_answers), ...recent])),
    );
  }

  Widget _intro() {
    final l = context.l10n;
    final last = ref.watch(recentRoundsProvider).value?.firstOrNull;
    return _page(
      button: _startButton(l.quizStart(QuizAttempt.roundSize)),
      children: [
        StarArc([for (var i = 0; i < QuizAttempt.roundSize; i++) last?.answers.elementAtOrNull(i)?.right]),
        const SizedBox(height: Space.xl),
        if (last != null)
          Text(l.quizLast(last.score, last.answers.length), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: Space.xl),
        const Spacer(),
        UniSays(child: Text(l.grammarIntro)),
        const Spacer(),
      ],
    );
  }

  Widget _question() {
    final l = context.l10n;
    final question = _round[_at];
    final answer = _answers.elementAtOrNull(_at);
    return _page(
      // A new question starts at the top of the page.
      key: ValueKey(_at),
      button: AppButton(
        label: _at + 1 == _round.length ? l.quizResults : l.quizNext,
        onPressed: _answered ? _next : null,
      ),
      children: [
        Semantics(
          label: l.quizProgress(_at + 1, _round.length),
          child: StarArc([for (var i = 0; i < _round.length; i++) _answers.elementAtOrNull(i)?.right], here: _at),
        ),
        const SizedBox(height: Space.xl),
        _Sentence(question, filled: _answered),
        const SizedBox(height: Space.xl),
        for (final (i, option) in question.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: _Option(
              option,
              right: answer != null && i == question.answer,
              wrong: answer != null && !answer.right && i == answer.chosen,
              onTap: _answered ? null : () => _choose(i),
            ),
          ),
        const SizedBox(height: Space.lg),
        const Spacer(),
        if (answer != null)
          Semantics(
            key: _uni,
            container: true,
            liveRegion: true,
            label: answer.right ? null : l.quizWrong(question.rightOption),
            child: UniSays(joy: answer.right ? 1 : 0, child: Text(answer.right ? l.quizRight : question.explanationVi)),
          ),
        const Spacer(),
      ],
    );
  }

  Widget _result() {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final score = QuizAttempt(_answers).score;
    return _page(
      key: const ValueKey('result'),
      button: _startButton(l.quizAgain),
      children: [
        StarArc([for (final a in _answers) a.right]),
        const SizedBox(height: Space.xl),
        Semantics(
          container: true,
          liveRegion: true,
          child: UniSays(joy: score / _round.length, child: Text(l.quizScore(score, _round.length))),
        ),
        if (score < _round.length) SectionHeading(l.reviewMistakes),
        for (final (i, q) in _round.indexed)
          if (!_answers[i].right)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    q.question.replaceFirst(GrammarQuestion.blank, q.rightOption),
                    style: text.bodyLarge?.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: Space.xs),
                  FixNote(wrong: q.options[_answers[i].chosen], fix: q.rightOption, noteVi: q.explanationVi),
                ],
              ),
            ),
      ],
    );
  }
}

/// The question with its blank as a lemon slot, which the right answer fills.
class _Sentence extends StatelessWidget {
  const _Sentence(this.question, {required this.filled});

  final GrammarQuestion question;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge?.copyWith(height: 36 / 22);
    final GrammarQuestion(:before, :after, :rightOption) = question;
    return Semantics(
      header: true,
      label: '$before${filled ? rightOption : 'blank'}$after',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: before),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: UniPalette.of(UniTone.lemon).ocean,
                  borderRadius: BorderRadius.circular(10),
                ),
                // As wide as the longest option, so filling it moves nothing.
                child: IndexedStack(
                  index: filled ? question.answer : null,
                  alignment: Alignment.center,
                  children: [
                    for (final option in question.options)
                      Text(
                        option,
                        textScaler: TextScaler.noScaling,
                        style: style?.copyWith(color: AppColors.light.textPrimary, height: 1.4),
                      ),
                  ],
                ),
              ),
            ),
            TextSpan(text: after),
          ],
        ),
        style: style,
      ),
    );
  }
}

/// An answer to choose; once one is chosen, the right one is ticked, a wrong choice crossed, the rest faded.
class _Option extends StatelessWidget {
  const _Option(this.text, {required this.right, required this.wrong, required this.onTap});

  final String text;
  final bool right;
  final bool wrong;

  /// Null once the question is answered.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final marked = right || wrong;
    final color = right
        ? c.success
        : wrong
        ? c.danger
        : c.line;
    final faded = onTap == null && !marked;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onTap != null,
        child: Material(
          color: faded ? Colors.transparent : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.control),
            side: BorderSide(color: color, width: marked ? 2 : 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: Space.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600, color: faded ? c.textMuted : c.textPrimary),
                      ),
                    ),
                    if (marked)
                      Semantics(
                        label: right ? l.answerRight : l.answerWrong,
                        child: CuteIcon(right ? CuteIcons.check : CuteIcons.x, size: 22, color: color),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
