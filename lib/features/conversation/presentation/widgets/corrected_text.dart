import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/correction.dart';

/// Where each of [phrases] sits in [text], in order: case-insensitive, each
/// search starting after the previous match, whole words only. A phrase that
/// isn't found is skipped. The AI's own offsets are never trusted.
List<(int start, int end, int index)> findPhrases(String text, List<String> phrases) {
  final lower = text.toLowerCase();
  final found = <(int, int, int)>[];
  var from = 0;
  for (final (i, phrase) in phrases.indexed) {
    final p = phrase.trim().toLowerCase();
    if (p.isEmpty) continue;
    var at = lower.indexOf(p, from);
    while (at >= 0 && !(_edge(lower, at - 1) && _edge(lower, at + p.length))) {
      at = lower.indexOf(p, at + 1);
    }
    if (at < 0) continue;
    found.add((at, at + p.length, i));
    from = at + p.length;
  }
  return found;
}

bool _edge(String s, int i) => i < 0 || i >= s.length || !RegExp(r"[\w']").hasMatch(s[i]);

/// The learner's sentence with each mistake marked. With [explains], for the
/// chat's sky-blue bubble, tapping a mistake opens its fix and a short
/// Vietnamese note under the sentence, and tapping it again closes them.
class CorrectedText extends StatefulWidget {
  const CorrectedText({super.key, required this.text, required this.corrections, this.style, this.explains = false});

  final String text;
  final List<Correction> corrections;
  final TextStyle? style;
  final bool explains;

  @override
  State<CorrectedText> createState() => _CorrectedTextState();
}

class _CorrectedTextState extends State<CorrectedText> {
  int? _open;

  void _toggle(int i) => setState(() => _open = _open == i ? null : i);

  @override
  Widget build(BuildContext context) {
    final CorrectedText(:text, :corrections, :style, :explains) = widget;
    // The bubble is the same light blue in both themes.
    final c = explains ? AppColors.light : context.colors;
    final marks = findPhrases(text, [for (final x in corrections) x.wrong]);
    final spans = <InlineSpan>[];
    var at = 0;
    for (final (start, end, i) in marks) {
      spans.add(TextSpan(text: text.substring(at, start)));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: _Mistake(
            word: text.substring(start, end),
            colors: c,
            style: style,
            onTap: explains ? () => _toggle(i) : null,
          ),
        ),
      );
      at = end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    final sentence = Text.rich(
      TextSpan(children: spans),
      style: style?.copyWith(color: style.color ?? c.textPrimary),
    );
    if (!explains || marks.isEmpty) return sentence;

    final open = _open;
    return GestureDetector(
      // The marked words are small: the rest of the bubble opens the first one.
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => _toggle(open ?? marks.first.$3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          sentence,
          AnimatedSize(
            duration: MotionScope.of(context) ? Motion.quick : Duration.zero,
            curve: Curves.easeOut,
            alignment: Alignment.topLeft,
            child: open == null ? const SizedBox.shrink() : _Why(corrections[open]),
          ),
        ],
      ),
    );
  }
}

class _Why extends StatelessWidget {
  const _Why(this.correction);

  final Correction correction;

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.light.textPrimary;
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: Space.sm),
        padding: const EdgeInsets.only(top: Space.sm),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: ink.withValues(alpha: 0.18))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(correction.fix, style: text.labelMedium?.copyWith(fontSize: 15, color: ink)),
            Text(correction.noteVi, style: text.bodyMedium?.copyWith(fontSize: 14, color: ink)),
          ],
        ),
      ),
    );
  }
}

class _Mistake extends StatelessWidget {
  const _Mistake({required this.word, required this.colors, this.style, this.onTap});

  final String word;
  final AppColors colors;
  final TextStyle? style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final marked = Container(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(color: colors.dangerSoft, borderRadius: BorderRadius.circular(6)),
      child: Text(
        word,
        // The sentence around it already scales this.
        textScaler: TextScaler.noScaling,
        style: (style ?? const TextStyle()).copyWith(
          color: colors.onDangerSoft,
          decoration: TextDecoration.underline,
          decorationStyle: TextDecorationStyle.wavy,
          decorationColor: colors.danger,
        ),
      ),
    );
    if (onTap == null) return marked;
    return Semantics(
      button: true,
      label: context.l10n.convMistake(word),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(onTap: onTap, child: marked),
    );
  }
}
