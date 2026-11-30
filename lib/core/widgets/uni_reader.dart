import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../motion/motion_scope.dart';
import 'sparkle.dart';
import 'uni.dart';

/// Uni standing on both feet with glasses on, holding an open book.
///
/// While idle Uni reads, blinks, and every few seconds glances up at the user
/// before going back to the book. When [greeting] is true Uni lowers the book,
/// looks straight at the user and smiles. This pose has no orbit ring.
class UniReader extends StatefulWidget {
  const UniReader({
    super.key,
    this.width = 200,
    this.tone = UniTone.lavender,
    this.greeting = false,
    this.onTap,
    this.semanticLabel,
  });

  /// Width / height of the drawing.
  static const aspectRatio = _ReaderPainter.designWidth / _ReaderPainter.designHeight;

  /// Where Uni's feet touch the ground, as a fraction of the height.
  static const groundAt = _ReaderPainter.groundY / _ReaderPainter.designHeight;

  final double width;
  final UniTone tone;
  final bool greeting;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<UniReader> createState() => _UniReaderState();
}

class _UniReaderState extends State<UniReader> with TickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );
  late final AnimationController _greet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: widget.greeting ? 1 : 0,
  );
  bool _motion = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = MotionScope.of(context);
    if (!_motion) {
      _clock.stop();
      _clock.value = 0;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void didUpdateWidget(UniReader old) {
    super.didUpdateWidget(old);
    if (old.greeting == widget.greeting) return;
    if (!_motion) {
      _greet.value = widget.greeting ? 1 : 0;
    } else if (widget.greeting) {
      _greet.forward();
    } else {
      _greet.reverse();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _greet.dispose();
    super.dispose();
  }

  /// 0 → 1 → 0 bump between [a] and [b] with short eased edges.
  static double _window(double v, double a, double b) {
    if (v < a || v > b) return 0;
    const edge = 0.025;
    final t = math.min((v - a) / edge, (b - v) / edge).clamp(0.0, 1.0);
    return Curves.easeInOut.transform(t);
  }

  static double _blink(double v) {
    var open = 1.0;
    for (final at in const [0.12, 0.55, 0.95]) {
      final d = (v - at).abs();
      if (d < 0.01) open = math.min(open, d / 0.01);
    }
    return open;
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.width / UniReader.aspectRatio;
    return Semantics(
      label: widget.semanticLabel,
      button: widget.onTap != null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_clock, _greet]),
            builder: (context, _) {
              final v = _clock.value;
              final greet = Curves.easeOutBack.transform(_greet.value).clamp(0.0, 1.1);
              return CustomPaint(
                size: Size(widget.width, height),
                painter: _ReaderPainter(
                  palette: UniPalette.of(widget.tone),
                  spin: v * 2 * math.pi,
                  gaze: math.max(_window(v, 0.30, 0.40), _window(v, 0.78, 0.88)),
                  greet: greet,
                  openness: _blink(v),
                  bob: math.sin(v * 2 * math.pi * 5) * 1.2,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReaderPainter extends CustomPainter {
  _ReaderPainter({
    required this.palette,
    required this.spin,
    required this.gaze,
    required this.greet,
    required this.openness,
    required this.bob,
  });

  static const designWidth = 200.0;
  static const designHeight = 252.0;
  static const groundY = 242.0;

  static const _c = Offset(100, 82);
  static const _r = 62.0;
  static const _cream = Color(0xFFFFFBF0);
  static const _cover = Color(0xFFB8406E);
  static const _coverShade = Color(0xFF8E2C54);
  static const _gold = Color(0xFFFFD36B);

  final UniPalette palette;
  final double spin;
  final double gaze;
  final double greet;
  final double openness;
  final double bob;

  Paint _line(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = UniPalette.outline;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / designWidth);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, groundY), width: 112, height: 12),
      Paint()..color = UniPalette.outline.withValues(alpha: 0.14),
    );
    _paintLegs(canvas);

    final lift = math.max(gaze, greet.clamp(0.0, 1.0));
    canvas.save();
    canvas.translate(0, bob);
    // Lean into the book while reading, straighten up to look at the user.
    const pivot = Offset(100, 150);
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(lerpDouble(-0.05, 0.0, lift)!);
    canvas.translate(-pivot.dx, -pivot.dy);
    paintUniGlobe(canvas, _c, _r, palette, spin);
    _paintFace(canvas, lift);
    _paintBookAndArms(canvas);
    canvas.restore();

    if (greet > 0) _paintCheer(canvas);
    canvas.restore();
  }

  void _paintLegs(Canvas canvas) {
    final limb = _line(3.4);
    for (final side in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(100 + side * 14, 138)
          ..quadraticBezierTo(100 + side * 17, 190, 100 + side * 18, groundY - 12),
        limb,
      );
      _shoe(canvas, Offset(100 + side * 20, groundY - 5), side);
    }
  }

  void _shoe(Canvas canvas, Offset at, double side) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(side * 0.12);
    final cuff = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(-side * 2, -7), width: 12, height: 8),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(cuff, Paint()..color = palette.land);
    canvas.drawRRect(cuff, _line(2));
    final shoe = Rect.fromCenter(center: Offset(side * 4, 1), width: 30, height: 13);
    canvas.drawOval(shoe, Paint()..color = _cream);
    canvas.drawOval(shoe, _line(2.2));
    canvas.restore();
  }

  void _paintFace(Canvas canvas, double lift) {
    const c = _c, r = _r;
    final g = greet.clamp(0.0, 1.0);

    final blush = Paint()..color = UniPalette.blush.withValues(alpha: 0.6 + 0.35 * g);
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(side * r * 0.6, r * 0.32),
          width: r * (0.28 + 0.08 * g),
          height: r * 0.14,
        ),
        blush,
      );
    }

    // Eyes: half-lidded and low while reading, round and bright at the user.
    final eyeDx = r * 0.3;
    final eyeDy = r * lerpDouble(0.13, 0.02, lift)!;
    final open = openness * lerpDouble(0.6, 1.0, lift)!;
    for (final side in [-1.0, 1.0]) {
      _eye(canvas, c + Offset(side * eyeDx, eyeDy), open, lift);
    }

    // Round glasses.
    final lensR = r * 0.235;
    final rim = _line(r * 0.045);
    for (final side in [-1.0, 1.0]) {
      final lens = c + Offset(side * eyeDx, r * 0.06);
      canvas.drawCircle(lens, lensR, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.22));
      canvas.drawCircle(lens, lensR, rim);
      canvas.drawArc(
        Rect.fromCircle(center: lens, radius: lensR * 0.72),
        math.pi * 1.1,
        math.pi * 0.32,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.85),
      );
      canvas.drawLine(
        lens + Offset(side * lensR, -r * 0.02),
        c + Offset(side * r * 0.9, -r * 0.06),
        rim,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - eyeDx + lensR, c.dy + r * 0.04)
        ..quadraticBezierTo(c.dx, c.dy - r * 0.05, c.dx + eyeDx - lensR, c.dy + r * 0.04),
      rim,
    );

    _mouth(canvas, c, r, g);
  }

  void _eye(Canvas canvas, Offset e, double open, double lift) {
    const r = _r;
    final w = r * 0.19;
    if (open < 0.2) {
      canvas.drawPath(
        Path()
          ..moveTo(e.dx - w * 0.6, e.dy)
          ..quadraticBezierTo(e.dx, e.dy + r * 0.08, e.dx + w * 0.6, e.dy),
        _line(r * 0.045)..color = UniPalette.eye,
      );
      return;
    }
    final h = r * 0.25 * open;
    canvas.drawOval(Rect.fromCenter(center: e, width: w, height: h), Paint()..color = UniPalette.eye);
    final white = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawCircle(e + Offset(-w * 0.18, -h * 0.22), r * (0.03 + 0.02 * lift), white);
    if (lift > 0.5) canvas.drawCircle(e + Offset(w * 0.2, h * 0.2), r * 0.02, white);
  }

  void _mouth(Canvas canvas, Offset c, double r, double g) {
    final y = c.dy + r * 0.33;
    final ink = _line(r * 0.04)..color = UniPalette.eye;
    if (g < 0.3) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - r * 0.1, y)
          ..quadraticBezierTo(c.dx - r * 0.05, y + r * 0.08, c.dx, y)
          ..quadraticBezierTo(c.dx + r * 0.05, y + r * 0.08, c.dx + r * 0.1, y),
        ink,
      );
      return;
    }
    final t = (g - 0.3) / 0.7;
    final half = r * (0.1 + 0.05 * t);
    final depth = r * (0.08 + 0.14 * t);
    final smile = Path()
      ..moveTo(c.dx - half, y - r * 0.02)
      ..quadraticBezierTo(c.dx, y + depth * 1.6, c.dx + half, y - r * 0.02)
      ..close();
    canvas.drawPath(smile, Paint()..color = UniPalette.eye);
    canvas.save();
    canvas.clipPath(smile);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, y + depth * 0.75), width: half * 1.2, height: depth * 0.7),
      Paint()..color = UniPalette.blush,
    );
    canvas.restore();
  }

  void _paintBookAndArms(Canvas canvas) {
    final g = greet.clamp(0.0, 1.1);
    final book = Offset(100, 136 + 16 * g);
    final tilt = 0.05 * (1 - g.clamp(0.0, 1.0));

    canvas.save();
    canvas.translate(book.dx, book.dy);
    canvas.rotate(tilt);
    for (final side in [-1.0, 1.0]) {
      final pages = Path()
        ..moveTo(side * 44, -20)
        ..lineTo(0, -27)
        ..lineTo(0, -21)
        ..lineTo(side * 46, -15)
        ..close();
      canvas.drawPath(pages, Paint()..color = _cream);
      canvas.drawPath(pages, _line(1.8));
      final cover = Path()
        ..moveTo(side * 46, -16)
        ..lineTo(0, -22)
        ..lineTo(0, 22)
        ..lineTo(side * 46, 16)
        ..close();
      canvas.drawPath(cover, Paint()..color = _cover);
      canvas.drawPath(cover, _line(2.4));
    }
    canvas.drawLine(const Offset(0, -20), const Offset(0, 20), Paint()
      ..color = _coverShade
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round);
    canvas.drawPath(moeStarPath(const Offset(23, 0), 9.5, rotation: 0.1), Paint()..color = _gold);
    canvas.drawLine(const Offset(-38, -11), const Offset(-38, 11), Paint()
      ..color = _gold.withValues(alpha: 0.8)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round);
    canvas.restore();

    // Noodle arms: out from the sides, elbows bent, hands on the book's edges.
    final limb = _line(3.2);
    for (final side in [-1.0, 1.0]) {
      final shoulder = _c + Offset(side * _r * 0.9, _r * 0.42);
      final hand = book + Offset(side * 43, -2);
      canvas.drawPath(
        Path()
          ..moveTo(shoulder.dx, shoulder.dy)
          ..quadraticBezierTo(shoulder.dx + side * 16, hand.dy + 10, hand.dx, hand.dy),
        limb,
      );
      canvas.drawCircle(hand, 6, Paint()..color = palette.oceanLight);
      canvas.drawCircle(hand, 6, _line(2.2));
    }
  }

  void _paintCheer(Canvas canvas) {
    const spots = [(Offset(28, 30), 8.0), (Offset(172, 22), 10.0), (Offset(184, 66), 6.0)];
    final g = greet.clamp(0.0, 1.0);
    for (final (i, (at, size)) in spots.indexed) {
      canvas.drawPath(
        sparklePath(at, size * g),
        Paint()..color = UniPalette.stars[i].withValues(alpha: g),
      );
    }
  }

  @override
  bool shouldRepaint(_ReaderPainter old) =>
      old.spin != spin ||
      old.gaze != gaze ||
      old.greet != greet ||
      old.openness != openness ||
      old.bob != bob ||
      old.palette != palette;
}
