import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import 'app_buttons.dart';
import 'cute_icons.dart';
import 'sparkle.dart';

class PageShell extends StatefulWidget {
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

  /// Paints the starry sky behind the page; its stars circle the page's
  /// [SkyCenter] (usually Uni).
  final bool dreamy;
  final bool scrollable;

  @override
  State<PageShell> createState() => _PageShellState();
}

class _PageShellState extends State<PageShell> {
  final _skyCenter = GlobalKey(debugLabel: 'sky-center');

  @override
  Widget build(BuildContext context) {
    final PageShell(:leading, :actions, :child, :dreamy, :scrollable) = widget;
    final hasBar = leading != null || actions.isNotEmpty;
    const edge = EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.xxl);
    final page = Scaffold(
      body: Stack(
        children: [
          if (dreamy) Positioned.fill(child: DreamySky(anchor: _skyCenter)),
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
    return dreamy ? _SkyCenterScope(anchor: _skyCenter, child: page) : page;
  }
}

/// Marks what the dreamy sky's stars circle around, usually Uni. Use at most
/// one per page; outside a dreamy [PageShell] it does nothing.
class SkyCenter extends StatelessWidget {
  const SkyCenter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final anchor = context.dependOnInheritedWidgetOfExactType<_SkyCenterScope>()?.anchor;
    return anchor == null ? child : KeyedSubtree(key: anchor, child: child);
  }
}

class _SkyCenterScope extends InheritedWidget {
  const _SkyCenterScope({required this.anchor, required super.child});

  final GlobalKey anchor;

  @override
  bool updateShouldNotify(_SkyCenterScope old) => old.anchor != anchor;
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
