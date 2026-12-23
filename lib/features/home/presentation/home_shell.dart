import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/motion/star_launch.dart';
import 'home_tab.dart';
import 'widgets/home_nav_bar.dart';

/// Frame around the five tabs: the tab content above, and the bottom bar that
/// stays on screen while the user moves between tabs.
///
/// While a star from Home is launching, input is held off, and the bar's
/// circle stays on Home until the star starts to bloom.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: StarLauncher.instance.phase,
      builder: (context, phase, _) {
        final busy = phase != StarLaunchPhase.idle;
        final rising = phase == StarLaunchPhase.lift || phase == StarLaunchPhase.twinkle;
        return AbsorbPointer(
          absorbing: busy,
          child: Scaffold(
            body: shell,
            bottomNavigationBar: HomeNavBar(
              current: rising ? HomeTab.home : HomeTab.values[shell.currentIndex],
              onSelect: (tab) {
                if (busy) return;
                // Talk is a chat on top, so leaving it comes back to the tab the learner was on.
                if (tab == HomeTab.conversation) {
                  context.push(AppRoutes.conversation);
                  return;
                }
                // Tapping the current tab again takes it back to its first page.
                shell.goBranch(tab.index, initialLocation: tab.index == shell.currentIndex);
              },
            ),
          ),
        );
      },
    );
  }
}
