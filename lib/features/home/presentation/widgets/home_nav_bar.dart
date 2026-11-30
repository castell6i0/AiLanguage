import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';
import '../home_tab.dart';

/// The bottom bar for the five tabs.
///
/// The raised circle springs from the old tab to the new one and the tab's
/// icon rises into it. Under the mouse, or a finger sliding along the bar,
/// icons swell like the macOS Dock; lifting the finger picks the tab under it.
class HomeNavBar extends StatefulWidget {
  const HomeNavBar({super.key, required this.current, required this.onSelect});

  final HomeTab current;
  final ValueChanged<HomeTab> onSelect;

  static const height = 68.0;

  /// Diameter of the raised circle, and how far it pokes above the bar.
  static const bubble = 60.0;
  static const bubbleRise = 22.0;

  /// Key of the raised circle, for tests.
  static const bubbleKey = ValueKey('home-nav-bubble');

  /// Key of a tab's resting (uncovered) icon, for tests.
  static ValueKey<String> iconKey(HomeTab tab) => ValueKey('home-nav-icon-${tab.name}');

  @override
  State<HomeNavBar> createState() => _HomeNavBarState();
}

typedef _Pose = ({double y, double scale});

class _HomeNavBarState extends State<HomeNavBar> with TickerProviderStateMixin {
  static const _tabs = HomeTab.values;
  static const _iconSize = 26.0;
  static const _iconRestY = 25.0;
  static const _ring = 4.0;

  /// Centre of the raised circle, measured from the top of the bar.
  static const _bubbleY = HomeNavBar.bubble / 2 - HomeNavBar.bubbleRise;

  /// Slightly springy: settles in about 300 ms with a small overshoot, and a
  /// tap mid-flight retargets from the current speed instead of restarting.
  static const _spring = SpringDescription(mass: 1, stiffness: 400, damping: 30);

  /// Dock magnification: extra scale and lift at the pointer, and how many
  /// cells either side the swell reaches.
  static const _swellScale = 0.4;
  static const _swellLift = 7.0;
  static const _reach = 1.6;

  late final AnimationController _slide = AnimationController.unbounded(
    vsync: this,
    value: widget.current.index.toDouble(),
  );
  late final AnimationController _dock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 260),
  );
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 240),
  );
  final _pointerX = ValueNotifier<double>(0);
  late final _repaint = Listenable.merge([_slide, _dock, _press, _pointerX]);

  double _cellW = 1;
  int? _activePointer;
  int? _pressed;

  bool get _motion => MotionScope.of(context);

  @override
  void didUpdateWidget(HomeNavBar old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current) _slideTo(widget.current.index);
  }

  @override
  void dispose() {
    _slide.dispose();
    _dock.dispose();
    _press.dispose();
    _pointerX.dispose();
    super.dispose();
  }

  void _slideTo(int index) {
    final target = index.toDouble();
    if (!_motion) {
      _slide.value = target;
      return;
    }
    _slide.animateWith(SpringSimulation(_spring, _slide.value, target, _slide.velocity)).then((_) {
      if (mounted) _slide.value = target;
    });
  }

  void _select(HomeTab tab) {
    if (tab != widget.current) HapticFeedback.selectionClick();
    widget.onSelect(tab);
  }

  int _cellAt(double x) => (x / _cellW).floor().clamp(0, _tabs.length - 1);

  // ---- Pointer: hover for the mouse, press-and-slide for touch. ----

  void _onHover(PointerHoverEvent e) {
    _pointerX.value = e.localPosition.dx;
    if (_motion) _dock.forward();
  }

  void _onExit(PointerExitEvent e) {
    if (_activePointer == null) _dock.reverse();
  }

  void _onDown(PointerDownEvent e) {
    if (_activePointer != null) return;
    _activePointer = e.pointer;
    _pointerX.value = e.localPosition.dx;
    _pressed = _cellAt(e.localPosition.dx);
    _press.forward();
    if (_motion) _dock.forward();
  }

  void _onMove(PointerMoveEvent e) {
    if (e.pointer != _activePointer) return;
    final cell = _cellAt(e.localPosition.dx);
    if (cell != _pressed) {
      _pressed = cell;
      // A light tick for each tab the finger slides over.
      HapticFeedback.selectionClick();
    }
    _pointerX.value = e.localPosition.dx;
  }

  void _onUp(PointerUpEvent e) {
    if (e.pointer != _activePointer) return;
    _activePointer = null;
    _press.reverse();
    final p = e.localPosition;
    // Sliding well off the bar before letting go cancels the pick.
    final onBar = p.dx >= 0 &&
        p.dx <= _cellW * _tabs.length &&
        p.dy >= -HomeNavBar.bubbleRise - Space.md &&
        p.dy <= HomeNavBar.height + Space.md;
    if (e.kind != PointerDeviceKind.mouse || !onBar) _dock.reverse();
    if (onBar) _select(_tabs[_cellAt(p.dx)]);
  }

  void _onCancel(PointerCancelEvent e) {
    if (e.pointer != _activePointer) return;
    _activePointer = null;
    _press.reverse();
    _dock.reverse();
  }

  // ---- Geometry. ----

  /// 0..1: how close the pointer is to position [p] (in cells), as a cosine
  /// bell like the Dock's falloff, times how present the pointer is.
  double _swellAt(double p) {
    if (_dock.value == 0) return 0;
    final d = (_pointerX.value / _cellW - (p + 0.5)).abs();
    if (d >= _reach) return 0;
    return (0.5 + 0.5 * math.cos(math.pi * d / _reach)) * Curves.easeOut.transform(_dock.value);
  }

  /// 0..1: how much the raised circle sits on cell [i].
  double _held(int i) {
    final d = (_slide.value - i).abs();
    if (d >= 1) return 0;
    final s = 1 - d;
    return s * s * (3 - 2 * s);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.line, width: 1.5)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: HomeNavBar.height,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
                child: LayoutBuilder(
                  builder: (context, box) {
                    _cellW = box.maxWidth / _tabs.length;
                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      onHover: _onHover,
                      onExit: _onExit,
                      child: Listener(
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: _onDown,
                        onPointerMove: _onMove,
                        onPointerUp: _onUp,
                        onPointerCancel: _onCancel,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: ExcludeSemantics(
                                child: AnimatedBuilder(
                                  animation: _repaint,
                                  builder: (context, _) => _scene(context, c),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (final t in _tabs)
                                  Expanded(
                                    child: _TabButton(
                                      tab: t,
                                      selected: t == widget.current,
                                      onActivate: () => _select(t),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Labels and resting icons, the raised circle over them, and the icons
  /// again in white, clipped to the circle, so an icon turns white exactly
  /// where the circle covers it.
  Widget _scene(BuildContext context, AppColors c) {
    final l = context.l10n;
    final labelStyle = Theme.of(context).textTheme.labelSmall;
    final pos = _slide.value;

    final bubbleSwell = _swellAt(pos);
    final grow = 1 + 0.1 * bubbleSwell;
    // A little squash and stretch while the circle travels.
    final stretch = (_slide.velocity.abs() * 0.006).clamp(0.0, 0.12);
    final bubble = Rect.fromCenter(
      center: Offset((pos + 0.5) * _cellW, _bubbleY - 5 * bubbleSwell),
      width: HomeNavBar.bubble * grow * (1 + stretch),
      height: HomeNavBar.bubble * grow * (1 - stretch * 0.6),
    );

    final poses = <_Pose>[
      for (var i = 0; i < _tabs.length; i++)
        () {
          final held = _held(i);
          final swell = _swellAt(i.toDouble());
          final dip = i == _pressed ? Curves.easeOut.transform(_press.value) : 0.0;
          final restY = _iconRestY - _swellLift * swell;
          return (
            y: restY + (bubble.center.dy - restY) * held,
            scale: (1 + _swellScale * swell) * (1 + 0.08 * held) * (1 - 0.12 * dip),
          );
        }(),
    ];

    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (i, t) in _tabs.indexed) ...[
          _label(i, t, l, labelStyle, c),
          _icon(i, t, poses[i], c.textSecondary, key: HomeNavBar.iconKey(t)),
        ],
        Positioned.fromRect(
          key: HomeNavBar.bubbleKey,
          rect: bubble,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.primary,
              shape: OvalBorder(side: BorderSide(color: c.surface, width: _ring)),
            ),
          ),
        ),
        Positioned.fill(
          child: ClipPath(
            clipper: _OvalClipper(bubble.deflate(_ring)),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final (i, t) in _tabs.indexed)
                  if ((i - pos).abs() < 1.5) _icon(i, t, poses[i], c.onPrimary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _icon(int i, HomeTab t, _Pose pose, Color color, {Key? key}) {
    return Positioned(
      left: i * _cellW,
      width: _cellW,
      top: pose.y - _iconSize / 2,
      height: _iconSize,
      child: Transform.scale(
        scale: pose.scale,
        child: Center(child: CuteIcon(t.icon, key: key, size: _iconSize, color: color)),
      ),
    );
  }

  Widget _label(int i, HomeTab t, AppLocalizations l, TextStyle? style, AppColors c) {
    final held = _held(i);
    final hover = Color.lerp(c.textSecondary, c.textPrimary, _swellAt(i.toDouble()) * 0.7)!;
    return Positioned(
      left: i * _cellW,
      width: _cellW,
      bottom: Space.sm + 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Text(
          t.label(l),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: style?.copyWith(
            color: Color.lerp(hover, c.onPrimarySoft, held),
            fontWeight: held > 0.5 ? FontWeight.w700 : null,
          ),
        ),
      ),
    );
  }
}

class _OvalClipper extends CustomClipper<Path> {
  _OvalClipper(this.oval);

  final Rect oval;

  @override
  Path getClip(Size size) => Path()..addOval(oval);

  @override
  bool shouldReclip(_OvalClipper old) => old.oval != oval;
}

/// The invisible, focusable button over each cell: screen readers and the
/// keyboard use it (pointer input is handled by the bar itself).
class _TabButton extends StatefulWidget {
  const _TabButton({required this.tab, required this.selected, required this.onActivate});

  final HomeTab tab;
  final bool selected;
  final VoidCallback onActivate;

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      label: widget.tab.semanticLabel(context.l10n),
      onTap: widget.onActivate,
      child: FocusableActionDetector(
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            widget.onActivate();
            return null;
          }),
        },
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: AnimatedContainer(
            duration: Motion.quick,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.control),
              border: Border.all(color: _focused ? c.primary : c.primary.withValues(alpha: 0), width: 2),
            ),
          ),
        ),
      ),
    );
  }
}
