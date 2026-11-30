import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// A rounded speech bubble with a little tail at the bottom, used when Uni
/// talks to the user. [tailAt] places the tail along the bottom edge (0 → 1).
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.text, this.tailAt = 0.32});

  final String text;
  final double tailAt;

  static const _tail = 10.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      child: CustomPaint(
        painter: _BubblePainter(fill: c.surface, border: c.primary, tailAt: tailAt),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md + _tail),
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: c.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({required this.fill, required this.border, required this.tailAt});

  final Color fill;
  final Color border;
  final double tailAt;

  @override
  void paint(Canvas canvas, Size size) {
    const tail = SpeechBubble._tail;
    final body = Rect.fromLTWH(0, 0, size.width, size.height - tail);
    final x = (size.width * tailAt).clamp(Radii.control + 8, size.width - Radii.control - 8);
    final path = Path.combine(
      PathOperation.union,
      Path()..addRRect(RRect.fromRectAndRadius(body, const Radius.circular(Radii.control))),
      Path()
        ..moveTo(x - 9, body.bottom - 2)
        ..quadraticBezierTo(x - 4, body.bottom + tail * 0.6, x - 10, size.height)
        ..quadraticBezierTo(x + 6, body.bottom + tail * 0.5, x + 9, body.bottom - 2)
        ..close(),
    );
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = border,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.fill != fill || old.border != border || old.tailAt != tailAt;
}
