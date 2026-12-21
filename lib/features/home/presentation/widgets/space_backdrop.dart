import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/widgets/sparkle.dart';

/// Illustration colors for Uni's little universe, tuned per theme: a sunny
/// picture-book sky in light mode, a deep night in dark mode.
@immutable
class SpacePalette {
  const SpacePalette({
    required this.skyTop,
    required this.skyBottom,
    required this.sunrise,
    required this.nebulaA,
    required this.nebulaB,
    required this.planet,
    required this.planetShade,
    required this.ring,
    required this.smallMoon,
    required this.moonFace,
    required this.crater,
    required this.moonRim,
    required this.dust,
    required this.dustMinAlpha,
    required this.sparkles,
    required this.orbitLine,
    required this.stars,
  });

  final Color skyTop;
  final Color skyBottom;

  /// Warm light along the horizon; none at night.
  final Color? sunrise;
  final Color nebulaA;
  final Color nebulaB;
  final Color planet;
  final Color planetShade;
  final Color ring;
  final Color smallMoon;
  final Color moonFace;
  final Color crater;
  final Color moonRim;
  final Color dust;
  final double dustMinAlpha;
  final List<Color> sparkles;
  final Color orbitLine;

  /// Fills of Home's five stars in orbit order, from Uni's tones: deep ones
  /// in light mode, soft ones in dark mode.
  final List<Color> stars;

  static const _day = SpacePalette(
    skyTop: Color(0xFFECE6FF),
    skyBottom: Color(0xFFFAF7FF),
    sunrise: Color(0xFFFFE9DF),
    nebulaA: Color(0xB3FFE3EE),
    nebulaB: Color(0xB3DCEBFF),
    planet: Color(0xFFFFD6E4),
    planetShade: Color(0xFFF5B8CF),
    ring: Color(0xFFF5C95E),
    smallMoon: Color(0xE6FFE08A),
    moonFace: Color(0xFFE6DEFB),
    crater: Color(0xFFDCD1F7),
    moonRim: Color(0xFFD3C5F6),
    dust: Color(0xFFB9A8EC),
    dustMinAlpha: 0.5,
    sparkles: [Color(0xFFCDBBFF), Color(0xFFF5C95E)],
    orbitLine: Color(0xB3CDBBFF),
    stars: [Color(0xFFB9A2FF), Color(0xFF6FCDA8), Color(0xFFF5C95E), Color(0xFF7FB2F0), Color(0xFFF594B4)],
  );

  static const _night = SpacePalette(
    skyTop: Color(0xFF100B20),
    skyBottom: Color(0xFF17122B),
    sunrise: null,
    nebulaA: Color(0xCC2A2050),
    nebulaB: Color(0xCC1C2447),
    planet: Color(0xFF4A3D80),
    planetShade: Color(0xFF3B3068),
    ring: Color(0xBFF2A33A),
    smallMoon: Color(0xD9FFE08A),
    moonFace: Color(0xFF241D45),
    crater: Color(0xFF1E1840),
    moonRim: Color(0xFF3A3163),
    dust: Color(0xFFFFF3C4),
    dustMinAlpha: 0.4,
    sparkles: [Color(0xFFFFF3C4), Color(0xFFB8A4FF)],
    orbitLine: Color(0x38FFF3C4),
    stars: [Color(0xFFCDBBFF), Color(0xFFB2E8D1), Color(0xFFFFE9A6), Color(0xFFB6D7FF), Color(0xFFFFC4D6)],
  );

  static SpacePalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _night : _day;
}

/// The still part of Home's scenery: sky, nebulae, a ringed planet, a small
/// moon, the big moon's edge along the bottom, and star dust. Repaints only
/// when its size or the theme changes.
class SpaceBackdrop extends StatelessWidget {
  const SpaceBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _BackdropPainter(SpacePalette.of(context), MediaQuery.devicePixelRatioOf(context)),
        ),
      ),
    );
  }
}

/// The quarter of the star dust that twinkles, on its own clock.
class SpaceTwinkle extends StatefulWidget {
  const SpaceTwinkle({super.key});

  @override
  State<SpaceTwinkle> createState() => _SpaceTwinkleState();
}

class _SpaceTwinkleState extends State<SpaceTwinkle> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 12));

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

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(size: Size.infinite, painter: _TwinklePainter(SpacePalette.of(context), _clock)),
      ),
    );
  }
}

/// One fleck of star dust. [twinkle] is 0 for still dust, otherwise how many
/// times it twinkles per 12 s loop.
class _Speck {
  const _Speck(this.at, this.r, this.shade, this.twinkle, this.phase);

  final Offset at;
  final double r;

  /// 0..1 within the palette's alpha range.
  final double shade;
  final int twinkle;
  final double phase;

  double alpha(SpacePalette p) => p.dustMinAlpha + (0.9 - p.dustMinAlpha) * shade;
}

/// Above the big moon's edge, which shows this much of the canvas bottom.
const _moonShows = 88.0;

(Size, List<_Speck>, List<(Offset, double)>)? _dustCache;

/// Star dust for a canvas of [size], the same every time: dots (a quarter of
/// them twinkle) and ten four-point sparkles.
(List<_Speck>, List<(Offset, double)>) _dust(Size size) {
  final cached = _dustCache;
  if (cached != null && cached.$1 == size) return (cached.$2, cached.$3);
  final rnd = math.Random(7);
  final h = math.max(0.0, size.height - _moonShows - 12);
  Offset spot() => Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * h);
  final count = (size.width * size.height / 5500).clamp(40, 140).round();
  final specks = [
    for (var i = 0; i < count; i++)
      _Speck(spot(), 1.2 + 0.8 * rnd.nextDouble(), rnd.nextDouble(), i % 4 == 0 ? 2 + (i ~/ 4) % 3 : 0, rnd.nextDouble()),
  ];
  final sparkles = [for (var i = 0; i < 10; i++) (spot(), 3 + 3 * rnd.nextDouble())];
  _dustCache = (size, specks, sparkles);
  return (specks, sparkles);
}

/// The still scene, drawn once into an image for its size, pixel ratio and
/// palette: every frame of Home's motion then costs one image draw instead of
/// the whole scene.
(Size, double, SpacePalette, ui.Image)? _baked;

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.palette, this.pixelRatio);

  final SpacePalette palette;
  final double pixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    var baked = _baked;
    if (baked == null || baked.$1 != size || baked.$2 != pixelRatio || baked.$3 != palette) {
      final recorder = ui.PictureRecorder();
      _paintScene(Canvas(recorder)..scale(pixelRatio), size);
      final picture = recorder.endRecording();
      final image = picture.toImageSync((size.width * pixelRatio).ceil(), (size.height * pixelRatio).ceil());
      picture.dispose();
      baked?.$4.dispose();
      _baked = baked = (size, pixelRatio, palette, image);
    }
    final image = baked.$4;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(0, 0, image.width / pixelRatio, image.height / pixelRatio),
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  void _paintScene(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final m = math.min(w, 600.0);
    final p = palette;
    final full = Offset.zero & size;

    canvas.drawRect(
      full,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.skyTop, p.skyBottom],
        ).createShader(full),
    );
    final sunrise = p.sunrise;
    if (sunrise != null) {
      final band = Rect.fromLTRB(0, h * 0.72, w, h);
      canvas.drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sunrise.withValues(alpha: 0), sunrise.withValues(alpha: 0.8)],
          ).createShader(band),
      );
    }

    _nebula(canvas, Offset(0.80 * w, 0.18 * h), m, p.nebulaA, 1);
    _nebula(canvas, Offset(0.12 * w, 0.58 * h), m, p.nebulaB, -1);

    final (specks, sparkles) = _dust(size);
    for (final s in specks) {
      if (s.twinkle == 0) canvas.drawCircle(s.at, s.r, Paint()..color = p.dust.withValues(alpha: s.alpha(p)));
    }
    for (final (i, (at, r)) in sparkles.indexed) {
      canvas.drawPath(sparklePath(at, r), Paint()..color = p.sparkles[i % p.sparkles.length]);
    }

    _planet(canvas, Offset(0.18 * w, 0.16 * h), 0.045 * m);
    canvas.drawCircle(Offset(0.86 * w, 0.40 * h), 6, Paint()..color = p.smallMoon);
    _paintHorizonMoon(canvas, size, palette);
  }

  /// A flat cloud of overlapping circles, filled once so overlaps stay flat.
  void _nebula(Canvas canvas, Offset c, double m, Color color, double side) {
    const puffs = [(0.0, 0.0, 0.16), (-0.15, 0.05, 0.11), (0.13, 0.04, 0.12), (0.02, -0.1, 0.09), (-0.06, 0.11, 0.08)];
    final cloud = Path();
    for (final (dx, dy, r) in puffs) {
      cloud.addOval(Rect.fromCircle(center: c + Offset(side * dx * m, dy * m), radius: r * m));
    }
    canvas.drawPath(cloud, Paint()..color = color);
  }

  void _planet(Canvas canvas, Offset c, double r) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = palette.ring;
    final ringRect = Rect.fromCenter(center: Offset.zero, width: 4.4 * r, height: 1.2 * r);
    void drawRing(bool front) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.35);
      canvas.drawArc(ringRect, front ? 0 : math.pi, math.pi, false, ring);
      canvas.restore();
    }

    drawRing(false);
    final disc = Rect.fromCircle(center: c, radius: r);
    canvas.drawOval(disc, Paint()..color = palette.planetShade);
    canvas.save();
    canvas.clipPath(Path()..addOval(disc));
    // The lit part, leaving a dark crescent at the bottom right.
    canvas.drawCircle(c - Offset(0.28 * r, 0.28 * r), r, Paint()..color = palette.planet);
    canvas.restore();
    drawRing(true);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.palette != palette || old.pixelRatio != pixelRatio;
}

void _paintHorizonMoon(Canvas canvas, Size size, SpacePalette palette) {
  final w = size.width, h = size.height;
  final big = 1.1 * math.max(w, 600.0);
  final c = Offset(w / 2, h - _moonShows + big);
  final moon = Path()..addOval(Rect.fromCircle(center: c, radius: big));
  canvas.drawPath(moon, Paint()..color = palette.moonFace);

  canvas.save();
  canvas.clipPath(moon);
  double edgeAt(double x) => c.dy - math.sqrt(big * big - (x - c.dx) * (x - c.dx));
  const craters = [(0.2, 18.0, 34.0), (0.45, 36.0, 22.0), (0.7, 24.0, 42.0), (0.88, 46.0, 18.0)];
  for (final (fx, below, width) in craters) {
    final x = fx * w;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, edgeAt(x) + below), width: width, height: width * 0.36),
      Paint()..color = palette.crater,
    );
  }
  canvas.restore();

  canvas.drawPath(
    moon,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = palette.moonRim,
  );
}

/// Only the big moon's edge along the bottom, for pages outside Home.
class HorizonMoon extends StatelessWidget {
  const HorizonMoon({super.key});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _HorizonMoonPainter(SpacePalette.of(context)));
}

class _HorizonMoonPainter extends CustomPainter {
  _HorizonMoonPainter(this.palette);

  final SpacePalette palette;

  @override
  void paint(Canvas canvas, Size size) => _paintHorizonMoon(canvas, size, palette);

  @override
  bool shouldRepaint(_HorizonMoonPainter old) => old.palette != palette;
}

class _TwinklePainter extends CustomPainter {
  _TwinklePainter(this.palette, this.clock) : super(repaint: clock);

  final SpacePalette palette;
  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final v = clock.value;
    final (specks, _) = _dust(size);
    for (final s in specks) {
      if (s.twinkle == 0) continue;
      final wave = 0.55 + 0.45 * math.sin(2 * math.pi * (s.twinkle * v + s.phase));
      canvas.drawCircle(s.at, s.r, Paint()..color = palette.dust.withValues(alpha: s.alpha(palette) * wave));
    }
  }

  @override
  bool shouldRepaint(_TwinklePainter old) => old.palette != palette || old.clock != clock;
}
