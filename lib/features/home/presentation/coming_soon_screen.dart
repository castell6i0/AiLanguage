import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/cute_icons.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/uni.dart';
import '../../../core/widgets/page_shell.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/widgets/appearance_buttons.dart';
import 'learning_feature.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.feature, this.inTab = false});

  final LearningFeature? feature;

  /// Shown as a tab of the bottom bar: no back button, and "back home"
  /// switches to the Home tab.
  final bool inTab;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return PageShell(
      dreamy: true,
      leading: inTab ? null : const AppBackButton(fallback: AppRoutes.home),
      actions: const [ThemeToggleButton()],
      child: Column(
        children: [
          const SizedBox(height: Space.xxxl),
          const SkyCenter(child: Uni(size: 184, mood: UniMood.sleepy)),
          const SizedBox(height: Space.xl),
          if (feature != null) ...[
            IconBubble(icon: feature!.icon),
            const SizedBox(height: Space.md),
            Text(feature!.title(l), style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: Space.sm),
          ],
          Text(l.comingSoonTitle, style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: Space.xs),
          Text(l.comingSoonBody, style: text.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: Space.xxl),
          AppButton(
            label: l.backHome,
            icon: CuteIcons.house,
            onPressed: () => !inTab && context.canPop() ? context.pop() : context.go(AppRoutes.home),
          ),
        ],
      ),
    );
  }
}
