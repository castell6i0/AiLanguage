import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/motion/motion_scope.dart';
import '../../../../core/motion/pointer_tracker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/sparkle.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../../../profile/presentation/profile_providers.dart';

/// Shown right after signing in or up. Uni pops into the middle of the
/// screen, winks with a glint, stars burst out and circle, Uni says hello,
/// and then Home opens through the star transition from Uni. A tap skips
/// ahead.
class HelloScreen extends ConsumerStatefulWidget {
  const HelloScreen({super.key, this.firstTime = false});

  /// The user just created their account (rather than signing back in).
  final bool firstTime;

  /// How long the greeting plays before Home opens.
  static const length = Duration(milliseconds: 3200);

  /// With motion turned off: a still greeting, held this long.
  static const stillLength = Duration(milliseconds: 2200);

  @override
  ConsumerState<HelloScreen> createState() => _HelloScreenState();
}

class _HelloScreenState extends ConsumerState<HelloScreen> with SingleTickerProviderStateMixin {
  static const _uniSize = 200.0;

  /// Uni's globe radius inside its 200 px canvas (see `Uni`).
  static const _globe = _uniSize * 0.355;

  late final AnimationController _show = AnimationController(vsync: this, duration: HelloScreen.length);
  final _uni = GlobalKey();
  Timer? _stillTimer;
  bool _started = false;
  bool _still = false;
  bool _winked = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _show
      ..addListener(_onTick)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _goHome();
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = !MotionScope.of(context);
    if (_still) {
      _stillTimer = Timer(HelloScreen.stillLength, _goHome);
    } else {
      _show.forward();
    }
  }

  @override
  void dispose() {
    _stillTimer?.cancel();
    _show.dispose();
    super.dispose();
  }

  void _onTick() {
    if (!_winked && _show.value >= 0.24) {
      _winked = true;
      HapticFeedback.lightImpact();
    }
  }

  /// Opens Home, with the transition's star starting from Uni.
  void _goHome() {
    if (_left || !mounted) return;
    _left = true;
    _stillTimer?.cancel();
    final box = _uni.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      PointerTracker.instance.record(box.localToGlobal(box.size.center(Offset.zero)));
    }
    context.go(AppRoutes.home);
  }

  String _greeting(AppLocalizations l) {
    final name = ref.watch(currentProfileProvider).value?.displayName.trim() ?? '';
    if (widget.firstTime) return name.isEmpty ? l.helloNewNoName : l.helloNew(name);
    return name.isEmpty ? l.helloBackNoName : l.helloBack(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final greeting = _greeting(l);
    return Semantics(
      button: true,
      label: greeting,
      onTapHint: l.helloContinue,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goHome,
        child: PageShell(
          dreamy: true,
          scrollable: false,
          child: Center(
            child: AnimatedBuilder(
              animation: _show,
              builder: (context, _) => _scene(context, greeting),
            ),
          ),
        ),
      ),
    );
  }

  Widget _scene(BuildContext context, String greeting) {
    final c = context.colors;
    final t = _show.value;
    double span(double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

    // Timeline over 3.2 s: pop in (0–640 ms), wink (700–1600 ms) with a
    // glint, stars burst from behind Uni (from 830 ms), hello (1280–1800 ms).
    final pop = _still ? 1.0 : Curves.easeOutBack.transform(span(0, 0.2));
    final appear = _still ? 1.0 : span(0, 0.07);
    final wink = _still
        ? 1.0
        : Curves.easeInOut.transform(span(0.22, 0.29)) - Curves.easeInOut.transform(span(0.44, 0.5));
    final glint = _still ? 0.0 : span(0.25, 0.47);
    final burst = _still ? 0.0 : span(0.26, 1);
    final say = _still ? 1.0 : Curves.easeOutCubic.transform(span(0.4, 0.56));
    // A gentle float once Uni has landed.
    final float = -4 * math.sin(2 * math.pi * t * 3200 / 2400) * span(0.15, 0.3);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 300,
          height: 260,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (burst > 0)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _BurstPainter(t: burst, core: _globe, colors: [c.sun, c.blush, c.sparkle]),
                  ),
                ),
              Transform.translate(
                offset: Offset(0, float),
                child: Opacity(
                  opacity: appear,
                  child: Transform.scale(
                    scale: 0.35 + 0.65 * pop,
                    child: SkyCenter(child: Uni(key: _uni, size: _uniSize, wink: wink)),
                  ),
                ),
              ),
              if (glint > 0 && glint < 1)
                Transform.translate(
                  // The outer corner of Uni's right (winking) eye.
                  offset: Offset(_globe * 0.62, -_globe * 0.3 + float),
                  child: CustomPaint(size: const Size.square(30), painter: _GlintPainter(glint, c.sun)),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.xl),
        Opacity(
          opacity: say,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - say)),
            child: Text(
              greeting,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
      ],
    );
  }
}

/// Stars that fly out from behind Uni, then keep drifting round it while
/// they twinkle and fade.
class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.t, required this.core, required this.colors});

  /// 0..1 over the burst.
  final double t;

  /// Uni's globe radius.
  final double core;
  final List<Color> colors;

  static const _count = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final out = Curves.easeOutCubic.transform((t / 0.35).clamp(0.0, 1.0));
    final fade = t < 0.75 ? 1.0 : 1 - (t - 0.75) / 0.25;
    for (var i = 0; i < _count; i++) {
      final big = i.isEven;
      final reach = core * (big ? 1.8 : 1.42) + (i % 3) * 10;
      final d = core * 0.3 + (reach - core * 0.3) * out;
      final a = i * 2 * math.pi / _count - math.pi / 2 + t * (big ? 1.1 : -0.8);
      final p = c + Offset(math.cos(a) * d, math.sin(a) * d * 0.82);
      final twinkle = 1 + 0.18 * math.sin(t * 2 * math.pi * 4 + i);
      final r = (big ? 10.0 : 6.0) * (0.4 + 0.6 * out) * twinkle;
      final paint = Paint()..color = colors[i % colors.length].withValues(alpha: fade.clamp(0.0, 1.0));
      canvas.drawPath(big ? moeStarPath(p, r, rotation: t * 3 + i) : sparklePath(p, r), paint);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t || old.core != core;
}

/// The little "ting" of light at Uni's eye as it winks.
class _GlintPainter extends CustomPainter {
  _GlintPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.sin(t * math.pi);
    if (s <= 0) return;
    final c = size.center(Offset.zero);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t * 1.6);
    canvas.drawPath(sparklePath(Offset.zero, size.width / 2 * s), Paint()..color = color);
    canvas.restore();
    canvas.drawCircle(
      c + Offset(size.width * 0.42, -size.width * 0.3) * (0.6 + 0.4 * t),
      2.2 * s,
      Paint()..color = color.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(_GlintPainter old) => old.t != t || old.color != color;
}
