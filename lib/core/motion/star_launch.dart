import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../widgets/cute_icons.dart';
import '../widgets/icon_star.dart';
import '../widgets/sparkle.dart';

/// A star from Home's orbit on its way to open a section.
///
/// Positions are global. Both places that play a launch (the shell body and a
/// page on the root navigator) start at the top-left of the view, so they use
/// them as they are.
@immutable
class StarLaunch {
  const StarLaunch({
    required this.origin,
    required this.radius,
    required this.center,
    required this.bigRadius,
    required this.fill,
    required this.icon,
    required this.tag,
    required this.label,
  });

  /// Where the star was, and how big it looked, when it was tapped.
  final Offset origin;
  final double radius;

  /// Centre of the area above the bottom bar, where the star blooms.
  final Offset center;
  final double bigRadius;
  final Color fill;
  final CuteIconData icon;

  /// Which star this is, so Home can hide it while it is away.
  final String tag;

  /// Read out to screen readers once the section is open.
  final String label;
}

enum StarLaunchPhase { idle, lift, twinkle, bloom }

/// Hands a launch from Home to whatever shows the new section (the tab stack
/// or a page transition), and tells everyone which phase it is in.
class StarLauncher {
  StarLauncher._();

  static final StarLauncher instance = StarLauncher._();

  /// Unlocks by itself if nothing ends the launch.
  static const safety = Duration(milliseconds: 3000);

  final _phase = ValueNotifier(StarLaunchPhase.idle);
  StarLaunch? _launch;
  bool _claimed = false;
  Timer? _safety;

  ValueListenable<StarLaunchPhase> get phase => _phase;

  /// The launch in flight, or null when idle.
  StarLaunch? get pending => _phase.value == StarLaunchPhase.idle ? null : _launch;

  /// The launch in flight that nothing has picked up yet.
  StarLaunch? get unclaimed => _claimed ? null : pending;

  void launch(StarLaunch launch) {
    _launch = launch;
    _claimed = false;
    _start(StarLaunchPhase.lift);
  }

  /// Takes the launch to play it, if there is one nobody took yet.
  StarLaunch? claim() {
    final launch = unclaimed;
    if (launch != null) _claimed = true;
    return launch;
  }

  /// The star flies back home as a page closes: keep it hidden on the orbit
  /// until it lands.
  void returning(StarLaunch launch) {
    _launch = launch;
    _claimed = true;
    _start(StarLaunchPhase.bloom);
  }

  /// Moves the phase along with the effect's clock, [t] in 0..1 of [Motion.starLaunch].
  void follow(double t) {
    if (_launch == null) return;
    final ms = t * Motion.starLaunch.inMilliseconds;
    _phase.value = ms < StarLaunchFrame.liftEnd
        ? StarLaunchPhase.lift
        : ms < StarLaunchFrame.twinkleEnd
            ? StarLaunchPhase.twinkle
            : StarLaunchPhase.bloom;
  }

  /// The section is open: tell screen readers which one, and unlock.
  void land(BuildContext context) {
    final launch = pending;
    if (launch == null) return;
    SemanticsService.sendAnnouncement(View.of(context), launch.label, Directionality.of(context));
    end();
  }

  void end() {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      // Called while widgets build or are torn down, where listeners may not
      // rebuild: settle right after this frame instead.
      final launch = _launch;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (_launch == launch) end();
      });
      return;
    }
    _safety?.cancel();
    _safety = null;
    _launch = null;
    _phase.value = StarLaunchPhase.idle;
  }

  void _start(StarLaunchPhase phase) {
    _phase.value = phase;
    _safety?.cancel();
    _safety = Timer(safety, end);
  }
}

/// Tip radius at which a star centred at [center], with inner corners at
/// [inner] × tip, covers every corner of [size] (with a little margin).
double starCoverRadius(Offset center, Size size, {required double inner}) {
  final dx = math.max(center.dx, size.width - center.dx);
  final dy = math.max(center.dy, size.height - center.dy);
  return math.sqrt(dx * dx + dy * dy) / inner * 1.08;
}

/// Radius of a star blooming from [from] to [to], [g] in 0..1. It grows by the
/// same factor every moment, so the zoom looks even instead of rushing at the
/// end; eased in and out.
double starBloomRadius(double from, double to, double g) =>
    from * math.pow(to / from, Curves.easeInOutSine.transform(g)).toDouble();

/// Small sparkles that burst out from the tips of a star of tip radius [r];
/// [progress] runs 0..1 over the burst.
void paintStarSparkles(
  Canvas canvas,
  Offset o,
  double r, {
  required double rotation,
  required double progress,
  required List<Color> colors,
}) {
  final p = progress;
  if (p <= 0 || p >= 1) return;
  final travel = Curves.easeOutCubic.transform(p);
  final alpha = p < 0.2 ? p / 0.2 : 1 - (p - 0.2) / 0.8;
  for (var i = 0; i < 10; i++) {
    final tip = i.isEven;
    final a = rotation - math.pi / 2 + i * math.pi / 5;
    final base = tip ? math.min(r, 90.0) : math.min(r * 0.5, 45.0);
    final d = base + 10 + (tip ? 70 : 40) * travel;
    final c = o + Offset.fromDirection(a, d);
    final size = (tip ? 8.0 : 5.0) * (1 - 0.6 * p) + 1;
    canvas.drawPath(
      sparklePath(c, size),
      Paint()..color = colors[i % colors.length].withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
  }
}

/// The launched star at one moment, in a layer of [size]: it lifts off and
/// flies to the centre (P1), twinkles twice (P2), then blooms with the new
/// section inside it (P3).
class StarLaunchFrame {
  StarLaunchFrame(this.launch, double t, this.size) : ms = t * Motion.starLaunch.inMilliseconds;

  static const liftEnd = 400.0;
  static const twinkleEnd = 1000.0;
  static const _beat = 300.0;

  /// One tip's turn: the star lands upright after the lift.
  static const _tipTurn = 2 * math.pi / 5;

  final StarLaunch launch;
  final Size size;
  final double ms;

  double get _lift => (ms / liftEnd).clamp(0.0, 1.0);

  /// 0..1 through the bloom.
  double get bloom => ((ms - twinkleEnd) / (Motion.starLaunch.inMilliseconds - twinkleEnd)).clamp(0.0, 1.0);

  bool get blooming => ms >= twinkleEnd;

  /// sin(πu) of the current twinkle beat; 0 outside the twinkle.
  double get pulse {
    if (ms <= liftEnd || ms >= twinkleEnd) return 0;
    return math.sin(math.pi * ((ms - liftEnd) % _beat) / _beat);
  }

  Offset get center {
    if (ms >= liftEnd) return launch.center;
    final p0 = launch.origin;
    final c = launch.center;
    // A quadratic curve through a point raised above the midpoint.
    final control = Offset.lerp(p0, c, 0.5)! - Offset(0, math.min(80.0, (c - p0).distance / 2));
    final s = Curves.easeInOutCubic.transform(_lift);
    return p0 * ((1 - s) * (1 - s)) + control * (2 * s * (1 - s)) + c * (s * s);
  }

  double get radius {
    if (ms < liftEnd) return lerpDouble(launch.radius, launch.bigRadius, Curves.easeOutBack.transform(_lift))!;
    if (!blooming) return launch.bigRadius * (1 + 0.12 * pulse);
    final cover = starCoverRadius(launch.center, size, inner: IconStar.inner);
    return starBloomRadius(launch.bigRadius, cover, bloom);
  }

  double get rotation =>
      _tipTurn * Curves.easeOutCubic.transform(_lift) + 0.5 * Curves.easeOutCubic.transform(bloom);

  /// The star's color, washed with white on each twinkle.
  Color get fill => Color.lerp(launch.fill, const Color(0xFFFFFFFF), 0.35 * pulse)!;

  /// How strongly the old screen is dimmed.
  double get shade => 0.6 * Curves.easeOut.transform(_lift);

  /// The solid star fades out early in the bloom as the section shows through.
  double get solid => (1 - bloom / 0.22).clamp(0.0, 1.0);

  Path get star => moeStarPath(center, radius, rotation: rotation, inner: IconStar.inner);

  /// Where the new section shows: nowhere until the bloom, then inside the star.
  Path get clip => blooming ? star : Path();
}

/// Clips the new section to the blooming star, or with [inverse] the old
/// screen to everything outside it.
class StarLaunchClipper extends CustomClipper<Path> {
  StarLaunchClipper(this.launch, this.t, {this.inverse = false});

  final StarLaunch launch;
  final double t;
  final bool inverse;

  @override
  Path getClip(Size size) {
    final clip = StarLaunchFrame(launch, t, size).clip;
    if (!inverse) return clip;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPath(clip, Offset.zero);
  }

  @override
  bool shouldReclip(StarLaunchClipper old) => old.t != t || old.launch != launch || old.inverse != inverse;
}

/// Everything a launch draws over the screens at time [t]: the dimming
/// outside the star, the star itself, its twinkles, rim and sparkles.
class StarLaunchLayer extends StatelessWidget {
  const StarLaunchLayer({super.key, required this.launch, required this.t});

  final StarLaunch launch;
  final double t;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, box) {
        final frame = StarLaunchFrame(launch, t, box.biggest);
        final r = frame.radius;
        final o = frame.center;
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _ShadePainter(frame, c.background)),
            if (frame.solid > 0)
              Positioned(
                left: o.dx - r,
                top: o.dy - r,
                width: r * 2,
                height: r * 2,
                child: IconStar(
                  radius: r,
                  fill: frame.fill,
                  icon: launch.icon,
                  rotation: frame.rotation,
                  alpha: frame.solid,
                  outline: 3,
                ),
              ),
            CustomPaint(painter: _SparkPainter(frame, [c.sparkle, c.moon, launch.fill])),
          ],
        );
      },
    );
  }
}

class _ShadePainter extends CustomPainter {
  _ShadePainter(this.frame, this.color);

  final StarLaunchFrame frame;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (frame.shade <= 0) return;
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPath(frame.clip, Offset.zero);
    canvas.drawPath(outside, Paint()..color = color.withValues(alpha: frame.shade));
  }

  @override
  bool shouldRepaint(_ShadePainter old) => old.frame.ms != frame.ms || old.color != color;
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.frame, this.colors);

  final StarLaunchFrame frame;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final o = frame.center;
    final r = frame.radius;
    final pulse = frame.pulse;
    if (pulse > 0) {
      // Five small sparkles twinkle out past the tips.
      for (var i = 0; i < 5; i++) {
        final at = o + Offset.fromDirection(frame.rotation - math.pi / 2 + i * 2 * math.pi / 5, 1.25 * frame.launch.bigRadius);
        canvas.drawPath(sparklePath(at, 7), Paint()..color = colors[i % colors.length].withValues(alpha: pulse));
      }
    }
    if (!frame.blooming) return;

    // A rim in the star's color rides the growing edge, then fades.
    final fade = math.pow(1 - frame.bloom, 1.4).toDouble();
    canvas.drawPath(
      frame.star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * fade + 1
        ..strokeJoin = StrokeJoin.round
        ..color = frame.launch.fill.withValues(alpha: 0.9 * fade),
    );
    paintStarSparkles(
      canvas,
      o,
      r,
      rotation: frame.rotation,
      progress: (frame.ms - StarLaunchFrame.twinkleEnd) / 600,
      colors: colors,
    );
  }

  // Rebuilt only when the clock or the theme changes.
  @override
  bool shouldRepaint(_SparkPainter old) => true;
}
