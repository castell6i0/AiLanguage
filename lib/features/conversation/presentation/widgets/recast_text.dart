import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import 'corrected_text.dart';

/// "So you mean: ...?" with the fixed words marked, in bold green unless [mark] says otherwise.
class RecastText extends StatelessWidget {
  const RecastText({super.key, required this.recast, required this.fixedWords, this.style, this.mark});

  final String recast;
  final List<String> fixedWords;
  final TextStyle? style;
  final TextStyle? mark;

  @override
  Widget build(BuildContext context) {
    final marked = mark ?? TextStyle(color: context.colors.success, fontWeight: FontWeight.w800);
    final spans = <TextSpan>[];
    var at = 0;
    for (final (start, end, _) in findPhrases(recast, fixedWords)) {
      spans
        ..add(TextSpan(text: recast.substring(at, start)))
        ..add(TextSpan(text: recast.substring(start, end), style: marked));
      at = end;
    }
    spans.add(TextSpan(text: recast.substring(at)));
    return Text.rich(TextSpan(children: spans), style: style);
  }
}
