import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/motion/star_launch.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/icon_star.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../home_tab.dart';
import '../learning_feature.dart';
import 'space_backdrop.dart';

/// The playable part of Home: Uni floats in the middle while five stars, one
/// per section, circle it on a tilted orbit. Pointing at, pressing or focusing
/// a star stops the orbit and swells the star; tapping it launches the star
/// (see [StarLauncher]) and calls [onOpen] to navigate.
class OrbitStage extends StatefulWidget {
  const OrbitStage({super.key, required this.tone, required this.onOpen});

  final UniTone tone;
  final ValueChanged<LearningFeature> onOpen;

  /// The stars in orbit order (and keyboard order).
  static const order = [
    LearningFeature.vocabulary,
    LearningFeature.flashcards,
    LearningFeature.grammar,
    LearningFeature.conversation,
    LearningFeature.progress,
  ];

  static ValueKey<String> starKey(LearningFeature f) => ValueKey('home-star-${f.name}');
  static const uniKey = ValueKey('home-uni');
  static ValueKey<String> ringKey(LearningFeature f) => ValueKey('home-star-ring-${f.name}');

  /// Room kept free at the bottom for the bottom bar's raised circle.
  static const bottomGap = 30.0;
  static const starRadius = 30.0;
  static const labelWidth = 104.0;
  static const labelHeight = 24.0;

  @override
  State<OrbitStage> createState() => _OrbitStageState();
}

/// The stage's layout for one size; see the Home spec, section 2.2.
class _Geometry {
  _Geometry(Size size)
    : cx = size.width / 2,
      cy = 0.46 * (size.height - OrbitStage.bottomGap),
      rx = size.width / 2 - 56 {
    final usable = size.height - OrbitStage.bottomGap;
    // A tall orbit, so stars pass above and below Uni rather than behind it.
    ry = math.max(0.0, math.min(0.8 * rx, math.min(cy - 60, usable - cy - 72)));
    // Uni stays clear of the labels under the side stars (labels are 104 wide).
    final room = math.min((ry - 4) / 0.46, (rx - OrbitStage.labelWidth / 2 - 8) / 0.46);
    uni = math.min(0.40 * size.width, math.min(0.30 * usable, room)).clamp(88.0, 184.0);
  }

  /// Tilt of the orbit: its right end sits higher.
  static const tilt = -0.2;

  final double cx;
  final double cy;
  final double rx;
  late final double ry;

  /// Uni's size.
  late final double uni;

  /// Point on the orbit at angle [a]; sin(a) is how near it is (+1 in front).
  Offset at(double a) {
    final x = rx * math.cos(a), y = ry * math.sin(a);
    return Offset(cx + x * math.cos(tilt) - y * math.sin(tilt), cy + x * math.sin(tilt) + y * math.cos(tilt));
  }
}

class _OrbitStageState extends State<OrbitStage> with TickerProviderStateMixin {
  static const _resumeAfter = Duration(milliseconds: 600);

  /// One lap every 40 s, and a 12 s loop for Uni's drift and the twinkles.
  late final AnimationController _orbit = AnimationController(vsync: this, duration: const Duration(seconds: 40));
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 12));
  late final List<AnimationController> _swell = [
    for (final _ in OrbitStage.order)
      AnimationController(vsync: this, duration: Motion.quick, reverseDuration: Motion.medium),
  ];
  late final List<Animation<double>> _swellCurve = [
    for (final c in _swell)
      CurvedAnimation(parent: c, curve: Curves.easeOutBack, reverseCurve: Curves.easeOutCubic.flipped),
  ];
  late final List<FocusNode> _focusNodes = [
    for (final f in OrbitStage.order) FocusNode(debugLabel: 'home-star-${f.name}'),
  ];

  final _hovered = <LearningFeature>{};
  final _held = <LearningFeature>{};
  final _focused = <LearningFeature>{};
  Timer? _resume;

  bool _motion = true;

  /// Motion turned off, or a screen reader is on: everything holds still.
  bool _still = false;

  /// False while Home is hidden behind another tab or page.
  bool _visible = true;
  bool _started = false;

  StarLauncher get _launcher => StarLauncher.instance;

  bool _engaged(LearningFeature f) => _hovered.contains(f) || _held.contains(f) || _focused.contains(f);

  bool get _anyEngaged => _hovered.isNotEmpty || _held.isNotEmpty || _focused.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _launcher.phase.addListener(_onPhase);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = MotionScope.of(context);
    _still = !_motion || MediaQuery.accessibleNavigationOf(context);
    _visible = TickerMode.valuesOf(context).enabled;
    for (final (i, f) in OrbitStage.order.indexed) {
      if (_still) _swell[i].value = _engaged(f) ? 1 : 0;
    }
    _sync(now: !_started);
    _started = true;
  }

  @override
  void dispose() {
    _launcher.phase.removeListener(_onPhase);
    _resume?.cancel();
    _orbit.dispose();
    _drift.dispose();
    for (final c in _swell) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _onPhase() {
    setState(() {});
    _sync();
  }

  /// Stops the orbit while anything holds it, and lets it run again a moment
  /// after the last thing lets go (or at once on first show).
  void _sync({bool now = false}) {
    _resume?.cancel();
    final frozen = _still || !_visible || _anyEngaged || _launcher.phase.value != StarLaunchPhase.idle;
    if (frozen) {
      _orbit.stop();
    } else if (!_orbit.isAnimating) {
      if (now) {
        _orbit.repeat();
      } else {
        _resume = Timer(_resumeAfter, () {
          if (mounted) _sync(now: true);
        });
      }
    }
    if (_still) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  void _engage(Set<LearningFeature> set, LearningFeature f, bool on) {
    if (on == set.contains(f)) return;
    setState(() => on ? set.add(f) : set.remove(f));
    final i = OrbitStage.order.indexOf(f);
    if (_still) {
      _swell[i].value = _engaged(f) ? 1 : 0;
    } else if (_engaged(f)) {
      _swell[i].forward();
    } else {
      _swell[i].reverse();
    }
    _sync();
  }

  void _open(LearningFeature f, {required Offset center, required double radius, required Color fill}) {
    if (_launcher.phase.value != StarLaunchPhase.idle) return;
    // The launch follows the motion setting even when a screen reader holds
    // the orbit still.
    if (_motion) {
      final stage = context.findRenderObject()! as RenderBox;
      final body = Scaffold.of(context).context.findRenderObject()! as RenderBox;
      final bodySize = body.size;
      HapticFeedback.lightImpact();
      _launcher.launch(
        StarLaunch(
          origin: stage.localToGlobal(center),
          radius: radius,
          center: body.localToGlobal(bodySize.center(Offset.zero)),
          bigRadius: (0.22 * bodySize.shortestSide).clamp(72.0, 104.0),
          fill: fill,
          icon: f.icon,
          tag: f.name,
          label: f.title(context.l10n),
        ),
      );
      // The stage forgets pointer and focus state: the pointer's exit may
      // never arrive while Home is covered.
      setState(() {
        _hovered.clear();
        _held.clear();
        _focused.clear();
      });
      for (final c in _swell) {
        c.value = 0;
      }
      for (final n in _focusNodes) {
        if (n.hasFocus) n.unfocus();
      }
    }
    widget.onOpen(f);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final palette = SpacePalette.of(context);
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(color: c.textPrimary);
    final launching = _launcher.phase.value != StarLaunchPhase.idle;
    final away = _launcher.pending?.tag;

    return Semantics(
      container: true,
      label: l.homeStarsLabel,
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: LayoutBuilder(
          builder: (context, box) {
            final g = _Geometry(box.biggest);
            return AnimatedBuilder(
              animation: Listenable.merge([_orbit, _drift, ..._swell]),
              builder: (context, _) {
                final theta = math.pi / 2 + (_still ? 0 : 2 * math.pi * _orbit.value);
                final clock = _still ? 0.0 : _drift.value;
                final stars = [
                  for (final (i, f) in OrbitStage.order.indexed)
                    _star(i, f, g, theta + i * 2 * math.pi / 5, clock, palette.stars[i]),
                ];
                final back = stars.where((s) => s.near < 0).toList()..sort((a, b) => a.near.compareTo(b.near));
                final front = stars.where((s) => s.near >= 0).toList()..sort((a, b) => a.near.compareTo(b.near));

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _orbitLine(g, palette.orbitLine, front: false),
                    for (final s in back) _button(s, l, away == s.feature.name),
                    _uni(g, clock, launching),
                    _orbitLine(g, palette.orbitLine, front: true),
                    for (final s in front) _button(s, l, away == s.feature.name),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              for (final s in stars) ...[
                                if (_focused.contains(s.feature) || (_still && _engaged(s.feature)))
                                  Positioned.fromRect(
                                    key: OrbitStage.ringKey(s.feature),
                                    rect: Rect.fromCircle(center: s.center, radius: s.radius + 4),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: c.primary, width: 2),
                                      ),
                                    ),
                                  ),
                                _label(s, l, labelStyle, c, hidden: away == s.feature.name),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _orbitLine(_Geometry g, Color color, {required bool front}) => Positioned.fill(
    child: IgnorePointer(
      child: CustomPaint(painter: _OrbitPainter(g, color, front: front)),
    ),
  );

  _Star _star(int i, LearningFeature f, _Geometry g, double angle, double clock, Color fill) {
    final near = math.sin(angle);
    final depth = (near + 1) / 2;
    final wave = math.sin(2 * math.pi * (3 * clock + i / 5));
    final swell = 1 + (_still ? 0.1 : 0.2) * _swellCurve[i].value;
    return _Star(
      index: i,
      feature: f,
      center: g.at(angle),
      near: near,
      radius: OrbitStage.starRadius * (0.8 + 0.2 * depth) * (1 + 0.035 * wave) * swell,
      alpha: 0.75 + 0.25 * depth,
      glint: math.pow(math.max(0.0, wave), 2).toDouble(),
      fill: fill,
    );
  }

  /// Labels of stars on the far half sit above them, the rest below, so a
  /// label always points away from Uni.
  bool _labelAbove(_Star s) => s.near < 0;

  /// Top of a star's label pill.
  double _labelTop(_Star s) =>
      _labelAbove(s) ? s.center.dy - s.radius - 2 - OrbitStage.labelHeight : s.center.dy + 0.81 * s.radius + Space.xs;

  /// Labels fade out and back in as their star crosses the side of the orbit
  /// and the label changes side; a star someone points at keeps its label.
  double _labelFade(_Star s) => _still || _engaged(s.feature) ? 1 : ((s.near.abs() - 0.02) / 0.1).clamp(0.0, 1.0);

  Widget _button(_Star s, AppLocalizations l, bool away) {
    final f = s.feature;
    final half = math.max(24.0, s.radius);
    // Covers the star (at least 48 square) and its label.
    final labelTop = _labelTop(s);
    final rect = Rect.fromLTRB(
      s.center.dx - OrbitStage.labelWidth / 2,
      math.min(s.center.dy - half, labelTop),
      s.center.dx + OrbitStage.labelWidth / 2,
      math.max(s.center.dy + half, labelTop + OrbitStage.labelHeight),
    );
    void open() => _open(f, center: s.center, radius: s.radius, fill: s.fill);
    return Positioned.fromRect(
      key: OrbitStage.starKey(f),
      rect: rect,
      child: Semantics(
        container: true,
        button: true,
        label: f.title(l),
        hint: f.hint(l),
        sortKey: OrdinalSortKey(s.index.toDouble()),
        onTap: open,
        excludeSemantics: true,
        child: FocusTraversalOrder(
          order: NumericFocusOrder(s.index.toDouble()),
          child: FocusableActionDetector(
            focusNode: _focusNodes[s.index],
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  open();
                  return null;
                },
              ),
            },
            onShowFocusHighlight: (on) => _engage(_focused, f, on),
            // A plain region: the detector's hover highlight waits for the
            // keyboard highlight mode, but a mouse over a star always counts.
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => _engage(_hovered, f, true),
              onExit: (_) => _engage(_hovered, f, false),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) {
                  HapticFeedback.selectionClick();
                  _engage(_held, f, true);
                },
                onTapCancel: () => _engage(_held, f, false),
                onTap: open,
                child: away
                    ? const SizedBox.expand()
                    : Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: s.center.dx - rect.left - s.radius,
                            top: s.center.dy - rect.top - s.radius,
                            child: IconStar(
                              radius: s.radius,
                              fill: s.fill,
                              icon: f.icon,
                              alpha: s.alpha,
                              glint: _still ? 0 : s.glint,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(_Star s, AppLocalizations l, TextStyle? style, AppColors c, {required bool hidden}) {
    final f = s.feature;
    final above = _labelAbove(s);
    final fade = _labelFade(s);
    // A box taller than the pill, held at the star's side, so larger text grows
    // away from the star.
    const box = 2 * OrbitStage.labelHeight;
    return Positioned(
      key: ValueKey('home-star-label-${f.name}'),
      left: s.center.dx - OrbitStage.labelWidth / 2,
      top: above ? _labelTop(s) + OrbitStage.labelHeight - box : _labelTop(s),
      width: OrbitStage.labelWidth,
      height: box,
      child: Align(
        alignment: above ? Alignment.bottomCenter : Alignment.topCenter,
        child: AnimatedOpacity(
          opacity: hidden ? 0 : fade,
          duration: const Duration(milliseconds: 100),
          child: Container(
            constraints: const BoxConstraints(minHeight: OrbitStage.labelHeight),
            padding: const EdgeInsets.symmetric(horizontal: Space.sm),
            decoration: BoxDecoration(
              color: c.surface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.line),
            ),
            // Centred but only as tall as the text: the box around is taller.
            child: Align(
              heightFactor: 1,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Text(
                  HomeTab.of(f)?.label(l) ?? f.title(l),
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _uni(_Geometry g, double clock, bool launching) {
    final size = g.uni;
    final drift = -6 * math.sin(2 * math.pi * 3 * clock);
    final joy = launching ? 1.0 : (_anyEngaged ? 0.6 : 0.0);
    return Positioned(
      left: g.cx - size / 2,
      top: g.cy - size / 2 + drift,
      width: size,
      height: size,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Transform.rotate(
            angle: 0.03 * math.sin(2 * math.pi * 2 * clock),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: joy),
              duration: Motion.medium,
              curve: Curves.easeOut,
              builder: (context, j, _) => Uni(
                key: OrbitStage.uniKey,
                size: size,
                tone: widget.tone,
                orbit: false,
                face: UniFace(joy: j),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One star's pose for the current frame.
class _Star {
  const _Star({
    required this.index,
    required this.feature,
    required this.center,
    required this.near,
    required this.radius,
    required this.alpha,
    required this.glint,
    required this.fill,
  });

  final int index;
  final LearningFeature feature;
  final Offset center;

  /// -1 (far, behind Uni) to 1 (near, in front).
  final double near;
  final double radius;
  final double alpha;
  final double glint;
  final Color fill;
}

/// One half of the orbit's line, so the front half can pass over Uni.
class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.g, this.color, {required this.front});

  final _Geometry g;
  final Color color;
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(g.cx, g.cy);
    canvas.rotate(_Geometry.tilt);
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: g.rx * 2, height: g.ry * 2),
      front ? 0 : math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.color != color || old.g.rx != g.rx || old.g.ry != g.ry || old.g.cx != g.cx || old.g.cy != g.cy;
}
