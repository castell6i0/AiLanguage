import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ai_language/core/widgets/uni_reader.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Uni stands reading, glances up at the user, and smiles when greeted', (tester) async {
    final boundary = GlobalKey();
    final greeting = ValueNotifier(false);
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: RepaintBoundary(
          key: boundary,
          child: ColoredBox(
            color: const Color(0xFFF3EDFF),
            child: ValueListenableBuilder(
              valueListenable: greeting,
              builder: (context, greet, _) => UniReader(width: 220, greeting: greet, onTap: () => taps++),
            ),
          ),
        ),
      ),
    ));

    Future<(ui.Image, ByteData)> grab() async {
      final image = (await tester.runAsync(
        () => (boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(),
      ))!;
      return (image, (await tester.runAsync(() => image.toByteData()))!);
    }

    int diff(ByteData a, ByteData b) {
      var n = 0;
      for (var i = 0; i < a.lengthInBytes; i += 4) {
        if (a.getUint32(i) != b.getUint32(i)) n++;
      }
      return n;
    }

    final (readingImg, reading) = await grab();
    // The first glance window starts at 30% of the 16 s idle loop.
    await tester.pump(const Duration(milliseconds: 5400));
    final (glanceImg, glance) = await grab();
    expect(diff(reading, glance), greaterThan(400), reason: 'Uni looked up from the book');

    await tester.tap(find.byType(UniReader));
    expect(taps, 1);
    greeting.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final (greetImg, greet) = await grab();
    expect(diff(glance, greet), greaterThan(400), reason: 'book lowered and Uni smiles');

    final dumpDir = Platform.environment['UNI_FRAMES'];
    if (dumpDir != null) {
      for (final (name, image) in [('reader_reading', readingImg), ('reader_glance', glanceImg), ('reader_greet', greetImg)]) {
        final png = await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.png));
        File('$dumpDir/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      }
    }
  });
}
