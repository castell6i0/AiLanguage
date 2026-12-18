import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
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

/// The learner's sentence with each mistake marked: tap one to see the fix
/// and a short Vietnamese note.
class CorrectedText extends StatelessWidget {
  const CorrectedText({super.key, required this.text, required this.corrections, this.style});

  final String text;
  final List<Correction> corrections;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final spans = <InlineSpan>[];
    var at = 0;
    for (final (start, end, i) in findPhrases(text, [for (final x in corrections) x.wrong])) {
      spans.add(TextSpan(text: text.substring(at, start)));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: _Mistake(word: text.substring(start, end), correction: corrections[i], style: style),
        ),
      );
      at = end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(
      TextSpan(children: spans),
      style: style?.copyWith(color: style?.color ?? c.textPrimary),
    );
  }
}

class _Mistake extends StatefulWidget {
  const _Mistake({required this.word, required this.correction, this.style});

  final String word;
  final Correction correction;
  final TextStyle? style;

  @override
  State<_Mistake> createState() => _MistakeState();
}

class _MistakeState extends State<_Mistake> {
  // Opened on tap ourselves: the tooltip's own tap trigger ignores a mouse.
  final _tip = GlobalKey<TooltipState>();

  @override
  Widget build(BuildContext context) {
    final _Mistake(:word, :correction, :style) = widget;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Tooltip(
      key: _tip,
      triggerMode: TooltipTriggerMode.manual,
      showDuration: const Duration(seconds: 6),
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(Radii.control),
        border: Border.all(color: c.line, width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 4))],
      ),
      richMessage: TextSpan(
        children: [
          TextSpan(
            text: '${correction.fix}\n',
            style: text.titleSmall?.copyWith(color: c.success),
          ),
          TextSpan(
            text: correction.noteVi,
            style: text.bodySmall?.copyWith(color: c.textSecondary),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () => _tip.currentState?.ensureTooltipVisible(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(color: c.dangerSoft, borderRadius: BorderRadius.circular(6)),
          child: Text(
            word,
            style: (style ?? const TextStyle()).copyWith(
              color: c.onDangerSoft,
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.wavy,
              decorationColor: c.danger,
            ),
          ),
        ),
      ),
    );
  }
}
