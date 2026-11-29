import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'motion_scope.dart';
import 'pointer_tracker.dart';

class DropletPage<T> extends CustomTransitionPage<T> {
  DropletPage({required LocalKey key, required super.child, super.name})
      : super(
          key: key,
          transitionDuration: Motion.droplet,
          reverseTransitionDuration: Motion.dropletReverse,
          transitionsBuilder: (context, animation, secondaryAnimation, child) => DropletTransition(
            originKey: key,
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            child: child,
          ),
        );
}

class DropletTransition extends StatefulWidget {
  const DropletTransition({
    super.key,
    required this.originKey,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final LocalKey originKey;
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  State<DropletTransition> createState() => _DropletTransitionState();
}

class _DropletTransitionState extends State<DropletTransition> {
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
    final ink = context.colors.primary;
    return AnimatedBuilder(
      animation: widget.animation,
      child: widget.child,
      builder: (context, child) {
        final t = widget.animation.value;
        final settled = t >= 1;
        final drop = _Droplet(t: t, origin: _origin);
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(clipper: settled ? null : _DropletClipper(drop), child: child),
            IgnorePointer(
              child: CustomPaint(painter: settled ? null : _SplashPainter(drop, ink)),
            ),
          ],
        );
      },
    );
  }
}

class _Droplet {
  _Droplet({required this.t, required this.origin})
      : fall = (t / _fallEnd).clamp(0.0, 1.0),
        spread = ((t - _fallEnd) / (1 - _fallEnd)).clamp(0.0, 1.0);

  static const _fallEnd = 0.2;
  static const dropRadius = 11.0;
  static const _samples = 120;

  final double t;
  final Offset? origin;
  final double fall;
  final double spread;

  Offset center(Size size) => origin ?? Offset(size.width / 2, size.height * 0.46);

  double maxRadius(Size size) {
    final o = center(size);
    final dx = math.max(o.dx, size.width - o.dx);
    final dy = math.max(o.dy, size.height - o.dy);
    return math.sqrt(dx * dx + dy * dy) * 1.12 + 24;
  }

  double radius(Size size) {
    final eased = Curves.easeInOutCubic.transform(spread);
    return lerpDouble(dropRadius, maxRadius(size), eased)!;
  }

  Path blob(Size size, {double grow = 0}) {
    final o = center(size);
    final r = radius(size) + grow;
    final wobble = 0.085 * math.pow(1 - spread, 1.6);
    final path = Path();
    for (var i = 0; i <= _samples; i++) {
      final a = 2 * math.pi * i / _samples;
      final k = 1 +
          wobble * (0.6 * math.sin(6 * a + 10 * spread) + 0.4 * math.sin(3 * a - 7 * spread));
      final p = o + Offset(math.cos(a), math.sin(a)) * (r * k);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }
}

class _DropletClipper extends CustomClipper<Path> {
  _DropletClipper(this.drop);

  final _Droplet drop;

  @override
  Path getClip(Size size) => drop.spread <= 0 ? Path() : drop.blob(size);

  @override
  bool shouldReclip(_DropletClipper old) => old.drop.t != drop.t;
}

class _SplashPainter extends CustomPainter {
  _SplashPainter(this.drop, this.ink);

  final _Droplet drop;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final o = drop.center(size);
    if (drop.spread <= 0) {
      _paintFallingDrop(canvas, o);
      return;
    }
    final s = drop.spread;

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = ink.withValues(alpha: 0.55 * (1 - s));
    canvas.drawPath(drop.blob(size), edge);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * (1 - s) + 0.5
      ..color = ink.withValues(alpha: 0.32 * (1 - s));
    canvas.drawPath(drop.blob(size, grow: 14 + 48 * s), ring);

    if (s < 0.5) {
      final p = s / 0.5;
      final travel = Curves.easeOutCubic.transform(p);
      final dot = Paint()..color = ink.withValues(alpha: 1 - p);
      final base = drop.radius(size);
      for (var i = 0; i < 7; i++) {
        final a = -math.pi / 2 + (i - 3) * 0.62;
        final d = base + 8 + 64 * travel;
        final lift = -28 * math.sin(p * math.pi);
        final c = o + Offset(math.cos(a) * d, math.sin(a) * d + lift);
        canvas.drawCircle(c, 4.5 * (1 - p) + 1, dot);
      }
    }
  }

  void _paintFallingDrop(Canvas canvas, Offset o) {
    final f = drop.fall;
    if (f <= 0) return;
    final y = o.dy - 150 * (1 - f * f);
    final r = _Droplet.dropRadius;
    final stretch = 1 + 0.6 * f;
    final tip = Offset(o.dx, y - r * 2.1 * stretch);
    final body = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(o.dx + r * 0.35, y - r * 1.2 * stretch, o.dx + r, y - r * 0.55, o.dx + r, y)
      ..arcToPoint(Offset(o.dx - r, y), radius: Radius.circular(r))
      ..cubicTo(o.dx - r, y - r * 0.55, o.dx - r * 0.35, y - r * 1.2 * stretch, tip.dx, tip.dy)
      ..close();

    canvas.drawOval(
      Rect.fromCenter(center: o + const Offset(0, 4), width: 30 * f, height: 9 * f),
      Paint()..color = ink.withValues(alpha: 0.18 * f),
    );
    canvas.drawPath(body, Paint()..color = ink.withValues(alpha: 0.4 + 0.6 * f));
    canvas.drawCircle(
      Offset(o.dx - r * 0.35, y - r * 0.2),
      r * 0.28,
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(_SplashPainter old) => old.drop.t != drop.t || old.ink != ink;
}
