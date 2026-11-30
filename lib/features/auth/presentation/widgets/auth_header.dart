import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/uni.dart';
import 'reactive_uni.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.mood = UniMood.happy,
    this.reactions,
  });

  final String title;
  final String subtitle;
  final UniMood mood;

  /// When given, Uni reacts to what the user does in the form below.
  final UniReactions? reactions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Centred like the Welcome screen, so Uni greets the user face on.
    return Column(
      children: [
        if (reactions case final r?) ReactiveUni(reactions: r, mood: mood) else Uni(size: 112, mood: mood),
        const SizedBox(height: Space.lg),
        Text(title, style: text.headlineMedium, textAlign: TextAlign.center),
        const SizedBox(height: Space.xs),
        Text(subtitle, style: text.bodyMedium, textAlign: TextAlign.center),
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
