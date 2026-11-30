import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../widgets/sparkle.dart';
import 'motion_scope.dart';
import 'pointer_tracker.dart';

/// Opens a page through a "moe" star: a little smiling star pops up where the
/// user tapped, rests a moment so its face can be seen, then zooms out at an
/// even, unhurried pace until the new page fills the screen. Going back plays
/// the same thing in reverse.
class StarPage<T> extends CustomTransitionPage<T> {
  StarPage({required LocalKey key, required super.child, super.name})
      : super(
          key: key,
          transitionDuration: Motion.star,
          reverseTransitionDuration: Motion.starReverse,
          transitionsBuilder: (context, animation, secondaryAnimation, child) => StarTransition(
            originKey: key,
            animation: animation,
            child: child,
          ),
        );
}

class StarTransition extends StatefulWidget {
  const StarTransition({
    super.key,
    required this.originKey,
    required this.animation,
    required this.child,
  });

  final LocalKey originKey;
  final Animation<double> animation;
  final Widget child;

  @override
  State<StarTransition> createState() => _StarTransitionState();
}

class _StarTransitionState extends State<StarTransition> {
  late final Offset? _origin = PointerTracker.instance.originFor(widget.originKey);

  @override
  void dispose() {
    PointerTracker.instance.release(widget.originKey);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!MotionScope.of(context)) {
      return FadeTransition(opacity: widget.animation, child: widget.child);
    }
    final c = context.colors;
    final ink = _StarInk(fill: c.moon, rim: c.sun, face: _faceInk, blush: c.blush, sparkles: [
      c.sparkle,
      c.blush,
      c.moon,
    ]);
    return AnimatedBuilder(
      animation: widget.animation,
      child: widget.child,
      builder: (context, child) {
        final t = widget.animation.value;
        // Once settled, drop the clip and overlay entirely so the page renders
        // (and hit-tests) exactly like a normal page.
        if (t >= 1) return child!;
        final frame = _StarFrame(t: t, origin: _origin);
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(clipper: _StarClipper(frame), child: child),
            IgnorePointer(child: CustomPaint(painter: _StarPainter(frame, ink))),
          ],
        );
      },
    );
  }
}

/// Same ink as Uni's eyes, so the star reads as part of the mascot family.
const _faceInk = Color(0xFF34275F);

class _StarInk {
  const _StarInk({
    required this.fill,
    required this.rim,
    required this.face,
    required this.blush,
    required this.sparkles,
  });

  final Color fill;
  final Color rim;
  final Color face;
  final Color blush;
  final List<Color> sparkles;
}

/// Geometry of the star for one animation value `t` in [0, 1].
class _StarFrame {
  _StarFrame({required this.t, required this.origin})
      : pop = (t / _popEnd).clamp(0.0, 1.0),
        rest = ((t - _popEnd) / (_restEnd - _popEnd)).clamp(0.0, 1.0),
        grow = ((t - _restEnd) / (1 - _restEnd)).clamp(0.0, 1.0);

  /// Shares of the animation: the little star pops in until [_popEnd], rests
  /// until [_restEnd] so its face is seen, and grows for the rest.
  static const _popEnd = 0.15;
  static const _restEnd = 0.35;
  static const popRadius = 36.0;
  static const _inner = 0.5;

  final double t;
  final Offset? origin;
  final double pop;
  final double rest;
  final double grow;

  Offset center(Size size) => origin ?? Offset(size.width / 2, size.height * 0.46);

  /// Tip radius at which the star's inner corners clear every screen corner.
  double coverRadius(Size size) {
    final o = center(size);
    final dx = math.max(o.dx, size.width - o.dx);
    final dy = math.max(o.dy, size.height - o.dy);
    return math.sqrt(dx * dx + dy * dy) / _inner * 1.08;
  }

  double radius(Size size) {
    if (grow <= 0) {
      // Pop with a little overshoot, then breathe once while resting.
      return popRadius * Curves.easeOutBack.transform(pop) * (1 + 0.06 * math.sin(rest * math.pi));
    }
    // The radius grows by the same factor every moment, so the zoom looks
    // even instead of rushing at the end; eased in and out.
    final eased = Curves.easeInOutSine.transform(grow);
    return popRadius * math.pow(coverRadius(size) / popRadius, eased).toDouble();
  }

  double get rotation => -0.6 + 1.5 * Curves.easeOutCubic.transform(t);

  Path path(Size size, {double extra = 0}) =>
      moeStarPath(center(size), radius(size) + extra, rotation: rotation, inner: _inner);
}

class _StarClipper extends CustomClipper<Path> {
  _StarClipper(this.frame);

  final _StarFrame frame;

  @override
  Path getClip(Size size) => frame.grow <= 0 ? Path() : frame.path(size);

  @override
  bool shouldReclip(_StarClipper old) => old.frame.t != frame.t;
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.frame, this.ink);

  final _StarFrame frame;
  final _StarInk ink;

  @override
  void paint(Canvas canvas, Size size) {
    final o = frame.center(size);
    final r = frame.radius(size);
    if (r <= 0.5) return;

    // The solid little star, fading away as the page shows through it.
    final solid = frame.grow <= 0 ? 1.0 : (1 - frame.grow / 0.22).clamp(0.0, 1.0);
    if (solid > 0) {
      final star = frame.path(size);
      canvas.drawPath(star, Paint()..color = ink.fill.withValues(alpha: solid));
      canvas.drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..color = ink.rim.withValues(alpha: solid),
      );
      _paintFace(canvas, o, r, solid);
    }

    // A golden rim that rides the growing edge, then fades.
    if (frame.grow > 0) {
      final fade = math.pow(1 - frame.grow, 1.4).toDouble();
      canvas.drawPath(
        frame.path(size),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * fade + 1
          ..strokeJoin = StrokeJoin.round
          ..color = ink.rim.withValues(alpha: 0.9 * fade),
      );
    }

    _paintSparkles(canvas, o, r);
  }

  void _paintFace(Canvas canvas, Offset o, double r, double alpha) {
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(frame.rotation);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.07
      ..color = ink.face.withValues(alpha: alpha);
    // Happy closed eyes ^ ^ and a tiny smile.
    for (final side in [-1.0, 1.0]) {
      final e = Offset(side * r * 0.2, r * 0.02);
      canvas.drawPath(
        Path()
          ..moveTo(e.dx - r * 0.08, e.dy + r * 0.03)
          ..quadraticBezierTo(e.dx, e.dy - r * 0.08, e.dx + r * 0.08, e.dy + r * 0.03),
        line,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(side * r * 0.3, r * 0.16), width: r * 0.16, height: r * 0.08),
        Paint()..color = ink.blush.withValues(alpha: 0.8 * alpha),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(-r * 0.06, r * 0.13)
        ..quadraticBezierTo(0, r * 0.21, r * 0.06, r * 0.13),
      line,
    );
    canvas.restore();
  }

  /// Small sparkles that burst out from the star tips while it grows.
  void _paintSparkles(Canvas canvas, Offset o, double r) {
    final p = ((frame.t - 0.08) / 0.62).clamp(0.0, 1.0);
    if (p <= 0 || p >= 1) return;
    final travel = Curves.easeOutCubic.transform(p);
    final alpha = p < 0.2 ? p / 0.2 : 1 - (p - 0.2) / 0.8;
    for (var i = 0; i < 10; i++) {
      final tip = i.isEven;
      final a = frame.rotation - math.pi / 2 + i * math.pi / 5;
      final base = tip ? math.min(r, 90.0) : math.min(r * 0.5, 45.0);
      final d = base + 10 + (tip ? 70 : 40) * travel;
      final c = o + Offset.fromDirection(a, d);
      final size = (tip ? 8.0 : 5.0) * (1 - 0.6 * p) + 1;
      canvas.drawPath(
        sparklePath(c, size),
        Paint()..color = ink.sparkles[i % ink.sparkles.length].withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.frame.t != frame.t || old.ink != ink;
}
