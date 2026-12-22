// A picture drawn with stars: each star is one word of a topic, and it lights up once the learner has saved that word.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../motion/motion_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'sparkle.dart';
import 'uni.dart';

/// Points on a 24×16 grid and the lines between them.
class StarShape {
  const StarShape(this.points, this.links);

  /// Two base-36 digits per point, x then y; `/` lifts the pen, a closing `*` joins the stroke to its start.
  factory StarShape.parse(String code) {
    final points = <Offset>[];
    final links = <(int, int)>[];
    double digit(String d) => int.parse(d, radix: 36).toDouble();
    for (final stroke in code.split('/')) {
      final first = points.length;
      for (final p in stroke.replaceAll('*', '').split(' ')) {
        if (points.length > first) links.add((points.length - 1, points.length));
        points.add(Offset(digit(p[0]), digit(p[1])));
      }
      if (stroke.endsWith('*')) links.add((points.length - 1, first));
    }
    return StarShape(points, links);
  }

  final List<Offset> points;
  final List<(int, int)> links;
}

class Constellation extends StatelessWidget {
  const Constellation(this.shape, {super.key, required this.width, this.lit = const {}, this.here, this.uniSize});

  final StarShape shape;
  final double width;
  final Set<int> lit;

  /// The star of the word on screen: ringed, and it pops when it lights up.
  final int? here;

  /// Shows Uni next to the first star that is still dim.
  final double? uniSize;

  bool get _big => width > 200;
  double get _pad => _big ? 14 : 9;
  double get _unit => (width - 2 * _pad) / 23;

  Offset _at(int i) => Offset(_pad, _pad) + shape.points[i] * _unit;

  @override
  Widget build(BuildContext context) {
    final size = Size(width, 15 * _unit + 2 * _pad);
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: lit.contains(here) ? 1 : 0),
            duration: MotionScope.of(context) ? Motion.medium : Duration.zero,
            curve: Curves.easeOutCubic,
            builder: (context, pop, _) => CustomPaint(
              size: size,
              painter: _ConstellationPainter(this, context.colors, Theme.of(context).brightness, pop),
            ),
          ),
          if (uniSize case final uni?) _uniAt(uni, size),
        ],
      ),
    );
  }

  Widget _uniAt(double uni, Size size) {
    final last = shape.points.length - 1;
    var next = 0;
    while (next < last && lit.contains(next)) {
      next++;
    }
    // Outside the picture, so no lit star is hidden.
    final away = shape.points[next] - const Offset(11.5, 7.5);
    final spot = _at(next) + away / math.max(away.distance, 1) * (uni * 0.55) - Offset(uni / 2, uni / 2);
    return Positioned(
      left: spot.dx.clamp(-8, size.width - uni + 8),
      top: spot.dy.clamp(-8, size.height - uni + 8),
      child: Uni(
        size: uni,
        orbit: false,
        face: UniFace(joy: lit.length > last ? 1 : 0),
      ),
    );
  }
}

class _ConstellationPainter extends CustomPainter {
  _ConstellationPainter(this.sky, this.colors, this.brightness, this.pop);

  final Constellation sky;
  final AppColors colors;
  final Brightness brightness;

  /// 0..1: how far the star at [Constellation.here] has lit up.
  final double pop;

  double _glow(int i) => i == sky.here ? pop : (sky.lit.contains(i) ? 1 : 0);

  @override
  void paint(Canvas canvas, Size size) {
    final big = sky._big;
    final (dimLine, litLine) = _lines(colors, brightness);
    for (final (a, b) in sky.shape.links) {
      canvas.drawLine(
        sky._at(a),
        sky._at(b),
        Paint()
          ..strokeWidth = big ? 1.75 : 1.25
          ..color = Color.lerp(dimLine, litLine, math.min(_glow(a), _glow(b)))!,
      );
    }
    for (var i = 0; i < sky.shape.points.length; i++) {
      final at = sky._at(i);
      if (i == sky.here) {
        final ring = Paint()..color = colors.background;
        canvas.drawCircle(at, 12.5, ring);
        ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = colors.primary;
        canvas.drawCircle(at, 12.5, ring);
        canvas.drawPath(
          moeStarPath(at, 8),
          ring
            ..strokeWidth = 1.5
            ..color = colors.textPrimary,
        );
        if (pop > 0) _litStar(canvas, at, 8.5 * (0.6 + 0.4 * pop), colors, brightness);
      } else if (sky.lit.contains(i)) {
        _litStar(canvas, at, big ? 10.5 : 6.5, colors, brightness);
      } else {
        canvas.drawCircle(at, big ? 3 : 2, _dim(colors, brightness));
      }
    }
  }

  @override
  bool shouldRepaint(_ConstellationPainter old) => true;
}

/// A round of questions as an arc of stars: gold for right, an empty ring for wrong, a dot for still to come.
class StarArc extends StatelessWidget {
  const StarArc(this.marks, {super.key, this.here});

  final List<bool?> marks;

  /// The question on screen: its star spins in when the answer is right.
  final int? here;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 42,
    width: double.infinity,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: here != null && marks[here!] == true ? 1 : 0),
      duration: MotionScope.of(context) ? Motion.starEarned : Duration.zero,
      builder: (context, earned, _) =>
          CustomPaint(painter: _StarArcPainter(marks, here, earned, context.colors, Theme.of(context).brightness)),
    ),
  );
}

class _StarArcPainter extends CustomPainter {
  _StarArcPainter(this.marks, this.here, this.earned, this.colors, this.brightness);

  final List<bool?> marks;
  final int? here;

  /// 0..1: how far the star at [here] is through its spin.
  final double earned;
  final AppColors colors;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final last = marks.length - 1;
    Offset at(int i) => Offset(10 + i * (size.width - 20) / last, 30 - 18 * math.sin(math.pi * i / last));
    final grown = const Interval(0, 0.3, curve: Curves.easeOut).transform(earned);
    final settled = const Interval(0.6, 1, curve: Curves.easeInOutCubic).transform(earned);
    final (dimLine, litLine) = _lines(colors, brightness);
    for (var i = 0; i < last; i++) {
      final lit = marks[i] == true && marks[i + 1] == true;
      final glow = i == here || i + 1 == here ? settled : 1.0;
      canvas.drawLine(
        at(i),
        at(i + 1),
        Paint()
          ..strokeWidth = 1.5
          ..color = lit ? Color.lerp(dimLine, litLine, glow)! : dimLine,
      );
    }
    for (final (i, mark) in marks.indexed) {
      switch (mark) {
        case true when i == here:
          canvas
            ..save()
            ..translate(at(i).dx, at(i).dy)
            ..rotate(2 * math.pi * Curves.easeInOutCubic.transform(earned));
          _litStar(canvas, Offset.zero, 9 * (2 * grown - settled), colors, brightness);
          canvas.restore();
        case true:
          _litStar(canvas, at(i), 9, colors, brightness);
        case false:
          canvas.drawCircle(at(i), 6, Paint()..color = colors.background);
          canvas.drawCircle(
            at(i),
            6,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = colors.danger,
          );
        case null:
          canvas.drawCircle(at(i), 3, _dim(colors, brightness));
      }
    }
  }

  @override
  bool shouldRepaint(_StarArcPainter old) => true;
}

/// Weeks of learning as rows of stars: a dot for a day off, a small star for a day with learning, a big one once
/// the goal was met. Days in a row are joined, the current streak brighter, and Uni stands on today.
class StarDays extends StatelessWidget {
  const StarDays(this.counts, {super.key, required this.goal, required this.weekday});

  /// Activities per day over whole weeks, today last.
  final List<int> counts;
  final int goal;

  /// Today's, as in [DateTime.weekday].
  final int weekday;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    final names = MaterialLocalizations.of(context).narrowWeekdays;
    final weeks = counts.length ~/ 7;
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  names[(weekday + 1 + i) % 7],
                  textAlign: TextAlign.center,
                  style: i == 6
                      ? style?.copyWith(fontWeight: FontWeight.w700, color: context.colors.textPrimary)
                      : style,
                ),
              ),
          ],
        ),
        SizedBox(
          height: 46.0 * weeks,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _StarDaysPainter(counts, goal, context.colors, Theme.of(context).brightness)),
              Align(
                alignment: Alignment.bottomRight,
                child: FractionallySizedBox(
                  widthFactor: 1 / 7,
                  heightFactor: 1 / weeks,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Uni(size: 40, orbit: false, face: UniFace(joy: math.min(counts.last / goal, 1))),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StarDaysPainter extends CustomPainter {
  _StarDaysPainter(this.counts, this.goal, this.colors, this.brightness);

  final List<int> counts;
  final int goal;
  final AppColors colors;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final today = counts.length - 1;
    final cell = Size(size.width / 7, size.height / (counts.length / 7));
    Offset at(int i) => Offset((i % 7 + 0.5) * cell.width, (i ~/ 7 + 0.5) * cell.height);
    // Nothing yet today does not end the streak.
    var streak = counts[today] > 0 ? today + 1 : today;
    while (streak > 0 && counts[streak - 1] > 0) {
      streak--;
    }
    final (dimLine, litLine) = _lines(colors, brightness);
    for (var i = 0; i < today; i++) {
      if (counts[i] == 0 || counts[i + 1] == 0) continue;
      final (from, to) = (at(i), at(i + 1));
      final line = Paint()
        ..strokeWidth = i >= streak ? 2 : 1.5
        ..color = i >= streak ? litLine : dimLine;
      if (from.dy == to.dy) {
        canvas.drawLine(from, to, line);
      } else {
        // Out at the end of the week and in again at the start of the next.
        canvas.drawLine(from, Offset(size.width, from.dy), line);
        canvas.drawLine(Offset(0, to.dy), to, line);
      }
    }
    for (var i = 0; i < today; i++) {
      counts[i] == 0
          ? canvas.drawCircle(at(i), 2.6, _dim(colors, brightness))
          : _litStar(canvas, at(i), counts[i] >= goal ? 10 : 6, colors, brightness);
    }
  }

  @override
  bool shouldRepaint(_StarDaysPainter old) => true;
}

/// The mark in front of a word: a gold star once saved, a small dot before.
class WordStar extends StatelessWidget {
  const WordStar({super.key, required this.lit, this.size = 16});

  final bool lit;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _WordStarPainter(lit, context.colors, Theme.of(context).brightness),
  );
}

class _WordStarPainter extends CustomPainter {
  _WordStarPainter(this.lit, this.colors, this.brightness);

  final bool lit;
  final AppColors colors;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final at = size.center(Offset.zero);
    lit
        ? _litStar(canvas, at, size.width * 0.54, colors, brightness)
        : canvas.drawCircle(at, size.width * 0.15, _dim(colors, brightness));
  }

  @override
  bool shouldRepaint(_WordStarPainter old) => old.lit != lit || old.brightness != brightness;
}

(Color dim, Color lit) _lines(AppColors c, Brightness b) => (
  c.textMuted.withValues(alpha: 0.42),
  b == Brightness.dark ? c.moon.withValues(alpha: 0.62) : UniPalette.outline.withValues(alpha: 0.7),
);

Paint _dim(AppColors c, Brightness b) =>
    Paint()..color = c.textMuted.withValues(alpha: b == Brightness.dark ? 0.6 : 0.8);

void _litStar(Canvas canvas, Offset at, double r, AppColors c, Brightness b) {
  final star = moeStarPath(at, r);
  canvas.drawPath(star, Paint()..color = c.moon);
  if (b == Brightness.dark) return;
  // Gold alone is too pale on the light page.
  canvas.drawPath(
    star,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = UniPalette.outline,
  );
}
