import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/cute_icons.dart';
import '../../../core/widgets/page_shell.dart';
import '../../../l10n/l10n.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../profile/presentation/widgets/user_avatar.dart';
import '../../settings/presentation/widgets/appearance_buttons.dart';
import 'learning_feature.dart';
import 'widgets/daily_goal_card.dart';
import 'widgets/feature_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authStateProvider).value;
    final profile = ref.watch(currentProfileProvider).value;
    final name = profile?.displayName ?? user?.displayName ?? '';
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = DateFormat.MMMMEEEEd(locale).format(DateTime.now());

    void open(String route) => context.push(route);

    return PageShell(
      leading: RoundIconButton(
        icon: CuteIcons.user,
        tooltip: l.openProfile,
        onPressed: () => open(AppRoutes.profile),
        child: UserAvatar(profile: profile, size: 40),
      ),
      actions: [
        const ThemeToggleButton(),
        RoundIconButton(
          icon: CuteIcons.gearSix,
          tooltip: l.openSettings,
          onPressed: () => open(AppRoutes.settings),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${l.homeToday} · $today', style: text.bodySmall),
          const SizedBox(height: Space.xs),
          Text(
            name.isEmpty ? l.homeToday : l.homeHello(name),
            style: text.headlineMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: Space.xl),
          DailyGoalCard(
            done: 0,
            goal: profile?.dailyGoal ?? UserProfile.defaultDailyGoal,
            streak: 0,
          ),
          const SizedBox(height: Space.xxl),
          Text(l.homeLearnTitle, style: text.titleLarge),
          const SizedBox(height: Space.md),
          _TileRow(
            left: LearningFeature.vocabulary,
            right: LearningFeature.flashcards,
            onOpen: (f) => open(AppRoutes.comingSoon(f.name)),
          ),
          const SizedBox(height: Space.md),
          _TileRow(
            left: LearningFeature.grammar,
            right: LearningFeature.progress,
            onOpen: (f) => open(AppRoutes.comingSoon(f.name)),
          ),
          const SizedBox(height: Space.md),
          FeatureTile(
            feature: LearningFeature.conversation,
            wide: true,
            onTap: () => open(AppRoutes.comingSoon(LearningFeature.conversation.name)),
          ),
        ],
      ),
    );
  }
}

class _TileRow extends StatelessWidget {
  const _TileRow({required this.left, required this.right, required this.onOpen});

  final LearningFeature left;
  final LearningFeature right;
  final ValueChanged<LearningFeature> onOpen;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: FeatureTile(feature: left, onTap: () => onOpen(left))),
          const SizedBox(width: Space.md),
          Expanded(child: FeatureTile(feature: right, onTap: () => onOpen(right))),
        ],
      ),
    );
  }
}
