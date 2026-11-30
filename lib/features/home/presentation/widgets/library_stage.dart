import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/speech_bubble.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../core/widgets/uni_reader.dart';
import '../../../../l10n/l10n.dart';
import '../learning_feature.dart';
import 'library_backdrop.dart';
import 'shelf_book.dart';

/// The playable part of Home: Uni standing with a book next to a bookcase
/// whose books open the app's sections. Tapping Uni makes Uni look up, smile
/// and ask what the user wants to practise; the shelf's "···" bubbles hop in
/// reply.
class LibraryStage extends StatefulWidget {
  const LibraryStage({super.key, required this.tone, required this.onOpen});

  final UniTone tone;
  final ValueChanged<LearningFeature> onOpen;

  /// How the features sit on the shelf, top row first.
  static const shelves = [
    [LearningFeature.vocabulary, LearningFeature.flashcards],
    [LearningFeature.grammar, LearningFeature.progress],
    [LearningFeature.conversation],
  ];

  @override
  State<LibraryStage> createState() => _LibraryStageState();
}

class _LibraryStageState extends State<LibraryStage> {
  static const _greetFor = Duration(seconds: 4);

  bool _greeting = false;
  int _hopTick = 0;
  Timer? _calmDown;

  void _greet() {
    HapticFeedback.selectionClick();
    setState(() {
      _greeting = true;
      _hopTick++;
    });
    _calmDown?.cancel();
    _calmDown = Timer(_greetFor, () {
      if (mounted) setState(() => _greeting = false);
    });
  }

  @override
  void dispose() {
    _calmDown?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = LibraryPalette.of(context);
    final l = context.l10n;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final floorH = (h * 0.15).clamp(48.0, 96.0);

        final caseW = (w * 0.34).clamp(128.0, 160.0);
        final caseBottom = floorH * 0.45;
        final caseH = math.min(h - caseBottom - Space.xl, caseW * 2.9);

        // Uni is the centrepiece: as big as the space allows, with headroom
        // above for the speech bubble. Uni's arm may tuck behind the bookcase.
        final ground = h - floorH * 0.38;
        final uniAreaW = w - caseW - Space.lg;
        final uniW = math.max(
          110.0,
          math.min(uniAreaW * 1.08, (ground - 76) / UniReader.groundAt * UniReader.aspectRatio),
        );
        final uniH = uniW / UniReader.aspectRatio;
        final uniLeft = (uniAreaW - uniW) / 2 + Space.xs;
        final uniTop = ground - uniH * UniReader.groundAt;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _FloorPainter(
                  palette: palette,
                  floorH: floorH,
                  rugCenter: Offset(uniLeft + uniW / 2, ground - 2),
                  rugWidth: uniW * 0.95,
                ),
              ),
            ),
            Positioned(
              left: uniLeft,
              top: uniTop,
              child: UniReader(
                width: uniW,
                tone: widget.tone,
                greeting: _greeting,
                onTap: _greet,
                semanticLabel: l.uniReadingLabel,
              ),
            ),
            Positioned(
              right: Space.lg,
              bottom: caseBottom,
              width: caseW,
              height: caseH,
              child: _Bookcase(palette: palette, hopTick: _hopTick, onOpen: widget.onOpen),
            ),
            Positioned(
              left: math.max(Space.sm, uniLeft + uniW * 0.08),
              bottom: h - (uniTop + uniH * 0.06),
              child: ExcludeSemantics(
                excluding: !_greeting,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _greeting ? 1 : 0,
                    duration: Motion.medium,
                    child: AnimatedScale(
                      scale: _greeting ? 1 : 0.6,
                      alignment: Alignment.bottomLeft,
                      duration: Motion.medium,
                      curve: Curves.easeOutBack,
                      child: ConstrainedBox(
                        // Stay clear of the bookcase so its "···" bubbles stay visible.
                        constraints: BoxConstraints(maxWidth: math.max(160, uniAreaW - Space.md)),
                        child: SpeechBubble(text: l.uniAsk, tailAt: 0.36),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Bookcase extends StatelessWidget {
  const _Bookcase({required this.palette, required this.hopTick, required this.onOpen});

  final LibraryPalette palette;
  final int hopTick;
  final ValueChanged<LearningFeature> onOpen;

  static const crown = 16.0;
  static const plinth = 14.0;
  static const post = 9.0;
  static const plank = 8.0;

  /// Height factor of each book within its row, so the shelf looks lived-in.
  static const _heights = {
    LearningFeature.vocabulary: 0.96,
    LearningFeature.flashcards: 0.84,
    LearningFeature.grammar: 0.88,
    LearningFeature.progress: 1.0,
    LearningFeature.conversation: 0.86,
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final innerW = box.maxWidth - post * 2;
        final rowSpan = (box.maxHeight - crown - plinth) / LibraryStage.shelves.length;
        final roomH = math.min(96.0, rowSpan - plank - ShelfBook.bubbleSpace - 4);
        return CustomPaint(
          painter: _BookcasePainter(palette: palette),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(post, crown, post, plinth),
            child: Column(
              children: [
                for (final (i, row) in LibraryStage.shelves.indexed)
                  SizedBox(
                    height: rowSpan,
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < LibraryStage.shelves.length - 1 ? plank : 0,
                        left: 2,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final feature in row)
                            ShelfBook(
                              feature: feature,
                              width: row.length == 1 ? math.min(64.0, innerW * 0.5) : math.min(42.0, innerW / 2 - 12),
                              height: roomH * _heights[feature]!,
                              hopTick: hopTick,
                              hopDelay: Duration(milliseconds: 70 * feature.index),
                              onTap: () => onOpen(feature),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BookcasePainter extends CustomPainter {
  _BookcasePainter({required this.palette});

  final LibraryPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const crown = _Bookcase.crown, plinth = _Bookcase.plinth, post = _Bookcase.post, plank = _Bookcase.plank;
    const outline = UniPalette.outline;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..color = outline;

    canvas.drawOval(
      Rect.fromLTWH(-6, size.height - 8, size.width + 12, 16),
      Paint()..color = outline.withValues(alpha: 0.12),
    );

    final frame = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8));
    canvas.drawRRect(frame, Paint()..color = palette.wood);
    final back = Rect.fromLTRB(post, crown, size.width - post, size.height - plinth);
    canvas.drawRect(back, Paint()..color = palette.shelfBack);

    final rows = LibraryStage.shelves.length;
    final span = (size.height - crown - plinth) / rows;
    for (var i = 0; i < rows; i++) {
      final bottom = crown + span * (i + 1);
      _paintDecor(canvas, back.right, bottom - (i < rows - 1 ? plank : 0), span, i);
      if (i < rows - 1) {
        final board = Rect.fromLTWH(post - 2, bottom - plank, size.width - post * 2 + 4, plank);
        canvas.drawRect(board, Paint()..color = palette.wood);
        canvas.drawLine(board.bottomLeft, board.bottomRight, Paint()
          ..color = palette.woodShade
          ..strokeWidth = 2);
        canvas.drawRect(board, line);
      }
    }
    canvas.drawRect(back, line);
    canvas.drawRRect(frame, line..strokeWidth = 2.6);
    // Crown moulding.
    canvas.drawLine(Offset(4, crown * 0.45), Offset(size.width - 4, crown * 0.45), Paint()
      ..color = palette.woodShade
      ..strokeWidth = 2);
  }

  /// Small non-interactive books tucked at the right end of each shelf.
  void _paintDecor(Canvas canvas, double right, double bottom, double span, int row) {
    final spines = palette.spines;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = UniPalette.outline.withValues(alpha: 0.6);
    if (row < 2) {
      for (var j = 0; j < 2; j++) {
        final h = math.min(span * (0.42 + 0.1 * ((row + j) % 2)), 64.0);
        final r = Rect.fromLTWH(right - 9.0 * (j + 1) - 2, bottom - h, 8, h);
        canvas.drawRect(r, Paint()..color = spines[(row * 2 + j) % spines.length]);
        canvas.drawRect(r, line);
      }
    } else {
      // A little stack of books lying down.
      for (var j = 0; j < 3; j++) {
        final r = Rect.fromLTWH(right - 34 + j * 2.0, bottom - 7.0 * (j + 1), 30 - j * 4.0, 7);
        canvas.drawRect(r, Paint()..color = spines[(j + 2) % spines.length]);
        canvas.drawRect(r, line);
      }
    }
  }

  @override
  bool shouldRepaint(_BookcasePainter old) => old.palette != palette;
}

class _FloorPainter extends CustomPainter {
  _FloorPainter({
    required this.palette,
    required this.floorH,
    required this.rugCenter,
    required this.rugWidth,
  });

  final LibraryPalette palette;
  final double floorH;
  final Offset rugCenter;
  final double rugWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height - floorH;
    // Extend past the stage so the floor runs under the nav bar edge.
    canvas.drawRect(Rect.fromLTRB(-400, top, size.width + 400, size.height + 40), Paint()..color = palette.floor);
    canvas.drawRect(Rect.fromLTRB(-400, top - 5, size.width + 400, top), Paint()..color = palette.woodShade);
    final seam = Paint()
      ..color = palette.floorLine
      ..strokeWidth = 2;
    for (final f in [0.38, 0.74]) {
      canvas.drawLine(Offset(-400, top + floorH * f), Offset(size.width + 400, top + floorH * f), seam);
    }
    final rug = Rect.fromCenter(center: rugCenter, width: rugWidth, height: floorH * 0.5);
    canvas.drawOval(rug, Paint()..color = palette.rug);
    canvas.drawOval(
      rug.deflate(6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = palette.floor.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(_FloorPainter old) =>
      old.palette != palette ||
      old.floorH != floorH ||
      old.rugCenter != rugCenter ||
      old.rugWidth != rugWidth;
}
