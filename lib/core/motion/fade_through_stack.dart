import 'package:flutter/widgets.dart';

import '../theme/app_tokens.dart';
import 'motion_scope.dart';
import 'star_launch.dart';

/// Keeps every child alive like an [IndexedStack] and fades through to the
/// new child when [index] changes: the old child fades out quickly, then the
/// new one fades in while settling from a slightly smaller size.
///
/// When a star from Home's orbit asked for the switch (see [StarLauncher]),
/// the star plays instead: the old child stays on screen under it, and the new
/// one shows inside the star as it blooms.
///
/// The widgets around each child never change type, so children (such as
/// tab navigators) keep their state across switches.
class FadeThroughStack extends StatefulWidget {
  const FadeThroughStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = Motion.medium,
  });

  final int index;
  final List<Widget> children;
  final Duration duration;

  @override
  State<FadeThroughStack> createState() => _FadeThroughStackState();
}

class _FadeThroughStackState extends State<FadeThroughStack> with TickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: widget.duration, value: 1);
  late final AnimationController _star = AnimationController(vsync: this, duration: Motion.starLaunch)
    ..addListener(() => StarLauncher.instance.follow(_star.value))
    ..addStatusListener(_onStarStatus);
  late int _from = widget.index;
  StarLaunch? _launch;

  @override
  void didUpdateWidget(FadeThroughStack old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _from = old.index;
    final motion = MotionScope.of(context);
    if (_launch != null) {
      // Switched again mid-launch (e.g. the browser's back button): drop the
      // star and show the new child right away.
      _stopStar();
      _t.value = 1;
      return;
    }
    _launch = motion ? StarLauncher.instance.claim() : null;
    if (_launch != null) {
      _star.forward(from: 0);
    } else if (motion) {
      _t.forward(from: 0);
    } else {
      _t.value = 1;
    }
  }

  void _onStarStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    StarLauncher.instance.land(context);
    setState(() => _launch = null);
  }

  void _stopStar() {
    _star.stop();
    _launch = null;
    StarLauncher.instance.end();
  }

  @override
  void dispose() {
    if (_launch != null) _stopStar();
    _t.dispose();
    _star.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_t, _star]),
      builder: (context, _) {
        final launch = _launch;
        final t = _t.value;
        final switching = launch == null && t < 1 && _from != widget.index;
        final out = 1 - Curves.easeOut.transform((t / 0.35).clamp(0.0, 1.0));
        final inT = Curves.easeOutCubic.transform(((t - 0.2) / 0.8).clamp(0.0, 1.0));
        return Stack(
          fit: StackFit.expand,
          children: [
            for (final (i, child) in widget.children.indexed)
              _layer(
                child,
                active: i == widget.index && launch == null,
                visible: i == widget.index || ((switching || launch != null) && i == _from),
                // The old child keeps moving under the star until it is gone.
                ticking: i == widget.index || (launch != null && i == _from),
                // The two children split the screen along the star's edge.
                clipper: launch == null || (i != widget.index && i != _from)
                    ? null
                    : StarLaunchClipper(launch, _star.value, inverse: i == _from),
                opacity: !switching ? 1 : (i == widget.index ? inT : out),
                scale: switching && i == widget.index ? 0.97 + 0.03 * inT : 1,
              ),
            if (launch != null) IgnorePointer(child: StarLaunchLayer(launch: launch, t: _star.value)),
          ],
        );
      },
    );
  }

  Widget _layer(
    Widget child, {
    required bool active,
    required bool visible,
    required bool ticking,
    required CustomClipper<Path>? clipper,
    required double opacity,
    required double scale,
  }) {
    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: ticking,
        child: IgnorePointer(
          ignoring: !active,
          child: ExcludeSemantics(
            excluding: !active,
            child: ClipPath(
              clipper: clipper,
              clipBehavior: clipper == null ? Clip.none : Clip.antiAlias,
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(scale: scale, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
