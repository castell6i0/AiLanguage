import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';
import '../settings_controller.dart';

class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final c = context.colors;
    return RoundIconButton(
      icon: isDark ? CuteIcons.moon : CuteIcons.sun,
      tooltip: isDark ? context.l10n.themeToLight : context.l10n.themeToDark,
      onPressed: () => ref.read(settingsControllerProvider.notifier).toggleBrightness(brightness),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween(begin: 0.6, end: 1.0).animate(animation),
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: CuteIcon(
          isDark ? CuteIcons.moon : CuteIcons.sun,
          key: ValueKey(isDark),
          size: 26,
          color: isDark ? c.moon : c.sun,
          backOpacity: 0.35,
        ),
      ),
    );
  }
}

class LanguageToggleButton extends ConsumerWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = Localizations.localeOf(context).languageCode;
    final c = context.colors;
    return RoundIconButton(
      icon: CuteIcons.translate,
      tooltip: context.l10n.switchLanguage,
      onPressed: () => ref
          .read(settingsControllerProvider.notifier)
          .setLocale(Locale(code == 'vi' ? 'en' : 'vi')),
      child: Text(
        code.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.textPrimary),
      ),
    );
  }
}
