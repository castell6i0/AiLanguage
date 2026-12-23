import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/cute_icons.dart';
import '../../../core/widgets/uni.dart';
import '../../../l10n/l10n.dart';
import '../../activity/domain/entities/activity.dart';
import '../../activity/presentation/activity_providers.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../profile/presentation/widgets/user_avatar.dart';
import '../../settings/presentation/widgets/appearance_buttons.dart';
import 'home_tab.dart';
import 'learning_feature.dart';
import 'widgets/orbit_stage.dart';
import 'widgets/space_backdrop.dart';
import 'widgets/streak_pill.dart';

/// Home is Uni's little universe: Uni floats over a moon while five stars,
/// one per section, circle it. The bottom bar lives in [HomeShell].
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final profile = ref.watch(currentProfileProvider).value;
    final activity = ref.watch(activitySummaryProvider).value ?? ActivitySummary.none;

    // Sections with a tab switch tabs (the bar's circle slides there);
    // flashcards and the chat open as a page on top. A star launched from the
    // orbit plays over either (see OrbitStage).
    void openFeature(LearningFeature f) => switch (f) {
      LearningFeature.flashcards => context.push(AppRoutes.flashcards),
      LearningFeature.conversation => context.push(AppRoutes.conversation),
      _ => context.go(HomeTab.of(f)!.location),
    };

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: SpaceBackdrop()),
          const Positioned.fill(child: SpaceTwinkle()),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
                      child: Row(
                        children: [
                          RoundIconButton(
                            icon: CuteIcons.user,
                            tooltip: l.openProfile,
                            onPressed: () => context.push(AppRoutes.profile),
                            child: UserAvatar(profile: profile, size: 40),
                          ),
                          const SizedBox(width: Space.sm),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: StreakPill(
                                streak: activity.streak,
                                done: activity.doneToday,
                                goal: profile?.dailyGoal ?? UserProfile.defaultDailyGoal,
                                onTap: () => openFeature(LearningFeature.progress),
                              ),
                            ),
                          ),
                          const SizedBox(width: Space.sm),
                          const ThemeToggleButton(),
                          const SizedBox(width: Space.sm),
                          RoundIconButton(
                            icon: CuteIcons.gearSix,
                            tooltip: l.openSettings,
                            onPressed: () => context.push(AppRoutes.settings),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: OrbitStage(
                        tone: UniPalette.toneFromId(profile?.avatar),
                        onOpen: openFeature,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
