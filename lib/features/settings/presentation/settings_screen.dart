import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/config/backend_mode.dart';
import '../../../core/di/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/usecase/usecase.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/cute_icons.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/page_shell.dart';
import '../../../core/widgets/submit_state.dart';
import '../../../l10n/l10n.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/settings_store.dart';
import 'settings_controller.dart';
import 'widgets/appearance_buttons.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> with SubmitState {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final mode = ref.watch(backendModeProvider);
    final language = Localizations.localeOf(context).languageCode;

    return PageShell(
      leading: const AppBackButton(fallback: AppRoutes.home),
      actions: const [ThemeToggleButton()],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.settingsTitle, style: text.headlineMedium),
          const SizedBox(height: Space.xl),
          SectionLabel(l.settingsAppearance),
          ChoiceGroup<ThemeMode>(
            selected: settings.themeMode,
            onChanged: controller.setThemeMode,
            options: [
              ChoiceOption(value: ThemeMode.light, label: l.themeLight, icon: CuteIcons.sun),
              ChoiceOption(value: ThemeMode.dark, label: l.themeDark, icon: CuteIcons.moon),
              ChoiceOption(value: ThemeMode.system, label: l.themeSystem, icon: CuteIcons.deviceMobile),
            ],
          ),
          const SizedBox(height: Space.md),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: _SettingsRow(
              icon: CuteIcons.drop,
              title: l.settingsMotion,
              subtitle: l.settingsMotionHint,
              trailing: Switch(
                value: settings.motion,
                onChanged: controller.setMotion,
                activeTrackColor: context.colors.primary,
              ),
              onTap: () => controller.setMotion(!settings.motion),
            ),
          ),
          const SizedBox(height: Space.xl),
          SectionLabel(l.settingsLanguage),
          ChoiceGroup<String>(
            selected: language,
            onChanged: (code) => controller.setLocale(Locale(code)),
            options: [
              ChoiceOption(value: 'vi', label: l.languageVi),
              ChoiceOption(value: 'en', label: l.languageEn),
            ],
          ),
          // Only Android speaks with Supertonic; the browser and other platforms use their own voices.
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
            const SizedBox(height: Space.xl),
            SectionLabel(l.settingsVoice),
            ChoiceGroup<UniVoice>(
              selected: settings.voice,
              onChanged: controller.setVoice,
              options: [
                ChoiceOption(value: UniVoice.male, label: l.voiceMale),
                ChoiceOption(value: UniVoice.female, label: l.voiceFemale),
              ],
            ),
          ],
          const SizedBox(height: Space.xl),
          SectionLabel(l.settingsAccount),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Column(
              children: [
                _SettingsRow(
                  icon: CuteIcons.user,
                  title: l.settingsProfile,
                  onTap: () => context.push(AppRoutes.profile),
                ),
                _SettingsRow(
                  icon: mode == BackendMode.supabase ? CuteIcons.cloudCheck : CuteIcons.hardDrives,
                  title: l.settingsStorage,
                  subtitle: mode == BackendMode.supabase ? l.storageCloud : l.storageLocal,
                ),
              ],
            ),
          ),
          ErrorBanner(message: failure == null ? null : l.failure(failure!)),
          const SizedBox(height: Space.xxl),
          AppButton(
            label: l.signOut,
            icon: CuteIcons.signOut,
            tone: ButtonTone.danger,
            busy: busy,
            onPressed: () => submit(() => ref.read(signOutProvider)(const NoParams())),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.icon, required this.title, this.subtitle, this.trailing, this.onTap});

  final CuteIconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
        child: Row(
          children: [
            IconBubble(icon: icon, size: 40),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.bodyLarge),
                  if (subtitle != null) Text(subtitle!, style: text.bodySmall),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              CuteIcon(CuteIcons.caretRight, size: 18, color: c.textMuted),
          ],
        ),
      ),
    );
  }
}
