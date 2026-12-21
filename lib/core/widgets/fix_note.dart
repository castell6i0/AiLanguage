// A mistake next to its fix, and why in Vietnamese.
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class FixNote extends StatelessWidget {
  const FixNote({super.key, required this.wrong, required this.fix, required this.noteVi});

  final String wrong;
  final String fix;
  final String noteVi;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
    );
  }
}
