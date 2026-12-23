import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'cute_icons.dart';
import 'sparkle.dart';
import 'uni.dart';

/// A plump moe star with an icon in the middle, outlined like Uni. [radius] is
/// the tip radius; the widget is a square twice that size around the centre.
///
/// [alpha] fades the whole star by painting with translucent colors (no
/// saveLayer), and [glint] shows the little white sparkle at its top-left.
class IconStar extends StatelessWidget {
  const IconStar({
    super.key,
    required this.radius,
    required this.fill,
    required this.icon,
    this.rotation = 0,
    this.alpha = 1,
    this.glint = 0,
    this.outline = 2.5,
    this.rise = 0,
  });

  /// Inner corners as a share of the tip radius: rounder than the page star,
  /// so the icon fits.
  static const inner = 0.55;

  final double radius;
  final Color fill;
  final CuteIconData icon;
  final double rotation;
  final double alpha;
  final double glint;
  final double outline;

  /// How much of the star, from the bottom up, is gold: 0..1.
  final double rise;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: radius * 2,
      child: CustomPaint(
        painter: _BodyPainter(radius, fill, rotation, alpha, outline, rise, UniPalette.stars.first),
        foregroundPainter: glint > 0 ? _GlintPainter(radius, rotation, alpha * glint) : null,
        child: Center(
          child: Transform.rotate(
            angle: rotation,
            child: CuteIcon(
              icon,
              size: radius * 0.8,
              color: UniPalette.eye.withValues(alpha: alpha),
              backOpacity: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter(this.r, this.fill, this.rotation, this.alpha, this.outline, this.rise, this.gold);

  final double r;
  final Color fill;
  final double rotation;
  final double alpha;
  final double outline;
  final double rise;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final star = moeStarPath(size.center(Offset.zero), r, rotation: rotation, inner: IconStar.inner);
    canvas.drawPath(star, Paint()..color = fill.withValues(alpha: fill.a * alpha));
    if (rise > 0) {
      final box = star.getBounds();
      canvas
        ..save()
        ..clipRect(Rect.fromLTRB(box.left, box.bottom - rise * box.height, box.right, box.bottom))
        ..drawPath(star, Paint()..color = gold.withValues(alpha: alpha))
        ..restore();
    }
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = outline
        ..strokeJoin = StrokeJoin.round
        ..color = UniPalette.outline.withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.r != r ||
      old.fill != fill ||
      old.rotation != rotation ||
      old.alpha != alpha ||
      old.outline != outline ||
      old.rise != rise ||
      old.gold != gold;
}

class _GlintPainter extends CustomPainter {
  _GlintPainter(this.r, this.rotation, this.alpha);

  final double r;
  final double rotation;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final at = Offset(-0.38 * r, -0.42 * r);
    final turned = Offset(
      at.dx * math.cos(rotation) - at.dy * math.sin(rotation),
      at.dx * math.sin(rotation) + at.dy * math.cos(rotation),
    );
    canvas.drawPath(
      sparklePath(size.center(Offset.zero) + turned, 0.18 * r),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
  }

  @override
  bool shouldRepaint(_GlintPainter old) => old.r != r || old.rotation != rotation || old.alpha != alpha;
}
