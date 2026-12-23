import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ai_language/app/routes.dart';
import 'package:ai_language/core/di/core_providers.dart';
import 'package:ai_language/core/motion/fade_through_stack.dart';
import 'package:ai_language/core/motion/motion_scope.dart';
import 'package:ai_language/core/motion/pointer_tracker.dart';
import 'package:ai_language/core/motion/star_page.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/core/theme/app_colors.dart';
import 'package:ai_language/core/widgets/icon_star.dart';
import 'package:ai_language/features/activity/domain/entities/activity.dart';
import 'package:ai_language/features/activity/presentation/activity_providers.dart';
import 'package:ai_language/features/flashcards/presentation/screens/flashcards_screen.dart';
import 'package:ai_language/features/home/presentation/home_screen.dart';
import 'package:ai_language/features/home/presentation/home_shell.dart';
import 'package:ai_language/features/home/presentation/home_tab.dart';
import 'package:ai_language/features/home/presentation/learning_feature.dart';
import 'package:ai_language/features/home/presentation/widgets/home_nav_bar.dart';
import 'package:ai_language/features/home/presentation/widgets/orbit_stage.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:ai_language/features/profile/presentation/profile_providers.dart';
import 'package:ai_language/features/words/presentation/saved_words_providers.dart';
import 'package:ai_language/l10n/l10n.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Background of the stand-in tab pages, for pixel checks.
const tabPageColor = Color(0xFFDDF7EC);

const profileFixture = UserProfile(uid: 'u1', email: 'minh@example.com', displayName: 'Minh');

/// Home inside the real shell pieces (HomeShell, FadeThroughStack, StarPage),
/// with plain colored pages for the other tabs.
class HomeApp {
  HomeApp._(this.tester, this.router, this.boundary);

  final WidgetTester tester;
  final GoRouter router;
  final GlobalKey boundary;
  final frames = <String, ui.Image>{};

  String get location => router.state.uri.path;

  static Future<HomeApp> pump(
    WidgetTester tester, {
    Size size = const Size(375, 812),
    bool motion = true,
    bool dark = false,
    Stream<UserProfile?>? profile,
    ActivitySummary activity = ActivitySummary.none,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final root = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: root,
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.conversation,
          pageBuilder: (c, s) => StarPage(key: s.pageKey, child: const ColoredBox(color: tabPageColor)),
        ),
        StatefulShellRoute(
          builder: (context, state, shell) => HomeShell(shell: shell),
          navigatorContainerBuilder: (context, shell, children) =>
              FadeThroughStack(index: shell.currentIndex, children: children),
          branches: [
            for (final tab in HomeTab.values)
              StatefulShellBranch(
                routes: [
                  if (tab == HomeTab.home)
                    GoRoute(
                      path: AppRoutes.home,
                      pageBuilder: (c, s) => NoTransitionPage(key: s.pageKey, child: const HomeScreen()),
                      routes: [
                        GoRoute(
                          path: 'flashcards',
                          parentNavigatorKey: root,
                          pageBuilder: (c, s) => StarPage(key: s.pageKey, child: const FlashcardsScreen()),
                        ),
                      ],
                    )
                  else
                    GoRoute(
                      path: tab.location,
                      pageBuilder: (c, s) => NoTransitionPage(
                        key: s.pageKey,
                        child: const ColoredBox(color: tabPageColor, child: SizedBox.expand()),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    final boundary = GlobalKey();
    final colors = dark ? AppColors.dark : AppColors.light;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentProfileProvider.overrideWith((ref) => profile ?? Stream.value(profileFixture)),
        activitySummaryProvider.overrideWith((ref) => activity),
        savedWordsProvider.overrideWith((ref) => const Ok([])),
      ],
      child: RepaintBoundary(
        key: boundary,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: colors.background,
            extensions: [colors],
          ),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          routerConfig: router,
          builder: (context, child) => MotionScope(enabled: motion, child: PointerTrackerScope(child: child!)),
        ),
      ),
    ));
    await tester.pump();
    return HomeApp._(tester, router, boundary);
  }

  /// The drawn star of [f] on the orbit (absent while it is launched).
  Finder star(LearningFeature f) =>
      find.descendant(of: find.byKey(OrbitStage.starKey(f)), matching: find.byType(IconStar));

  Offset starCenter(LearningFeature f) => tester.getCenter(star(f));

  double starRadius(LearningFeature f) => tester.widget<IconStar>(star(f)).radius;

  Map<LearningFeature, Offset> starCenters() => {for (final f in OrbitStage.order) f: starCenter(f)};

  double get bubbleX => tester.getCenter(find.byKey(HomeNavBar.bubbleKey)).dx;

  /// Takes a picture of the whole app, kept under [name] for [dumpFrames].
  Future<Pixels> grab(String name) async {
    final box = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = (await tester.runAsync(() => box.toImage()))!;
    frames[name] = image;
    final bytes = (await tester.runAsync(() => image.toByteData()))!;
    return Pixels(bytes, image.width);
  }

  /// Saves the grabbed frames as PNGs when SPACE_FRAMES names a folder.
  Future<void> dumpFrames() async {
    final dir = Platform.environment['SPACE_FRAMES'];
    if (dir == null) return;
    for (final MapEntry(:key, :value) in frames.entries) {
      final png = await tester.runAsync(() => value.toByteData(format: ui.ImageByteFormat.png));
      File('$dir/$key.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    }
  }
}

class Pixels {
  Pixels(this.data, this.width);

  final ByteData data;
  final int width;

  Color at(Offset p) {
    final i = (p.dy.toInt() * width + p.dx.toInt()) * 4;
    return Color.fromARGB(data.getUint8(i + 3), data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2));
  }
}

/// Matches a color within [tolerance] per channel.
Matcher isColor(Color expected, {int tolerance = 3}) => predicate<Color>((c) {
      int ch(double v) => (v * 255).round();
      return (ch(c.r) - ch(expected.r)).abs() <= tolerance &&
          (ch(c.g) - ch(expected.g)).abs() <= tolerance &&
          (ch(c.b) - ch(expected.b)).abs() <= tolerance;
    }, 'within $tolerance of $expected');

Duration ms(int n) => Duration(milliseconds: n);
