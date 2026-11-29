import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import 'app_buttons.dart';
import 'cute_icons.dart';
import 'sparkle.dart';

class PageShell extends StatelessWidget {
  const PageShell({
    super.key,
    required this.child,
    this.leading,
    this.actions = const [],
    this.dreamy = false,
    this.scrollable = true,
  });

  final Widget child;
  final Widget? leading;
  final List<Widget> actions;
  final bool dreamy;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final hasBar = leading != null || actions.isNotEmpty;
    const edge = EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.xxl);
    return Scaffold(
      body: Stack(
        children: [
          if (dreamy) const Positioned.fill(child: DreamySky()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
                child: Column(
                  children: [
                    if (hasBar)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, 0),
                        child: Row(
                          children: [
                            leading ?? const SizedBox.shrink(),
                            const Spacer(),
                            for (final (i, a) in actions.indexed) ...[
                              if (i > 0) const SizedBox(width: Space.sm),
                              a,
                            ],
                          ],
                        ),
                      ),
                    Expanded(
                      child: scrollable
                          ? SingleChildScrollView(padding: edge, child: child)
                          : Padding(padding: edge, child: child),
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

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.fallback = '/'});

  final String fallback;

  @override
  Widget build(BuildContext context) {
    return RoundIconButton(
      icon: CuteIcons.arrowLeft,
      tooltip: context.l10n.back,
      onPressed: () => context.canPop() ? context.pop() : context.go(fallback),
    );
  }
}
