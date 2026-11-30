import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'home_tab.dart';
import 'widgets/home_nav_bar.dart';

/// Frame around the five tabs: the tab content above, and the bottom bar that
/// stays on screen while the user moves between tabs.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: HomeNavBar(
        current: HomeTab.values[shell.currentIndex],
        // Tapping the current tab again takes it back to its first page.
        onSelect: (tab) => shell.goBranch(tab.index, initialLocation: tab.index == shell.currentIndex),
      ),
    );
  }
}
