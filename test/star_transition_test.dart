import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ai_language/core/motion/pointer_tracker.dart';
import 'package:ai_language/core/motion/star_page.dart';
import 'package:ai_language/core/theme/app_colors.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _oldColor = Color(0xFFFAF7FF);
const _newColor = Color(0xFFDDF7EC);
const _tap = Offset(280, 600);

void main() {
  testWidgets('a moe star pops at the tap point, grows over the screen and keeps page state',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var nextPageInits = 0;
    final boundary = GlobalKey();
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        pageBuilder: (c, s) => StarPage(
          key: s.pageKey,
          child: Builder(
            builder: (context) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push('/next'),
              child: const ColoredBox(color: _oldColor, child: SizedBox.expand()),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/next',
        pageBuilder: (c, s) => StarPage(
          key: s.pageKey,
          child: _CountingPage(onInit: () => nextPageInits++),
        ),
      ),
    ]);

    await tester.pumpWidget(RepaintBoundary(
      key: boundary,
      child: MaterialApp.router(
        theme: ThemeData(extensions: const [AppColors.light]),
        routerConfig: router,
        builder: (context, child) => PointerTrackerScope(child: child!),
      ),
    ));

    await tester.tapAt(_tap);
    await tester.pump();

    final frames = <int, ui.Image>{};
    Future<ByteData> grab(int ms) async {
      final image = await tester.runAsync(
        () => (boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(),
      );
      frames[ms] = image!;
      return (await tester.runAsync(() => image.toByteData()))!;
    }

    Color at(ByteData d, Offset p) {
      final i = (p.dy.toInt() * 375 + p.dx.toInt()) * 4;
      return Color.fromARGB(d.getUint8(i + 3), d.getUint8(i), d.getUint8(i + 1), d.getUint8(i + 2));
    }

    await tester.pump(const Duration(milliseconds: 100));
    final popping = await grab(100);
    expect(at(popping, _tap), AppColors.light.moon, reason: 'a solid star pops at the tap point');
    expect(at(popping, const Offset(4, 4)), _oldColor);

    await tester.pump(const Duration(milliseconds: 500));
    final resting = await grab(600);
    expect(at(resting, _tap), AppColors.light.moon, reason: 'the star rests a moment so its face is seen');

    await tester.pump(const Duration(milliseconds: 500));
    final growing = await grab(1100);
    expect(at(growing, _tap), _newColor, reason: 'the new page shows inside the star');
    expect(at(growing, const Offset(4, 4)), _oldColor, reason: 'far corner still shows the old page');

    await tester.pump(const Duration(milliseconds: 500));
    final late = await grab(1600);
    expect(at(late, const Offset(4, 4)), _oldColor, reason: 'still zooming 1.6 s in, not rushed');

    await tester.pumpAndSettle();
    final settled = await grab(2200);
    expect(at(settled, const Offset(4, 4)), _newColor);
    expect(at(settled, _tap), _newColor);
    expect(nextPageInits, 1, reason: 'the page is not rebuilt from scratch when the clip is removed');

    final dumpDir = Platform.environment['STAR_FRAMES'];
    if (dumpDir != null) {
      for (final MapEntry(:key, :value) in frames.entries) {
        final png = await tester.runAsync(() => value.toByteData(format: ui.ImageByteFormat.png));
        File('$dumpDir/star_${key}ms.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      }
    }
  });
}

class _CountingPage extends StatefulWidget {
  const _CountingPage({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_CountingPage> createState() => _CountingPageState();
}

class _CountingPageState extends State<_CountingPage> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: _newColor, child: SizedBox.expand());
}
