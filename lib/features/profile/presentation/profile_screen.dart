import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/cute_icons.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/page_shell.dart';
import '../../../core/widgets/submit_state.dart';
import '../../../core/widgets/uni.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/widgets/appearance_buttons.dart';
import '../domain/entities/user_profile.dart';
import 'profile_providers.dart';
import 'widgets/avatar_editor.dart';
import 'widgets/level_picker.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const goalSliderKey = ValueKey('profile-goal');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    return PageShell(
      leading: const AppBackButton(fallback: AppRoutes.home),
      actions: const [ThemeToggleButton()],
      child: switch (profile) {
        AsyncData(value: final p?) => _ProfileForm(profile: p),
        AsyncError() => ErrorBanner(message: context.l10n.errData),
        _ => const Padding(
            padding: EdgeInsets.only(top: Space.xxxl),
            child: Center(child: Uni(size: 160)),
          ),
      },
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> with SubmitState {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.displayName);
  late UniTone _tone = UniPalette.toneFromId(widget.profile.avatar);
  late int _goal = widget.profile.dailyGoal.clamp(UserProfile.minDailyGoal, UserProfile.maxDailyGoal);
  late LearnerLevel _level = widget.profile.level;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final updated = widget.profile.copyWith(
      displayName: _name.text,
      avatar: _tone.name,
      dailyGoal: _goal,
      level: _level,
    );
    final ok = await submit(() => ref.read(updateProfileProvider)(updated));
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.profileSaved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final p = widget.profile;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final joined = p.createdAt == null ? null : DateFormat.yMMMMd(locale).format(p.createdAt!);

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.profileTitle, style: text.headlineMedium),
          const SizedBox(height: Space.xl),
          const SizedBox(height: Space.lg),
          Center(child: AvatarEditor(profile: p, tone: _tone)),
          const SizedBox(height: Space.lg),
          SectionLabel(l.profileAvatar),
          _TonePicker(selected: _tone, onChanged: (t) => setState(() => _tone = t)),
          const SizedBox(height: Space.xl),
          AppTextField(
            label: l.fieldName,
            controller: _name,
            icon: CuteIcons.smiley,
            textInputAction: TextInputAction.done,
            validator: (v) {
              if (!Validators.isName(v ?? '')) return l.nameRequired;
              if (!Validators.isShortName(v!)) return l.nameTooLong;
              return null;
            },
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: Space.xl),
          SectionLabel(l.profileLevel),
          LevelPicker(selected: _level, onChanged: (v) => setState(() => _level = v)),
          const SizedBox(height: Space.xl),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
            child: Column(
              children: [
                _InfoRow(icon: CuteIcons.envelopeSimple, label: l.fieldEmail, value: p.email),
                ExcludeSemantics(
                  child: _InfoRow(
                    icon: CuteIcons.target,
                    label: l.profileDailyGoal,
                    value: l.profileGoalValue(_goal),
                  ),
                ),
                MergeSemantics(
                  child: Semantics(
                    label: l.profileDailyGoal,
                    child: Slider(
                      key: ProfileScreen.goalSliderKey,
                      value: _goal.toDouble(),
                      min: UserProfile.minDailyGoal.toDouble(),
                      max: UserProfile.maxDailyGoal.toDouble(),
                      divisions: UserProfile.maxDailyGoal - UserProfile.minDailyGoal,
                      semanticFormatterCallback: (v) => l.profileGoalValue(v.round()),
                      onChanged: (v) => setState(() => _goal = v.round()),
                    ),
                  ),
                ),
                if (joined != null)
                  _InfoRow(icon: CuteIcons.calendarHeart, label: l.profileJoined(joined), value: null),
              ],
            ),
          ),
          ErrorBanner(message: failure == null ? null : l.failure(failure!)),
          const SizedBox(height: Space.xl),
          AppButton(label: l.profileSave, icon: CuteIcons.heart, busy: busy, onPressed: _save),
        ],
      ),
    );
  }
}

class _TonePicker extends StatelessWidget {
  const _TonePicker({required this.selected, required this.onChanged});

  final UniTone selected;
  final ValueChanged<UniTone> onChanged;

  String _label(AppLocalizations l, UniTone t) => switch (t) {
        UniTone.lavender => l.toneLavender,
        UniTone.peach => l.tonePeach,
        UniTone.mint => l.toneMint,
        UniTone.sky => l.toneSky,
        UniTone.lemon => l.toneLemon,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final t in UniTone.values)
          Semantics(
            button: true,
            selected: t == selected,
            label: _label(l, t),
            excludeSemantics: true,
            child: Tooltip(
              message: _label(l, t),
              child: InkResponse(
                onTap: () => onChanged(t),
                radius: 32,
                child: AnimatedContainer(
                  duration: Motion.medium,
                  curve: Curves.easeOutCubic,
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: t == selected ? c.primary : c.line, width: t == selected ? 3 : 1.5),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: UniPalette.of(t).ocean,
                    ),
                    child: t == selected
                        ? const Center(
                            child: CuteIcon(CuteIcons.check, size: 20, color: UniPalette.eye),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final CuteIconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Row(
        children: [
          IconBubble(icon: icon, size: 40),
          const SizedBox(width: Space.md),
          Expanded(
            child: value == null
                ? Text(label, style: text.bodyLarge)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: text.bodySmall),
                      Text(value!, style: text.bodyLarge, overflow: TextOverflow.ellipsis),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
