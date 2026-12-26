import 'dart:math' as math;

import 'dart:ui' show PointMode, lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../motion/motion_scope.dart';
import 'sparkle.dart';

enum UniTone { lavender, peach, mint, sky, lemon }

enum UniMood { happy, wink, sleepy }

@immutable
class UniPalette {
  const UniPalette(this.oceanLight, this.ocean, this.oceanDeep, this.land);

  final Color oceanLight;
  final Color ocean;
  final Color oceanDeep;
  final Color land;

  static const outline = Color(0xFF4A3A78);
  static const eye = Color(0xFF34275F);
  static const blush = Color(0xFFFF9EC4);
  static const ice = Color(0xFFFAF8FF);
  static const stars = [Color(0xFFFFCF4D), Color(0xFFFF9EC4), Color(0xFFB9A2FF)];

  static UniPalette of(UniTone tone) => switch (tone) {
        UniTone.lavender =>
          const UniPalette(Color(0xFFF1EBFF), Color(0xFFCDBBFF), Color(0xFF9F86F5), Color(0xFFB9EDD3)),
        UniTone.peach =>
          const UniPalette(Color(0xFFFFF0F4), Color(0xFFFFC4D6), Color(0xFFF594B4), Color(0xFFFFF1B8)),
        UniTone.mint =>
          const UniPalette(Color(0xFFEFFFF7), Color(0xFFB2E8D1), Color(0xFF6FCDA8), Color(0xFFFFF1B8)),
        UniTone.sky =>
          const UniPalette(Color(0xFFF0F7FF), Color(0xFFB6D7FF), Color(0xFF7FB2F0), Color(0xFFC6F0D3)),
        UniTone.lemon =>
          const UniPalette(Color(0xFFFFFCEB), Color(0xFFFFE9A6), Color(0xFFF5C95E), Color(0xFFBFEAD0)),
      };

  static UniTone toneFromId(String? id) =>
      UniTone.values.firstWhere((t) => t.name == id, orElse: () => UniTone.lavender);
}

/// The color of every Uni below that isn't given its own: the one chosen in the profile.
class UniScope extends InheritedWidget {
  const UniScope({super.key, required this.tone, required super.child});

  final UniTone tone;

  static UniTone of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UniScope>()?.tone ?? UniTone.lavender;

  @override
  bool updateShouldNotify(UniScope old) => old.tone != tone;
}

/// Uni's expression as blend weights (each 0..1), so Uni can ease from one
/// feeling to another. The zero face is Uni's usual happy look.
@immutable
class UniFace {
  const UniFace({
    this.joy = 0,
    this.sorrow = 0,
    this.tear = 0,
    this.pout = 0,
    this.shutLeft = 0,
    this.shutRight = 0,
  });

  static const neutral = UniFace();

  /// Thrilled: wide sparkly eyes, an open grin, rosy cheeks.
  final double joy;

  /// Sad: worried brows, eyes cast down, a frown.
  final double sorrow;

  /// A teardrop sliding down from the left eye.
  final double tear;

  /// Sulking: knitted brows, puffed red cheeks, a wobbly mouth, a cross mark.
  final double pout;

  /// Eyes squeezed shut as > <, one weight per eye.
  final double shutLeft;
  final double shutRight;

  static UniFace lerp(UniFace a, UniFace b, double t) => UniFace(
        joy: lerpDouble(a.joy, b.joy, t)!,
        sorrow: lerpDouble(a.sorrow, b.sorrow, t)!,
        tear: lerpDouble(a.tear, b.tear, t)!,
        pout: lerpDouble(a.pout, b.pout, t)!,
        shutLeft: lerpDouble(a.shutLeft, b.shutLeft, t)!,
        shutRight: lerpDouble(a.shutRight, b.shutRight, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is UniFace &&
      other.joy == joy &&
      other.sorrow == sorrow &&
      other.tear == tear &&
      other.pout == pout &&
      other.shutLeft == shutLeft &&
      other.shutRight == shutRight;

  @override
  int get hashCode => Object.hash(joy, sorrow, tear, pout, shutLeft, shutRight);
}

/// Uni, the app mascot: a little globe that spins, blinks and has stars circling it.
class Uni extends StatefulWidget {
  const Uni({
    super.key,
    this.size = 120,
    this.tone,
    this.mood = UniMood.happy,
    this.orbit = true,
    this.wink = 0,
    this.face = UniFace.neutral,
    this.semanticLabel,
  });

  final double size;

  /// The learner's own color when null, see [UniScope].
  final UniTone? tone;
  final UniMood mood;
  final bool orbit;

  /// 0..1: how far Uni's right eye is closed in a wink, for animating one.
  /// [UniMood.wink] is the same as a full wink.
  final double wink;

  /// Expression blend on top of [mood]; see [UniFace].
  final UniFace face;
  final String? semanticLabel;

  /// One frame of a smiling Uni turned by [angle], face and all. (The usual Uni keeps facing you while the land moves.)
  static void paintTurned(Canvas canvas, Size size, UniPalette palette, double angle) {
    final c = size.center(Offset.zero);
    final r = size.width * 0.46;
    _UniPainter.paintGlobe(canvas, c, r, palette, angle);
    final facing = math.cos(angle);
    if (facing <= 0) return;
    canvas
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)))
      ..translate(c.dx + 0.92 * r * math.sin(angle), 0)
      ..scale(facing, 1)
      ..translate(-c.dx, 0);
    _UniPainter(
      palette: palette,
      mood: UniMood.happy,
      spin: angle,
      orbit: null,
      openness: 1,
      face: const UniFace(joy: 1),
    )._paintFace(canvas, c, r);
    canvas.restore();
  }

  @override
  State<Uni> createState() => _UniState();
}

class _UniState extends State<Uni> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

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

  static double _openness(double v) {
    final f = (v * 3) % 1;
    const start = 0.94;
    if (f < start) return 1;
    return 1 - math.sin((f - start) / (1 - start) * math.pi);
  }

  @override
  Widget build(BuildContext context) {
    final palette = UniPalette.of(widget.tone ?? UniScope.of(context));
    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _clock,
          builder: (context, _) {
            final v = _clock.value;
            return CustomPaint(
              size: Size.square(widget.size),
              painter: _UniPainter(
                palette: palette,
                mood: widget.mood,
                spin: v * 2 * math.pi,
                orbit: widget.orbit ? v * 2 * math.pi * 2 : null,
                openness: _openness(v),
                wink: widget.mood == UniMood.wink ? 1 : widget.wink.clamp(0.0, 1.0),
                face: widget.face,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Cell {
  const _Cell(this.lat, this.lon, this.icy);

  final double lat;
  final double lon;
  final bool icy;
}

class _UniPainter extends CustomPainter {
  _UniPainter({
    required this.palette,
    required this.mood,
    required this.spin,
    required this.orbit,
    required this.openness,
    this.wink = 0,
    this.face = UniFace.neutral,
  });

  final UniPalette palette;
  final UniMood mood;
  final double spin;
  final double? orbit;
  final double openness;
  final double wink;
  final UniFace face;

  // 10° equirectangular land mask, rows from 85°N to 85°S, columns from 175°W to 175°E.
  static const _map = [
    '...........####.....................',
    '......#####.####...#...#..####......',
    '#########.##.##.#.##################',
    '..#..####.##.....###############.##.',
    '.....#######.....################...',
    '.....######......###############....',
    '......###.......##############......',
    '........##......#######..#.##.#.....',
    '..........###....######.....###.....',
    '..........#####....###......#####...',
    '..........#####....####.......###...',
    '...........###.....####......#####..',
    '...........##......##........####..#',
    '..........##....................#.#.',
    '...........#........................',
    '...........##.....#################.',
    '.############..###################..',
    '####################################',
  ];

  static final List<_Cell> _cells = [
    for (var row = 0; row < _map.length; row++)
      for (var col = 0; col < _map[row].length; col++)
        if (_map[row][col] == '#')
          _Cell(
            (85 - row * 10) * math.pi / 180,
            (-175 + col * 10) * math.pi / 180,
            (85 - row * 10) >= 70 || (85 - row * 10) <= -60,
          ),
  ];

  static const _viewLat = 18 * math.pi / 180;
  static const _homeLon = 105 * math.pi / 180;
  static const _axisRoll = -0.22;
  static const _orbitTilt = -0.32;
  static const _starPhases = [0.0, 2.2, 4.3];
  static const _starSizes = [0.075, 0.056, 0.046];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = size.center(Offset.zero);
    final r = s * (orbit == null ? 0.46 : 0.355);
    if (orbit != null) _paintOrbit(canvas, c, s, front: false);
    paintGlobe(canvas, c, r, palette, spin);
    _paintFace(canvas, c, r);
    if (orbit != null) _paintOrbit(canvas, c, s, front: true);
  }

  static void paintGlobe(Canvas canvas, Offset c, double r, UniPalette palette, double spin) {
    final rect = Rect.fromCircle(center: c, radius: r);
    final globe = Path()..addOval(rect);
    canvas.drawPath(
      globe,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.0,
          colors: [palette.oceanLight, palette.ocean, palette.oceanDeep],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipPath(globe);
    // Dots grouped by size (they shrink towards the rim), so each group is a
    // single round-point draw: far cheaper per frame than a path of hundreds
    // of ovals, and the same picture since the colors are opaque.
    const sizes = 8;
    final land = [for (var i = 0; i < sizes; i++) <Offset>[]];
    final ice = [for (var i = 0; i < sizes; i++) <Offset>[]];
    final cosV = math.cos(_viewLat), sinV = math.sin(_viewLat);
    final cosR = math.cos(_axisRoll), sinR = math.sin(_axisRoll);
    for (final cell in _cells) {
      final lon = cell.lon - _homeLon + spin;
      final cosLat = math.cos(cell.lat);
      final x = cosLat * math.sin(lon);
      final y = math.sin(cell.lat);
      final z = cosLat * math.cos(lon);
      final y2 = y * cosV - z * sinV;
      final z2 = y * sinV + z * cosV;
      if (z2 <= 0.02) continue;
      final sx = x * cosR - y2 * sinR;
      final sy = x * sinR + y2 * cosR;
      (cell.icy ? ice : land)[(z2 * (sizes - 1)).round()].add(c + Offset(sx * r, -sy * r));
    }
    for (final (dots, color) in [(land, palette.land), (ice, UniPalette.ice)]) {
      for (final (i, points) in dots.indexed) {
        if (points.isEmpty) continue;
        final radius = r * 0.106 * (0.62 + 0.38 * i / (sizes - 1));
        canvas.drawPoints(
          PointMode.points,
          points,
          Paint()
            ..color = color
            ..strokeWidth = 2 * radius
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 1.1,
          colors: [
            palette.oceanDeep.withValues(alpha: 0),
            palette.oceanDeep.withValues(alpha: 0),
            palette.oceanDeep.withValues(alpha: 0.42),
          ],
          stops: const [0, 0.6, 1],
        ).createShader(rect),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c + Offset(-r * 0.4, -r * 0.55), width: r * 0.46, height: r * 0.2),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.6),
    );
    canvas.restore();

    canvas.drawPath(
      globe,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.055
        ..color = UniPalette.outline,
    );
  }

  void _paintFace(Canvas canvas, Offset c, double r) {
    final f = face;
    // Cheeks puff up and redden when sulking, glow a little when thrilled.
    final blush = Paint()
      ..color = Color.lerp(UniPalette.blush.withValues(alpha: 0.78), _angryBlush, f.pout * 0.7)!;
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(side * r * (0.56 + 0.03 * f.pout), r * 0.27),
          width: r * 0.3 * (1 + 0.3 * f.pout + 0.12 * f.joy),
          height: r * 0.14 * (1 + 0.7 * f.pout + 0.2 * f.joy),
        ),
        blush,
      );
    }

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = UniPalette.eye;
    final sleepy = mood == UniMood.sleepy;
    // Sad eyes look down at the floor.
    final down = Offset(0, r * 0.05 * f.sorrow);
    final left = c + Offset(-r * 0.32, r * 0.02) + down;
    final right = c + Offset(r * 0.32, r * 0.02) + down;
    _eye(canvas, left, r, line, side: -1, closed: sleepy, shut: f.shutLeft);
    _eye(canvas, right, r, line, side: 1, closed: sleepy, wink: wink, shut: f.shutRight);
    _brows(canvas, left, right, r);
    if (f.tear > 0.01) _tear(canvas, left, r);
    _mouth(canvas, c, r, line..strokeWidth = r * 0.042);
    if (f.pout > 0.01) _crossMark(canvas, c + Offset(r * 0.6, -r * 0.62), r * 0.17 * f.pout);
  }

  static const _angryBlush = Color(0xFFFF5F8F);
  static const _tearBlue = Color(0xFF8FD3FF);

  void _eye(
    Canvas canvas,
    Offset e,
    double r,
    Paint line, {
    required double side,
    bool closed = false,
    double wink = 0,
    double shut = 0,
  }) {
    if (shut < 1) _openEye(canvas, e, r, line, closed: closed, wink: wink, alpha: 1 - shut);
    if (shut > 0) {
      // Squeezed shut as > <, both pointing at the nose.
      final w = r * 0.1, h = r * 0.085;
      canvas.drawPath(
        Path()
          ..moveTo(e.dx + side * w, e.dy - h)
          ..lineTo(e.dx - side * w, e.dy)
          ..lineTo(e.dx + side * w, e.dy + h),
        Paint.from(line)..color = UniPalette.eye.withValues(alpha: shut),
      );
    }
  }

  void _openEye(Canvas canvas, Offset e, double r, Paint line, {bool closed = false, double wink = 0, double alpha = 1}) {
    final f = face;
    final w = r * 0.19;
    final ink = Paint.from(line)..color = UniPalette.eye.withValues(alpha: alpha);
    // A winking eye squeezes shut, then shows as a happy ^.
    final openness = math.min(this.openness, 1 - wink);
    if (wink > 0 && openness < 0.15) {
      canvas.drawPath(
        Path()
          ..moveTo(e.dx - w * 0.6, e.dy + r * 0.03)
          ..quadraticBezierTo(e.dx, e.dy - r * 0.12, e.dx + w * 0.6, e.dy + r * 0.03),
        ink,
      );
      return;
    }
    if (closed || openness < 0.15) {
      canvas.drawPath(
        Path()
          ..moveTo(e.dx - w * 0.6, e.dy)
          ..quadraticBezierTo(e.dx, e.dy + r * 0.1, e.dx + w * 0.6, e.dy),
        ink,
      );
      return;
    }
    // Thrilled eyes open wide; sad and sulky ones narrow.
    final squint = math.max(f.sorrow * 0.22, f.pout * 0.36);
    final h = r * 0.25 * openness * (1 + 0.16 * f.joy) * (1 - squint);
    canvas.drawOval(
      Rect.fromCenter(center: e, width: w * (1 + 0.08 * f.joy), height: h),
      Paint()..color = UniPalette.eye.withValues(alpha: alpha),
    );
    if (openness > 0.6) {
      final white = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: alpha);
      canvas.drawCircle(e + Offset(-w * 0.18, -h * 0.22), r * 0.048 * (1 + 0.35 * f.joy), white);
      canvas.drawCircle(e + Offset(w * 0.2, h * 0.2), r * 0.02, white);
      if (f.joy > 0.01) {
        // A star twinkling in each eye.
        canvas.drawPath(
          sparklePath(e + Offset(w * 0.16, -h * 0.08), r * 0.07 * f.joy),
          Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: alpha * f.joy),
        );
      }
    }
  }

  /// Worried brows (inner ends up) when sad, knitted brows when sulking.
  void _brows(Canvas canvas, Offset left, Offset right, double r) {
    final f = face;
    for (final (weight, innerUp) in [(f.sorrow, true), (f.pout, false)]) {
      if (weight <= 0.01) continue;
      final brow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.045
        ..strokeCap = StrokeCap.round
        ..color = UniPalette.eye.withValues(alpha: weight);
      for (final (side, e) in [(-1.0, left), (1.0, right)]) {
        final outer = e + Offset(side * r * 0.13, -r * (innerUp ? 0.2 : 0.29));
        final inner = e + Offset(-side * r * 0.1, -r * (innerUp ? 0.3 : 0.19));
        canvas.drawLine(outer, inner, brow);
      }
    }
  }

  /// A teardrop that slides down from the left eye, over and over.
  void _tear(Canvas canvas, Offset eye, double r) {
    final fall = (spin / (2 * math.pi) * 7) % 1;
    final fade = fall < 0.75 ? 1.0 : (1 - fall) / 0.25;
    final alpha = face.tear * fade;
    final top = eye + Offset(-r * 0.06, r * 0.12 + r * 0.22 * Curves.easeIn.transform(fall));
    final d = r * 0.1;
    final drop = Path()
      ..moveTo(top.dx, top.dy)
      ..quadraticBezierTo(top.dx + d, top.dy + d * 1.2, top.dx, top.dy + d * 1.7)
      ..quadraticBezierTo(top.dx - d, top.dy + d * 1.2, top.dx, top.dy)
      ..close();
    canvas.drawPath(drop, Paint()..color = _tearBlue.withValues(alpha: alpha));
    canvas.drawCircle(top + Offset(-d * 0.2, d * 1.15), d * 0.2, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: alpha));
  }

  /// The usual "w" mouth blended with an open grin, a frown and a pout.
  void _mouth(Canvas canvas, Offset c, double r, Paint line) {
    final f = face;
    final y = c.dy + r * 0.22;
    Paint ink(double a) => Paint.from(line)..color = UniPalette.eye.withValues(alpha: a.clamp(0.0, 1.0));

    // The usual mouth gives way quickly so two mouths never show at once.
    final calm = (1.0 - 1.6 * math.max(f.joy, math.max(f.sorrow, f.pout))).clamp(0.0, 1.0);
    if (calm > 0.01) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - r * 0.12, y)
          ..quadraticBezierTo(c.dx - r * 0.06, y + r * 0.1, c.dx, y)
          ..quadraticBezierTo(c.dx + r * 0.06, y + r * 0.1, c.dx + r * 0.12, y),
        ink(calm),
      );
    }
    if (f.joy > 0.01) {
      final s = 0.7 + 0.3 * f.joy;
      final grin = Path()
        ..moveTo(c.dx - r * 0.17 * s, y - r * 0.03)
        ..quadraticBezierTo(c.dx, y + r * 0.36 * s, c.dx + r * 0.17 * s, y - r * 0.03)
        ..close();
      canvas.drawPath(grin, Paint()..color = UniPalette.eye.withValues(alpha: f.joy));
      canvas.save();
      canvas.clipPath(grin);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(c.dx, y + r * 0.13 * s), width: r * 0.18 * s, height: r * 0.11 * s),
        Paint()..color = UniPalette.blush.withValues(alpha: f.joy),
      );
      canvas.restore();
    }
    if (f.sorrow > 0.01) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - r * 0.1, y + r * 0.09)
          ..quadraticBezierTo(c.dx, y - r * 0.03, c.dx + r * 0.1, y + r * 0.09),
        ink(f.sorrow),
      );
    }
    if (f.pout > 0.01) {
      // A small, wobbly, sulky mouth.
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - r * 0.08, y + r * 0.07)
          ..cubicTo(c.dx - r * 0.03, y - r * 0.02, c.dx + r * 0.03, y + r * 0.13, c.dx + r * 0.08, y + r * 0.04),
        ink(f.pout),
      );
    }
  }

  /// The comic "cross" anger mark that pops up beside Uni's head.
  void _crossMark(Canvas canvas, Offset m, double s) {
    if (s <= 0.5) return;
    final mark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.28
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFF4F79);
    for (final (dx, dy) in [(1.0, 1.0), (1.0, -1.0), (-1.0, 1.0), (-1.0, -1.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(m.dx + dx * s * 0.2, m.dy + dy * s * 0.95)
          ..quadraticBezierTo(m.dx + dx * s * 0.25, m.dy + dy * s * 0.25, m.dx + dx * s * 0.95, m.dy + dy * s * 0.2),
        mark,
      );
    }
  }

  void _paintOrbit(Canvas canvas, Offset c, double s, {required bool front}) {
    final rx = s * 0.47, ry = s * 0.15;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(_orbitTilt);
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
      front ? 0 : math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.009
        ..strokeCap = StrokeCap.round
        ..color = UniPalette.stars.last.withValues(alpha: front ? 0.55 : 0.3),
    );
    for (var i = 0; i < _starPhases.length; i++) {
      final a = orbit! + _starPhases[i];
      final depth = math.sin(a);
      if ((depth >= 0) != front) continue;
      final p = Offset(math.cos(a) * rx, depth * ry);
      final scale = 0.78 + 0.28 * depth;
      final star = sparklePath(Offset.zero, s * _starSizes[i] * scale);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a * 0.5 - _orbitTilt);
      canvas.drawPath(
        star,
        Paint()..color = UniPalette.stars[i].withValues(alpha: 0.7 + 0.3 * (depth + 1) / 2),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_UniPainter old) =>
      old.spin != spin ||
      old.orbit != orbit ||
      old.openness != openness ||
      old.wink != wink ||
      old.face != face ||
      old.mood != mood ||
      old.palette != palette;
}
