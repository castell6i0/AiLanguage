// A row of a list to read and choose from, straight on the page: a small mark, a title, and a text shown in full.
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

class LearnRow extends StatelessWidget {
  const LearnRow({super.key, required this.leading, required this.title, required this.body, required this.onTap});

  /// How far the tap area reaches past the text on each side.
  static const inset = Space.sm;

  final Widget leading;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: inset, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leading,
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      Text(body, style: text.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
