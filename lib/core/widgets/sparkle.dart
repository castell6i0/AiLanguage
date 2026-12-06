import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../motion/motion_scope.dart';
import '../theme/app_colors.dart';

Path sparklePath(Offset c, double r) {
  final k = r * 0.22;
  return Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
    ..close();
}

/// A soft five-point star with rounded tips: the "moe" star used by page
/// transitions and Home's orbit. [r] is the tip radius; the inner corners sit at
/// [inner] × r, so the star fully covers a circle of roughly that radius.
Path moeStarPath(Offset c, double r, {double rotation = 0, double inner = 0.5}) {
  final points = <Offset>[
    for (var i = 0; i < 10; i++)
      c +
          Offset.fromDirection(
            rotation - math.pi / 2 + i * math.pi / 5,
            i.isEven ? r : r * inner,
          ),
  ];
  final path = Path();
  for (var i = 0; i < points.length; i++) {
    final v = points[i];
    final prev = points[(i + points.length - 1) % points.length];
    final next = points[(i + 1) % points.length];
    final k = i.isEven ? 0.2 : 0.1;
    final a = Offset.lerp(v, prev, k)!;
    final b = Offset.lerp(v, next, k)!;
    i == 0 ? path.moveTo(a.dx, a.dy) : path.lineTo(a.dx, a.dy);
    path.quadraticBezierTo(v.dx, v.dy, b.dx, b.dy);
  }
  return path..close();
}

class Sparkle extends StatelessWidget {
  const Sparkle({super.key, this.size = 16, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SparklePainter(color ?? context.colors.sparkle),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(sparklePath(size.center(Offset.zero), size.width / 2), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color;
}

/// The night-sky backdrop behind Uni's screens: sparkles circle Uni like
/// little planets on tilted paths, each with a tiny moon and a short trail.
/// A star looks bigger and brighter on the near half of its path and slips
/// behind Uni (and the page) on the far half.
class DreamySky extends StatefulWidget {
  const DreamySky({super.key, this.anchor});

  /// The widget the stars circle, usually Uni. Without one they circle a
  /// point a little above the middle of the screen.
  final GlobalKey? anchor;

  @override
  State<DreamySky> createState() => _DreamySkyState();
}

/// One star's path around the anchor.
class _Orbit {
  const _Orbit(this.rx, this.ry, this.tilt, this.laps, this.phase, this.size);

  /// Ellipse radii as shares of the sky's width and height.
  final double rx;
  final double ry;
  final double tilt;

  /// Whole laps per sky loop, so the loop is seamless; negative runs clockwise.
  final int laps;
  final double phase;
  final double size;
}

class _DreamySkyState extends State<DreamySky> with SingleTickerProviderStateMixin {
  /// One loop of the whole sky.
  static const _loop = Duration(seconds: 120);

  static const _orbits = [
    _Orbit(0.40, 0.17, -0.22, 5, 3.6, 10), // a lap every 24 s
    _Orbit(0.44, 0.25, 0.24, -4, 5.6, 12), // 30 s
    _Orbit(0.47, 0.33, -0.10, 3, 2.3, 6), // 40 s
    _Orbit(0.36, 0.12, 0.38, 6, 0.4, 6), // 20 s
    _Orbit(0.46, 0.29, -0.36, -4, 1.2, 7), // 30 s
    _Orbit(0.43, 0.38, 0.12, 2, 4.4, 5), // 60 s
  ];

  late final AnimationController _clock = AnimationController(vsync: this, duration: _loop);
  final _sky = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MotionScope.of(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// Centre of the anchor in the sky's coordinates, read at paint time so it
  /// follows the anchor wherever the page lays it out.
  Offset? _anchorCenter() {
    final sky = _sky.currentContext?.findRenderObject();
    final target = widget.anchor?.currentContext?.findRenderObject();
    if (sky is! RenderBox || target is! RenderBox) return null;
    if (!sky.attached || !target.attached || !sky.hasSize || !target.hasSize) return null;
    return sky.globalToLocal(target.localToGlobal(target.size.center(Offset.zero)));
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: _sky,
          size: Size.infinite,
          painter: _SkyPainter(color: context.colors.sparkle, clock: _clock, anchor: _anchorCenter),
        ),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.color, required this.clock, required this.anchor}) : super(repaint: clock);

  final Color color;
  final Animation<double> clock;
  final Offset? Function() anchor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = anchor() ?? Offset(size.width / 2, size.height * 0.4);
    final v = clock.value;
    for (final (i, o) in _DreamySkyState._orbits.indexed) {
      final rx = size.width * o.rx;
      final ry = size.height * o.ry;
      final cosT = math.cos(o.tilt), sinT = math.sin(o.tilt);
      Offset at(double angle) {
        final x = rx * math.cos(angle), y = ry * math.sin(angle);
        return center + Offset(x * cosT - y * sinT, x * sinT + y * cosT);
      }

      final dir = o.laps.sign.toDouble();
      final a = o.phase + 2 * math.pi * o.laps * v;
      final near = (math.sin(a) + 1) / 2;
      final twinkle = 1 + 0.14 * math.sin(2 * math.pi * 40 * v + i * 1.7);
      final r = o.size * (0.7 + 0.45 * near) * twinkle;
      final alpha = 0.4 + 0.45 * near;

      // A short trail of fading dust behind the star.
      for (var k = 1; k <= 5; k++) {
        final fade = 1 - k / 6;
        canvas.drawCircle(
          at(a - dir * k * 0.035),
          math.max(0.8, r * 0.16 * fade),
          Paint()..color = color.withValues(alpha: alpha * 0.45 * fade),
        );
      }

      final c = at(a);
      canvas.drawPath(sparklePath(c, r), Paint()..color = color.withValues(alpha: alpha));
      // Its little moon, a lap every 4 s.
      canvas.drawCircle(
        c + Offset.fromDirection(dir * 2 * math.pi * 30 * v + i * 2.1, r * 2.3),
        math.max(1.2, r * 0.22),
        Paint()..color = color.withValues(alpha: alpha * 0.65),
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.color != color || old.clock != clock;
}
