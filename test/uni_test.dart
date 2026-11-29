import 'dart:io';
import 'dart:ui' as ui;

import 'package:ai_language/core/widgets/uni.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Uni spins: the globe looks different a few seconds later', (tester) async {
    final boundary = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: RepaintBoundary(
          key: boundary,
          child: const ColoredBox(
            color: Color(0xFFFAF7FF),
            child: Wrap(children: [
              Uni(size: 200),
              Uni(size: 200, tone: UniTone.sky, mood: UniMood.wink),
              Uni(size: 120, tone: UniTone.peach, orbit: false),
            ]),
          ),
        ),
      ),
    ));

    Future<ui.Image> grab() => tester.runAsync(
          () => (boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(),
        ).then((i) => i!);

    final first = await grab();
    await tester.pump(const Duration(seconds: 3));
    final later = await grab();

    final a = (await tester.runAsync(() => first.toByteData()))!;
    final b = (await tester.runAsync(() => later.toByteData()))!;
    var changed = 0;
    for (var i = 0; i < a.lengthInBytes; i += 4) {
      if (a.getUint32(i) != b.getUint32(i)) changed++;
    }
    expect(changed, greaterThan(500), reason: 'continents and stars moved');

    final dumpDir = Platform.environment['UNI_FRAMES'];
    if (dumpDir != null) {
      for (final (name, image) in [('uni_0s', first), ('uni_3s', later)]) {
        final png = await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.png));
        File('$dumpDir/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      }
    }
  });
}
