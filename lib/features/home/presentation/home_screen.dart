import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/cute_icons.dart';
import '../../../core/widgets/uni.dart';
import '../../../l10n/l10n.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../profile/presentation/widgets/user_avatar.dart';
import '../../settings/presentation/widgets/appearance_buttons.dart';
import 'home_tab.dart';
import 'learning_feature.dart';
import 'widgets/library_backdrop.dart';
import 'widgets/library_stage.dart';
import 'widgets/streak_card.dart';

/// Home is Uni's library: Uni reads in front of the bookshelves, and the
/// bookcase's books lead to each section. The bottom bar lives in [HomeShell].
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final profile = ref.watch(currentProfileProvider).value;

    // Sections with a tab switch tabs (the bar's circle slides there); the
    // rest open as a page on top with the star transition.
    void openFeature(LearningFeature f) {
      final tab = HomeTab.of(f);
      if (tab != null) {
        context.go(tab.location);
      } else {
        context.push(AppRoutes.comingSoon(f.name));
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: LibraryBackdrop()),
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
                          const Spacer(),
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
                      child: StreakCard(
                        streak: 0,
                        done: 0,
                        goal: profile?.dailyGoal ?? UserProfile.defaultDailyGoal,
                        onTap: () => openFeature(LearningFeature.progress),
                      ),
                    ),
                    Expanded(
                      child: LibraryStage(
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
