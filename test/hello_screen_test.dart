import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ai_language/core/motion/motion_scope.dart';
import 'package:ai_language/core/motion/pointer_tracker.dart';
import 'package:ai_language/core/theme/app_colors.dart';
import 'package:ai_language/core/widgets/page_shell.dart';
import 'package:ai_language/core/widgets/sparkle.dart';
import 'package:ai_language/core/widgets/uni.dart';
import 'package:ai_language/features/auth/presentation/screens/hello_screen.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:ai_language/features/profile/presentation/profile_providers.dart';
import 'package:ai_language/l10n/l10n.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _profile = UserProfile(uid: 'u1', email: 'minh@example.com', displayName: 'Minh');

Future<GlobalKey> _pumpHello(WidgetTester tester, {bool firstTime = false, bool motion = true}) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final boundary = GlobalKey();
  final router = GoRouter(initialLocation: '/hello', routes: [
    GoRoute(path: '/hello', builder: (_, _) => HelloScreen(firstTime: firstTime)),
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [currentProfileProvider.overrideWith((ref) => Stream.value(_profile))],
    child: RepaintBoundary(
      key: boundary,
      child: MaterialApp.router(
        theme: ThemeData(extensions: const [AppColors.light]),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        routerConfig: router,
        builder: (context, child) => MotionScope(enabled: motion, child: PointerTrackerScope(child: child!)),
      ),
    ),
  ));
  await tester.pump();
  return boundary;
}

double _sayOpacity(WidgetTester tester, String text) => tester
    .widget<Opacity>(find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first)
    .opacity;

double _wink(WidgetTester tester) => tester.widget<Uni>(find.byType(Uni)).wink;

void main() {
  testWidgets('Uni pops in, winks, says hello by name, then Home opens', (tester) async {
    final boundary = await _pumpHello(tester);
    const hello = 'Chào mừng trở lại, Minh!';
    final frames = <String, ui.Image>{};
    Future<void> grab(String name) async {
      if (Platform.environment['HELLO_FRAMES'] == null) return;
      final box = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      frames[name] = (await tester.runAsync(() => box.toImage()))!;
    }

    await tester.pump(const Duration(milliseconds: 300));
    await grab('hello_0300_pop');
    expect(_wink(tester), 0, reason: 'eyes open while popping in');
    expect(_sayOpacity(tester, hello), 0, reason: 'the hello waits for the wink');

    await tester.pump(const Duration(milliseconds: 800));
    await grab('hello_1100_wink');
    expect(_wink(tester), closeTo(1, 0.01), reason: 'Uni winks');

    await tester.pump(const Duration(milliseconds: 900));
    await grab('hello_2000_hello');
    expect(_wink(tester), 0, reason: 'and opens the eye again');
    expect(_sayOpacity(tester, hello), 1);
    expect(find.text('HOME'), findsNothing, reason: 'there is time to see it all');

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('HOME'), findsOneWidget);

    final dumpDir = Platform.environment['HELLO_FRAMES'];
    if (dumpDir != null) {
      for (final MapEntry(:key, :value) in frames.entries) {
        final png = await tester.runAsync(() => value.toByteData(format: ui.ImageByteFormat.png));
        File('$dumpDir/$key.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      }
    }
  });

  testWidgets('a new account gets a first hello, and a tap skips ahead', (tester) async {
    await _pumpHello(tester, firstTime: true);
    expect(find.text('Chào Minh, mình là Uni!'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tapAt(const Offset(187, 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('with motion off it is a still greeting, then Home', (tester) async {
    await _pumpHello(tester, motion: false);
    expect(_wink(tester), 1);
    expect(_sayOpacity(tester, 'Chào mừng trở lại, Minh!'), 1);
    await tester.pump(HelloScreen.stillLength);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('the sky stars circle the page\'s SkyCenter, and keep still with motion off', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final boundary = GlobalKey();
    final anchorAt = ValueNotifier(const Offset(60, 150));
    final motion = ValueNotifier(true);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [AppColors.dark]),
      home: ValueListenableBuilder(
        valueListenable: motion,
        builder: (context, on, _) => MotionScope(
          enabled: on,
          child: RepaintBoundary(
            key: boundary,
            child: ValueListenableBuilder(
              valueListenable: anchorAt,
              builder: (context, at, _) => PageShell(
                dreamy: true,
                scrollable: false,
                child: Stack(children: [
                  Positioned(left: at.dx, top: at.dy, child: const SkyCenter(child: SizedBox.square(dimension: 10))),
                ]),
              ),
            ),
          ),
        ),
      ),
    ));

    Future<ByteData> grab() async {
      final box = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = (await tester.runAsync(() => box.toImage()))!;
      return (await tester.runAsync(() => image.toByteData()))!;
    }

    int diff(ByteData a, ByteData b) {
      var n = 0;
      for (var i = 0; i < a.lengthInBytes; i += 4) {
        if (a.getUint32(i) != b.getUint32(i)) n++;
      }
      return n;
    }

    await tester.pump();
    final first = await grab();
    await tester.pump(const Duration(seconds: 2));
    final later = await grab();
    expect(diff(first, later), greaterThan(150), reason: 'the stars travel along their orbits');

    anchorAt.value = const Offset(280, 560);
    await tester.pump();
    final moved = await grab();
    expect(diff(later, moved), greaterThan(150), reason: 'the orbits follow the anchor');

    motion.value = false;
    await tester.pump();
    final still = await grab();
    await tester.pump(const Duration(seconds: 2));
    expect(diff(still, await grab()), 0, reason: 'no motion when motion is turned off');
    expect(find.byType(DreamySky), findsOneWidget);
  });
}
