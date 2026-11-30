import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/widgets/appearance_buttons.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return PageShell(
      dreamy: true,
      scrollable: false,
      leading: const LanguageToggleButton(),
      actions: const [ThemeToggleButton()],
      child: Column(
        children: [
          const Spacer(flex: 2),
          const SkyCenter(child: Uni(size: 208, semanticLabel: 'Uni')),
          const SizedBox(height: Space.xl),
          const Wordmark(size: 44),
          const SizedBox(height: Space.sm),
          Text(l.welcomeTagline, textAlign: TextAlign.center, style: text.bodyLarge?.copyWith(
            color: text.bodyMedium?.color,
          )),
          const Spacer(flex: 3),
          AppButton(
            label: l.welcomeCreate,
            icon: CuteIcons.userPlus,
            onPressed: () => context.go(AppRoutes.signUp),
          ),
          const SizedBox(height: Space.md),
          AppButton(
            label: l.welcomeHaveAccount,
            icon: CuteIcons.signIn,
            tone: ButtonTone.secondary,
            onPressed: () => context.go(AppRoutes.signIn),
          ),
        ],
      ),
    );
  }
}
