import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

Path sparklePath(Offset c, double r) {
  final k = r * 0.22;
  return Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
    ..close();
}

class Sparkle extends StatelessWidget {
  const Sparkle({super.key, this.size = 16, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SparklePainter(color ?? context.colors.sparkle),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(sparklePath(size.center(Offset.zero), size.width / 2), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color;
}

class DreamySky extends StatelessWidget {
  const DreamySky({super.key});

  static const _stars = <(double, double, double)>[
    (0.15, 0.20, 10),
    (0.85, 0.27, 12),
    (0.05, 0.37, 6),
    (0.95, 0.46, 6),
    (0.04, 0.60, 7),
    (0.95, 0.69, 5),
  ];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _SkyPainter(context.colors.sparkle),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final star = Paint()..color = color.withValues(alpha: 0.75);
    final dot = Paint()..color = color.withValues(alpha: 0.5);
    for (final (x, y, r) in DreamySky._stars) {
      final c = Offset(size.width * x, size.height * y);
      canvas.drawPath(sparklePath(c, r), star);
      canvas.drawCircle(c + Offset(r * 2.4, r * 1.6), r * 0.22, dot);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.color != color;
}
