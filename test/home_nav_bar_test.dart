import 'dart:io';
import 'dart:ui' as ui;

import 'package:ai_language/core/motion/motion_scope.dart';
import 'package:ai_language/core/theme/app_colors.dart';
import 'package:ai_language/features/home/presentation/home_tab.dart';
import 'package:ai_language/features/home/presentation/widgets/home_nav_bar.dart';
import 'package:ai_language/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _view = Size(375, 812);
const _cellW = 75.0;
const _barTop = 812 - HomeNavBar.height;
const _rowY = _barTop + 46;

double _cellX(HomeTab t) => (t.index + 0.5) * _cellW;

class _Harness {
  final current = ValueNotifier(HomeTab.home);
  final picks = <HomeTab>[];
  final boundary = GlobalKey();

  Widget build({bool motion = true}) => MaterialApp(
        theme: ThemeData(extensions: const [AppColors.light]),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: MotionScope(
          enabled: motion,
          child: RepaintBoundary(
            key: boundary,
            child: Scaffold(
              backgroundColor: AppColors.light.background,
              body: const SizedBox.expand(),
              bottomNavigationBar: ValueListenableBuilder(
                valueListenable: current,
                builder: (context, tab, _) => HomeNavBar(
                  current: tab,
                  onSelect: (t) {
                    picks.add(t);
                    current.value = t;
                  },
                ),
              ),
            ),
          ),
        ),
      );
}

Future<_Harness> _pump(WidgetTester tester, {bool motion = true}) async {
  tester.view.physicalSize = _view;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final h = _Harness();
  await tester.pumpWidget(h.build(motion: motion));
  await tester.pumpAndSettle();
  return h;
}

double _bubbleX(WidgetTester tester) => tester.getCenter(find.byKey(HomeNavBar.bubbleKey)).dx;

/// Drawn width of a tab's icon, transforms included.
double _iconW(WidgetTester tester, HomeTab t) {
  final f = find.byKey(HomeNavBar.iconKey(t));
  return tester.getBottomRight(f).dx - tester.getTopLeft(f).dx;
}

void main() {
  testWidgets('tapping a tab springs the circle from the old tab to the new one', (tester) async {
    final h = await _pump(tester);
    expect(_bubbleX(tester), closeTo(_cellX(HomeTab.home), 0.5));

    await tester.tapAt(Offset(_cellX(HomeTab.vocabulary), _rowY));
    expect(h.picks, [HomeTab.vocabulary]);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final mid = _bubbleX(tester);
    expect(mid, lessThan(_cellX(HomeTab.home) - 10), reason: 'the circle left the old tab');
    expect(mid, greaterThan(_cellX(HomeTab.vocabulary) + 10), reason: 'and is still on its way');

    await tester.pumpAndSettle();
    expect(_bubbleX(tester), closeTo(_cellX(HomeTab.vocabulary), 0.5));
    // The new tab's icon rose into the circle.
    final icon = tester.getCenter(find.byKey(HomeNavBar.iconKey(HomeTab.vocabulary)));
    expect(icon.dy, closeTo(tester.getCenter(find.byKey(HomeNavBar.bubbleKey)).dy, 0.5));
  });

  testWidgets('icons swell like the Dock under the mouse, most at the pointer', (tester) async {
    await _pump(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 10));
    addTearDown(mouse.removePointer);

    await mouse.moveTo(Offset(_cellX(HomeTab.grammar), _rowY));
    await tester.pumpAndSettle();
    final at = _iconW(tester, HomeTab.grammar);
    final next = _iconW(tester, HomeTab.vocabulary);
    final far = _iconW(tester, HomeTab.progress);
    expect(at, greaterThan(26 * 1.3));
    expect(next, inExclusiveRange(26.5, at));
    expect(far, closeTo(26, 0.01));

    await mouse.moveTo(const Offset(200, 300));
    await tester.pumpAndSettle();
    expect(_iconW(tester, HomeTab.grammar), closeTo(26, 0.01), reason: 'settles back when the mouse leaves');
  });

  testWidgets('a finger sliding along the bar picks the tab it lifts off, or none if it leaves', (tester) async {
    final h = await _pump(tester);

    final finger = await tester.startGesture(Offset(_cellX(HomeTab.home), _rowY));
    await tester.pump(const Duration(milliseconds: 50));
    await finger.moveTo(Offset(_cellX(HomeTab.conversation), _rowY));
    await tester.pump(const Duration(milliseconds: 50));
    await finger.moveTo(Offset(_cellX(HomeTab.progress), _rowY));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_iconW(tester, HomeTab.progress), greaterThan(26 * 1.2), reason: 'the swell follows the finger');
    expect(h.picks, isEmpty, reason: 'nothing is picked until the finger lifts');
    await finger.up();
    expect(h.picks, [HomeTab.progress]);
    await tester.pumpAndSettle();
    expect(_bubbleX(tester), closeTo(_cellX(HomeTab.progress), 0.5));

    final away = await tester.startGesture(Offset(_cellX(HomeTab.vocabulary), _rowY));
    await tester.pump(const Duration(milliseconds: 50));
    await away.moveTo(Offset(_cellX(HomeTab.vocabulary), _barTop - 120));
    await away.up();
    await tester.pumpAndSettle();
    expect(h.picks, [HomeTab.progress], reason: 'sliding off the bar cancels');
  });

  testWidgets('keyboard users can move between tabs', (tester) async {
    final h = await _pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(h.picks, [HomeTab.vocabulary]);
  });

  testWidgets('with motion turned off the circle jumps and icons do not swell', (tester) async {
    final h = await _pump(tester, motion: false);
    await tester.tapAt(Offset(_cellX(HomeTab.progress), _rowY));
    await tester.pump();
    expect(h.picks, [HomeTab.progress]);
    expect(_bubbleX(tester), closeTo(_cellX(HomeTab.progress), 0.5));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset(_cellX(HomeTab.grammar), _rowY));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(Offset(_cellX(HomeTab.grammar) + 1, _rowY));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_iconW(tester, HomeTab.grammar), closeTo(26, 0.01));
  });

  testWidgets('frames for a visual check (set NAV_FRAMES to a folder to save them)', (tester) async {
    final dumpDir = Platform.environment['NAV_FRAMES'];
    final h = await _pump(tester);
    final frames = <(String, ui.Image)>[];
    Future<void> grab(String name) async {
      if (dumpDir == null) return;
      final box = h.boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      frames.add((name, (await tester.runAsync(() => box.toImage()))!));
    }

    await grab('nav_0_rest');
    await tester.tapAt(Offset(_cellX(HomeTab.vocabulary), _rowY));
    await tester.pump();
    for (final ms in [40, 40, 40, 80]) {
      await tester.pump(Duration(milliseconds: ms));
      await grab('nav_1_slide_${tester.binding.clock.now().millisecondsSinceEpoch % 100000}');
    }
    await tester.pumpAndSettle();
    await grab('nav_2_vocabulary');

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 10));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(Offset(_cellX(HomeTab.grammar) + 20, _rowY));
    await tester.pumpAndSettle();
    await grab('nav_3_hover');
    expect(h.picks, [HomeTab.vocabulary]);

    if (dumpDir == null) return;
    for (final (name, image) in frames) {
      final png = await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.png));
      File('$dumpDir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    }
  });
}
