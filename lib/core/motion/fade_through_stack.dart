import 'package:flutter/widgets.dart';

import '../theme/app_tokens.dart';
import 'motion_scope.dart';

/// Keeps every child alive like an [IndexedStack] and fades through to the
/// new child when [index] changes: the old child fades out quickly, then the
/// new one fades in while settling from a slightly smaller size.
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

class _FadeThroughStackState extends State<FadeThroughStack> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: widget.duration, value: 1);
  late int _from = widget.index;

  @override
  void didUpdateWidget(FadeThroughStack old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _from = old.index;
      if (MotionScope.of(context)) {
        _t.forward(from: 0);
      } else {
        _t.value = 1;
      }
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final t = _t.value;
        final switching = t < 1 && _from != widget.index;
        final out = 1 - Curves.easeOut.transform((t / 0.35).clamp(0.0, 1.0));
        final inT = Curves.easeOutCubic.transform(((t - 0.2) / 0.8).clamp(0.0, 1.0));
        return Stack(
          fit: StackFit.expand,
          children: [
            for (final (i, child) in widget.children.indexed)
              _layer(
                child,
                active: i == widget.index,
                visible: i == widget.index || (switching && i == _from),
                opacity: !switching ? 1 : (i == widget.index ? inT : out),
                scale: switching && i == widget.index ? 0.97 + 0.03 * inT : 1,
              ),
          ],
        );
      },
    );
  }

  Widget _layer(Widget child, {required bool active, required bool visible, required double opacity, required double scale}) {
    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: active,
        child: IgnorePointer(
          ignoring: !active,
          child: ExcludeSemantics(
            excluding: !active,
            child: Opacity(
              opacity: opacity,
              child: Transform.scale(scale: scale, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
