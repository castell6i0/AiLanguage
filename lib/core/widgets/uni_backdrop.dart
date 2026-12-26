// A big, blurred Uni behind the learning pages, spinning in bursts like the OIIA cat.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart' hide Image;

import '../motion/motion_scope.dart';
import 'uni.dart';

class UniBackdrop extends StatefulWidget {
  const UniBackdrop({super.key});

  /// Each cycle: this many turns, then a rest facing the learner. Under 3 turns a second even at full speed.
  static const _cycle = Duration(milliseconds: 5000);
  static const _spinning = 0.52;
  static const _turns = 4;

  /// How far round Uni is, 0..1. Every page reads the same clock, so changing pages doesn't make Uni jump.
  static double turnAt(Duration now) {
    final t = now.inMicroseconds % _cycle.inMicroseconds / _cycle.inMicroseconds / _spinning;
    // Not Curves.easeInOutSine: it is approximate, and four turns make its error a visible jitter.
    return t >= 1 ? 0 : (1 - math.cos(math.pi * t)) / 2 * _turns % 1;
  }

  @override
  State<UniBackdrop> createState() => _UniBackdropState();
}

class _UniBackdropState extends State<UniBackdrop> with SingleTickerProviderStateMixin {
  final _turn = ValueNotifier(0.0);
  late final _ticker = createTicker(
    (_) => _turn.value = UniBackdrop.turnAt(SchedulerBinding.instance.currentFrameTimeStamp),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MotionScope.of(context)) {
      _ticker.stop();
      _turn.value = 0;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The screen's height, not the page's, so Uni stays put when the keyboard opens or the tab bar goes away.
    final height = MediaQuery.sizeOf(context).height;
    return IgnorePointer(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: height,
        maxHeight: height,
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _BackdropPainter(
              _turn,
              UniPalette.of(UniScope.of(context)),
              // Faint enough for muted text to stay readable on top.
              Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.32,
            ),
          ),
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.turn, this.palette, this.opacity) : super(repaint: turn);

  final ValueNotifier<double> turn;
  final UniPalette palette;
  final double opacity;

  static const _uni = 120.0, _margin = 8.0, _box = _uni + 2 * _margin;

  /// Uni's diameter as a share of the screen's height, unless the screen is narrower than that.
  static const _share = 0.55;

  static Image _raster(void Function(Canvas) draw) {
    final recorder = PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(_box.toInt(), _box.toInt());
    picture.dispose();
    return image;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Blurred small, then enlarged: a full-size blur on every frame would be far too slow on a phone.
    final sharp = _raster((small) {
      small.translate(_margin, _margin);
      Uni.paintTurned(small, const Size.square(_uni), palette, turn.value * 2 * math.pi);
    });
    // Blurred as an image with a clear margin: blurring the drawing itself smears Uni's edge outwards on Android.
    final image = _raster(
      (small) => small.drawImage(
        sharp,
        Offset.zero,
        Paint()..imageFilter = ImageFilter.blur(sigmaX: 2.6, sigmaY: 2.6, tileMode: TileMode.decal),
      ),
    );
    sharp.dispose();
    final side = math.min(size.height * _share, size.width) * _box / _uni;
    canvas.drawImageRect(
      image,
      const Rect.fromLTWH(0, 0, _box, _box),
      Rect.fromCenter(center: size.center(Offset.zero), width: side, height: side),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, opacity)
        ..filterQuality = FilterQuality.medium,
    );
    image.dispose();
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.palette != palette || old.opacity != opacity;
}
