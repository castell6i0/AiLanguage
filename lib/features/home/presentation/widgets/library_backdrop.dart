import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/sparkle.dart';

/// Illustration colors for Uni's library. These are art colors (like Uni's own
/// palette), tuned per theme so the scene reads as a sunny reading room in
/// light mode and a moonlit one in dark mode.
@immutable
class LibraryPalette {
  const LibraryPalette({
    required this.wall,
    required this.shelfBack,
    required this.wood,
    required this.woodShade,
    required this.floor,
    required this.floorLine,
    required this.rug,
    required this.spines,
    required this.light,
    required this.dust,
  });

  final Color wall;
  final Color shelfBack;
  final Color wood;
  final Color woodShade;
  final Color floor;
  final Color floorLine;
  final Color rug;
  final List<Color> spines;
  final Color light;
  final Color dust;

  static const _day = LibraryPalette(
    wall: Color(0xFFF3EDFF),
    shelfBack: Color(0xFFE8DEFC),
    wood: Color(0xFFC9B6F2),
    woodShade: Color(0xFFA990E6),
    floor: Color(0xFFE2D6FA),
    floorLine: Color(0xFFD2C2F4),
    rug: Color(0xFFFFD9E6),
    spines: [
      Color(0xFFD9CCF7),
      Color(0xFFF6D3E1),
      Color(0xFFCFEBDD),
      Color(0xFFFAE6C0),
      Color(0xFFCCDDF8),
      Color(0xFFE4D6FB),
    ],
    light: Color(0xFFFFFFFF),
    dust: Color(0xFFCDBBFF),
  );

  static const _night = LibraryPalette(
    wall: Color(0xFF1B1533),
    shelfBack: Color(0xFF231B42),
    wood: Color(0xFF4A3D80),
    woodShade: Color(0xFF362C63),
    floor: Color(0xFF251D47),
    floorLine: Color(0xFF30265B),
    rug: Color(0xFF3D2A55),
    spines: [
      Color(0xFF3B3068),
      Color(0xFF4C2F58),
      Color(0xFF284848),
      Color(0xFF52472E),
      Color(0xFF2D3C66),
      Color(0xFF3A2E5E),
    ],
    light: Color(0xFFFFE08A),
    dust: Color(0xFFFFF3C4),
  );

  static LibraryPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _night : _day;
}

/// Full-screen wall of bookshelves behind the Home screen, with a soft beam of
/// light and a few floating specks of dust.
class LibraryBackdrop extends StatelessWidget {
  const LibraryBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _BackdropPainter(LibraryPalette.of(context)),
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.palette);

  final LibraryPalette palette;

  static const _unit = 124.0;
  static const _row = 108.0;
  static const _plank = 8.0;
  static const _post = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.wall);

    final units = (size.width / _unit).ceil() + 1;
    final offsetX = (size.width - units * _unit) / 2;
    final back = Paint()..color = palette.shelfBack;
    final wood = Paint()..color = palette.wood;
    final shade = Paint()..color = palette.woodShade;

    for (var u = 0; u < units; u++) {
      final x0 = offsetX + u * _unit;
      canvas.drawRect(Rect.fromLTWH(x0, 0, _unit, size.height), back);
      var y = 26.0;
      var row = 0;
      while (y < size.height) {
        _paintSpines(canvas, x0 + _post, y, _unit - _post, _row - _plank, seed: u * 31 + row * 7);
        canvas.drawRect(Rect.fromLTWH(x0, y + _row - _plank, _unit, _plank), wood);
        canvas.drawRect(Rect.fromLTWH(x0, y + _row - 2, _unit, 2), shade);
        y += _row;
        row++;
      }
      canvas.drawRect(Rect.fromLTWH(x0, 0, _post, size.height), wood);
      canvas.drawRect(Rect.fromLTWH(x0 + _post - 2, 0, 2, size.height), shade);
    }

    _paintLight(canvas, size);
    _paintDust(canvas, size);
  }

  /// Deterministic rows of muted book spines, with the odd leaning book.
  void _paintSpines(Canvas canvas, double x0, double top, double width, double height, {required int seed}) {
    var x = x0 + 6;
    var i = seed;
    final bottom = top + height;
    while (true) {
      final w = 9.0 + (i * 7 % 7);
      final h = height * (0.56 + (i * 13 % 30) / 100);
      if (x + w > x0 + width - 6) break;
      final color = palette.spines[i % palette.spines.length];
      if (i % 9 == 4 && x + h * 0.5 < x0 + width - 8) {
        // A book leaning on its neighbour.
        canvas.save();
        canvas.translate(x, bottom);
        canvas.rotate(0.32);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0, -h, w, h), const Radius.circular(2)),
          Paint()..color = color,
        );
        canvas.restore();
        x += w + h * 0.32 + 2;
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, bottom - h, w, h), const Radius.circular(2)),
          Paint()..color = color,
        );
        canvas.drawRect(
          Rect.fromLTWH(x, bottom - h + h * 0.16, w, 2),
          Paint()..color = palette.wall.withValues(alpha: 0.35),
        );
        x += w + 2;
      }
      i++;
    }
  }

  void _paintLight(Canvas canvas, Size size) {
    final beam = Path()
      ..moveTo(size.width * 0.08, 0)
      ..lineTo(size.width * 0.42, 0)
      ..lineTo(size.width * 0.98, size.height * 0.78)
      ..lineTo(size.width * 0.52, size.height * 0.86)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.light.withValues(alpha: 0.34),
            palette.light.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  void _paintDust(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final paint = Paint()..color = palette.dust.withValues(alpha: 0.7);
    for (var i = 0; i < 9; i++) {
      final c = Offset(
        size.width * (0.2 + 0.7 * rnd.nextDouble()),
        size.height * (0.12 + 0.6 * rnd.nextDouble()),
      );
      if (i.isEven) {
        canvas.drawPath(sparklePath(c, 3.5 + 3 * rnd.nextDouble()), paint);
      } else {
        canvas.drawCircle(c, 1.6, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.palette != palette;
}
