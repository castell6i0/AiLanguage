// Uni saying something: Uni on the left and a speech bubble whose tail points back to Uni.
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'uni.dart';

class UniSays extends StatelessWidget {
  const UniSays({
    super.key,
    required this.child,
    this.size = 72,
    this.joy = 0,
    this.orbit = false,
    this.fill,
    this.onTap,
    this.tooltip,
  });

  final Widget child;
  final double size;

  /// 0..1, see [UniFace.joy].
  final double joy;
  final bool orbit;
  final Color? fill;

  /// Makes the whole bubble a button.
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final color = fill ?? context.colors.surfaceSoft;
    Widget bubble = Material(
      color: color,
      borderRadius: BorderRadius.circular(Radii.control),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
          child: DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.375),
            child: child,
          ),
        ),
      ),
    );
    if (onTap != null) bubble = MergeSemantics(child: Semantics(button: true, child: bubble));
    if (tooltip != null) bubble = Tooltip(message: tooltip, child: bubble);
    return Row(
      children: [
        ExcludeSemantics(
          child: Uni(
            size: size,
            orbit: orbit,
            face: UniFace(joy: joy),
          ),
        ),
        const SizedBox(width: Space.lg),
        Flexible(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -11,
                top: 0,
                bottom: 0,
                child: Center(
                  child: CustomPaint(size: const Size(12, 22), painter: _TailPainter(color)),
                ),
              ),
              bubble,
            ],
          ),
        ),
      ],
    );
  }
}

class _TailPainter extends CustomPainter {
  _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(12, 0)
        ..cubicTo(11, 7, 7, 11, 0, 13)
        ..cubicTo(7, 14, 11, 17, 12, 22)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.color != color;
}
