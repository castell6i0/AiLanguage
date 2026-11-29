import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/uni.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle, this.mood = UniMood.happy});

  final String title;
  final String subtitle;
  final UniMood mood;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Uni(size: 112, mood: mood),
        const SizedBox(height: Space.lg),
        Text(title, style: text.headlineMedium),
        const SizedBox(height: Space.xs),
        Text(subtitle, style: text.bodyMedium),
      ],
    );
  }
}

class AuthSwitchLine extends StatelessWidget {
  const AuthSwitchLine({super.key, required this.prompt, required this.action, required this.onPressed});

  final String prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prompt, style: Theme.of(context).textTheme.bodyMedium),
        AppLinkButton(label: action, onPressed: onPressed),
      ],
    );
  }
}
