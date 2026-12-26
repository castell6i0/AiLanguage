import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import 'app_buttons.dart';
import 'cute_icons.dart';
import 'sparkle.dart';
import 'uni_backdrop.dart';

class PageShell extends StatefulWidget {
  const PageShell({
    super.key,
    required this.child,
    this.leading,
    this.actions = const [],
    this.dreamy = false,
    this.uniBehind = false,
    this.scrollable = true,
    this.title,
    this.header,
    this.footer,
    this.inset = Space.xl,
    this.fill = false,
  });

  final Widget child;
  final Widget? leading;
  final List<Widget> actions;

  /// Paints the starry sky behind the page; its stars circle the page's
  /// [SkyCenter] (usually Uni).
  final bool dreamy;

  /// Paints a blurred Uni behind the page.
  final bool uniBehind;
  final bool scrollable;

  /// Small, on the bar's line, after the back button.
  final String? title;

  /// Takes the title's place.
  final Widget? header;

  /// Stays at the bottom while the page scrolls.
  final Widget? footer;

  /// The page's side margins.
  final double inset;

  /// Gives [child] at least the height of the screen, so a [Spacer] in it works.
  final bool fill;

  @override
  State<PageShell> createState() => _PageShellState();
}

class _PageShellState extends State<PageShell> {
  final _skyCenter = GlobalKey(debugLabel: 'sky-center');

  @override
  Widget build(BuildContext context) {
    final PageShell(:leading, :actions, :child, :dreamy, :scrollable, :title, :header, :footer, :inset, :fill) = widget;
    final hasBar = leading != null || actions.isNotEmpty;
    final edge = EdgeInsets.fromLTRB(inset, Space.lg, inset, Space.xxl);
    final page = Scaffold(
      body: Stack(
        children: [
          if (widget.uniBehind) const Positioned.fill(child: UniBackdrop()),
          if (dreamy) Positioned.fill(child: DreamySky(anchor: _skyCenter)),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
                child: Column(
                  children: [
                    if (hasBar)
                      Padding(
                        padding: EdgeInsets.fromLTRB(title == null && header == null ? Space.xl : Space.md, Space.md, Space.xl, 0),
                        child: Row(
                          children: [
                            leading ?? const SizedBox.shrink(),
                            Expanded(
                              child: title == null
                                  ? header ?? const SizedBox.shrink()
                                  : Semantics(
                                      header: true,
                                      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
                                    ),
                            ),
                            for (final (i, a) in actions.indexed) ...[
                              if (i > 0 || header != null) const SizedBox(width: Space.sm),
                              a,
                            ],
                          ],
                        ),
                      ),
                    Expanded(
                      child: fill
                          ? CustomScrollView(
                              slivers: [
                                SliverFillRemaining(
                                  hasScrollBody: false,
                                  child: Padding(padding: edge, child: child),
                                ),
                              ],
                            )
                          : scrollable
                          ? SingleChildScrollView(padding: edge, child: child)
                          : Padding(padding: edge, child: child),
                    ),
                    ?footer,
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
  const AppBackButton({super.key, this.fallback = '/', this.plain = false});

  final String fallback;

  /// See [RoundIconButton.plain].
  final bool plain;

  @override
  Widget build(BuildContext context) {
    return RoundIconButton(
      icon: CuteIcons.arrowLeft,
      tooltip: context.l10n.back,
      plain: plain,
      onPressed: () => context.canPop() ? context.pop() : context.go(fallback),
    );
  }
}
