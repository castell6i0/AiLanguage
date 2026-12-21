import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/motion/motion_scope.dart';
import '../core/motion/pointer_tracker.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/uni.dart';
import '../features/conversation/presentation/conversation_providers.dart';
import '../features/profile/presentation/profile_providers.dart';
import '../features/settings/presentation/settings_controller.dart';
import '../l10n/l10n.dart';
import 'router.dart';

class AiLanguageApp extends ConsumerWidget {
  const AiLanguageApp({super.key});

  static final _light = AppTheme.light();
  static final _dark = AppTheme.dark();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final avatar = ref.watch(currentProfileProvider.select((p) => p.value?.avatar));
    // Uni's voice takes a few seconds to load: start at launch so the first chat line already has it.
    ref.watch(textToSpeechProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: _light,
      darkTheme: _dark,
      themeMode: settings.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 360),
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      localeResolutionCallback: (locale, supported) => supported.firstWhere(
        (s) => s.languageCode == locale?.languageCode,
        orElse: () => const Locale('vi'),
      ),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => MotionScope(
        enabled: settings.motion,
        child: UniScope(
          tone: UniPalette.toneFromId(avatar),
          child: PointerTrackerScope(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
