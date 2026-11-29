import 'dart:math' as math;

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

/// Uni, the app mascot: a little globe that spins, blinks and has stars circling it.
class Uni extends StatefulWidget {
  const Uni({
    super.key,
    this.size = 120,
    this.tone = UniTone.lavender,
    this.mood = UniMood.happy,
    this.orbit = true,
    this.semanticLabel,
  });

  final double size;
  final UniTone tone;
  final UniMood mood;
  final bool orbit;
  final String? semanticLabel;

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
                palette: UniPalette.of(widget.tone),
                mood: widget.mood,
                spin: v * 2 * math.pi,
                orbit: widget.orbit ? v * 2 * math.pi * 2 : null,
                openness: _openness(v),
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
  });

  final UniPalette palette;
  final UniMood mood;
  final double spin;
  final double? orbit;
  final double openness;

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
    _paintGlobe(canvas, c, r);
    _paintFace(canvas, c, r);
    if (orbit != null) _paintOrbit(canvas, c, s, front: true);
  }

  void _paintGlobe(Canvas canvas, Offset c, double r) {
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
    final land = Path();
    final ice = Path();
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
      final radius = r * 0.106 * (0.62 + 0.38 * z2);
      (cell.icy ? ice : land).addOval(Rect.fromCircle(center: c + Offset(sx * r, -sy * r), radius: radius));
    }
    canvas.drawPath(land, Paint()..color = palette.land);
    canvas.drawPath(ice, Paint()..color = UniPalette.ice);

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
    final blush = Paint()..color = UniPalette.blush.withValues(alpha: 0.78);
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: c + Offset(side * r * 0.56, r * 0.27), width: r * 0.3, height: r * 0.14),
        blush,
      );
    }

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.05
      ..strokeCap = StrokeCap.round
      ..color = UniPalette.eye;
    final sleepy = mood == UniMood.sleepy;
    _eye(canvas, c + Offset(-r * 0.32, r * 0.02), r, line, closed: sleepy);
    _eye(canvas, c + Offset(r * 0.32, r * 0.02), r, line, closed: sleepy, wink: mood == UniMood.wink);

    final y = c.dy + r * 0.22;
    final mouth = Path()
      ..moveTo(c.dx - r * 0.12, y)
      ..quadraticBezierTo(c.dx - r * 0.06, y + r * 0.1, c.dx, y)
      ..quadraticBezierTo(c.dx + r * 0.06, y + r * 0.1, c.dx + r * 0.12, y);
    canvas.drawPath(mouth, line..strokeWidth = r * 0.042);
  }

  void _eye(Canvas canvas, Offset e, double r, Paint line, {bool closed = false, bool wink = false}) {
    final w = r * 0.19;
    if (wink) {
      canvas.drawPath(
        Path()
          ..moveTo(e.dx - w * 0.6, e.dy + r * 0.03)
          ..quadraticBezierTo(e.dx, e.dy - r * 0.12, e.dx + w * 0.6, e.dy + r * 0.03),
        line,
      );
      return;
    }
    if (closed || openness < 0.15) {
      canvas.drawPath(
        Path()
          ..moveTo(e.dx - w * 0.6, e.dy)
          ..quadraticBezierTo(e.dx, e.dy + r * 0.1, e.dx + w * 0.6, e.dy),
        line,
      );
      return;
    }
    final h = r * 0.25 * openness;
    canvas.drawOval(Rect.fromCenter(center: e, width: w, height: h), Paint()..color = UniPalette.eye);
    if (openness > 0.6) {
      final white = Paint()..color = const Color(0xFFFFFFFF);
      canvas.drawCircle(e + Offset(-w * 0.18, -h * 0.22), r * 0.048, white);
      canvas.drawCircle(e + Offset(w * 0.2, h * 0.2), r * 0.02, white);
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
      old.mood != mood ||
      old.palette != palette;
}
