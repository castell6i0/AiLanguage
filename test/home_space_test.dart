import 'dart:async';
import 'dart:math' as math;

import 'package:ai_language/app/routes.dart';
import 'package:ai_language/core/motion/star_launch.dart';
import 'package:ai_language/core/widgets/uni.dart';
import 'package:ai_language/features/activity/domain/entities/activity.dart';
import 'package:ai_language/features/home/presentation/home_tab.dart';
import 'package:ai_language/features/home/presentation/learning_feature.dart';
import 'package:ai_language/features/home/presentation/widgets/home_nav_bar.dart';
import 'package:ai_language/features/home/presentation/widgets/orbit_stage.dart';
import 'package:ai_language/features/home/presentation/widgets/streak_pill.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:ai_language/features/settings/presentation/widgets/appearance_buttons.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'home_harness.dart';

const _vocab = LearningFeature.vocabulary;
const _tilt = -0.2;

/// Stage numbers from the spec's table (section 2.2), stage top at 60.
typedef _Layout = ({Size view, double w, double rx, double ry, double cy, double uni});

const _layouts = <_Layout>[
  (view: Size(375, 812), w: 375, rx: 131.5, ry: 105.2, cy: 301, uni: 150),
  (view: Size(320, 568), w: 320, rx: 104, ry: 83.2, cy: 189, uni: 96),
  (view: Size(1440, 900), w: 480, rx: 184, ry: 147.2, cy: 341, uni: 184),
  (view: Size(812, 375), w: 480, rx: 184, ry: 40, cy: 100, uni: 88),
];

/// Where the star at angle [a] sits on a freshly opened Home.
Offset _expectedStar(_Layout l, double a) {
  final x = l.rx * math.cos(a), y = l.ry * math.sin(a);
  return Offset(
    l.view.width / 2 + x * math.cos(_tilt) - y * math.sin(_tilt),
    60 + l.cy + x * math.sin(_tilt) + y * math.cos(_tilt),
  );
}

Future<void> _finishLaunch(WidgetTester tester) async {
  for (var i = 0; i < 26; i++) {
    await tester.pump(ms(100));
  }
}

/// A star's twinkle repeats every 4 s, so sizes compared 4 s apart differ
/// only by the swell.
const _twinkle = Duration(seconds: 4);

bool _focusIn(Finder f) {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused != null &&
      find
          .descendant(of: f, matching: find.byElementPredicate((e) => e == focused), matchRoot: true)
          .evaluate()
          .isNotEmpty;
}

/// The stars sit where they were, give or take rounding.
Matcher _samePlaces(Map<LearningFeature, Offset> places) => predicate<Map<LearningFeature, Offset>>(
  (m) => places.entries.every((e) => (m[e.key]! - e.value).distance < 0.01),
  'stars at $places',
);

/// The visible pill of a star's label.
Rect _labelPill(WidgetTester tester, LearningFeature f) => tester.getRect(
  find.descendant(of: find.byKey(ValueKey('home-star-label-${f.name}')), matching: find.byType(Container)).first,
);

void main() {
  testWidgets('TC-01 Uni floats in the middle with five labelled stars around', (tester) async {
    final app = await HomeApp.pump(tester);
    expect(tester.getCenter(find.byKey(OrbitStage.uniKey)).dx, closeTo(187.5, 1));
    expect(tester.getSize(find.byKey(OrbitStage.uniKey)).width, closeTo(150, 2));
    for (final f in OrbitStage.order) {
      expect(find.byKey(OrbitStage.starKey(f)), findsOneWidget);
    }
    for (final label in ['Từ vựng', 'Flashcard', 'Ngữ pháp', 'Trò chuyện', 'Tiến độ']) {
      expect(find.descendant(of: find.byType(OrbitStage), matching: find.text(label)), findsOneWidget);
    }
    await app.grab('home_light_375');
    await app.dumpFrames();
  });

  testWidgets('TC-02 every star is at least 48×48 to tap, all the way round', (tester) async {
    await HomeApp.pump(tester);
    for (var i = 0; i < 8; i++) {
      for (final f in OrbitStage.order) {
        final size = tester.getSize(find.byKey(OrbitStage.starKey(f)));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
      await tester.pump(const Duration(seconds: 5));
    }
  });

  testWidgets('TC-03 the orbit turns once every 40 s', (tester) async {
    final app = await HomeApp.pump(tester);
    final start = app.starCenter(_vocab);
    await tester.pump(const Duration(seconds: 5));
    expect((app.starCenter(_vocab) - start).distance, greaterThanOrEqualTo(20));
    await tester.pump(const Duration(seconds: 35));
    expect(app.starCenter(_vocab), within(distance: 1, from: start));
  });

  testWidgets('TC-04 the mouse stops the orbit and swells the star; leaving lets it run again', (tester) async {
    final app = await HomeApp.pump(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(5, 5));
    addTearDown(mouse.removePointer);

    final before = app.starRadius(_vocab);
    await mouse.moveTo(app.starCenter(_vocab));
    await tester.pump(ms(200));
    final held = app.starCenters();
    await tester.pump(_twinkle - ms(200));
    expect(app.starRadius(_vocab) / before, closeTo(1.2, 0.01));
    expect(app.starCenters(), _samePlaces(held), reason: 'the whole orbit holds still');

    await mouse.moveTo(const Offset(5, 400));
    await tester.pump(ms(600));
    await tester.pump(const Duration(seconds: 1));
    expect(app.starCenters(), isNot(_samePlaces(held)));
  });

  testWidgets('TC-05 holding a star swells it; sliding away before letting go opens nothing', (tester) async {
    final app = await HomeApp.pump(tester);
    final before = app.starRadius(_vocab);
    final finger = await tester.startGesture(app.starCenter(_vocab));
    await tester.pump(ms(150));
    final held = app.starCenters();
    await tester.pump(_twinkle - ms(150));
    expect(app.starRadius(_vocab) / before, closeTo(1.2, 0.01));
    expect(app.starCenters(), _samePlaces(held));

    await finger.moveBy(const Offset(0, 50));
    await tester.pump();
    await finger.up();
    await tester.pump(ms(300));
    expect(app.location, '/home');
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.idle);
  });

  testWidgets('TC-09 back on Home after a launch: all stars, no dimming, calm Uni, orbit running', (tester) async {
    final app = await HomeApp.pump(tester);
    await tester.tapAt(app.starCenter(_vocab));
    await tester.pump();
    await _finishLaunch(tester);
    expect(app.location, '/learn/vocabulary');

    await tester.tapAt(Offset(HomeTab.home.index * 75 + 37.5, 812 - HomeNavBar.height + 46));
    await tester.pump();
    await tester.pump(ms(400));
    expect(app.location, '/home');
    for (final f in OrbitStage.order) {
      expect(app.star(f), findsOneWidget);
    }
    expect(find.byType(StarLaunchLayer), findsNothing);
    expect(tester.widget<Uni>(find.byKey(OrbitStage.uniKey)).face, UniFace.neutral);
    final back = app.starCenters();
    // The orbit picks up 600 ms after Home shows; its ticker counts from the
    // next frame.
    await tester.pump(ms(1200));
    await tester.pump(ms(500));
    expect(app.starCenters(), isNot(_samePlaces(back)), reason: 'the orbit runs again');
  });

  testWidgets('TC-10 with motion off nothing moves and a star switches tabs at once', (tester) async {
    final app = await HomeApp.pump(tester, motion: false);
    final still = app.starCenters();
    await tester.pump(const Duration(seconds: 10));
    expect(app.starCenters(), _samePlaces(still));
    await tester.pumpAndSettle();

    await tester.tapAt(app.starCenter(_vocab));
    await tester.pump();
    expect(app.location, '/learn/vocabulary');
    expect(app.bubbleX, closeTo(37.5, 0.5));
    expect(find.byType(StarLaunchLayer), findsNothing);
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.idle);
  });

  testWidgets('TC-11 Tab walks the top row, then the stars in orbit order, then the bar', (tester) async {
    final app = await HomeApp.pump(tester);
    final stops = [
      find.byTooltip('Mở hồ sơ'),
      find.byKey(StreakPill.pillKey),
      find.byType(ThemeToggleButton),
      find.byTooltip('Mở cài đặt'),
      for (final f in OrbitStage.order) find.byKey(OrbitStage.starKey(f)),
      find.byType(HomeNavBar),
    ];
    for (final (i, stop) in stops.indexed) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIn(stop), isTrue, reason: 'stop $i');
    }

    // Back to Grammar: it stops the orbit and wears a focus ring.
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
    }
    expect(_focusIn(find.byKey(OrbitStage.starKey(LearningFeature.grammar))), isTrue);
    await tester.pump(ms(200));
    expect(find.byKey(OrbitStage.ringKey(LearningFeature.grammar)), findsOneWidget);
    final held = app.starCenters();
    await tester.pump(const Duration(seconds: 1));
    expect(app.starCenters(), _samePlaces(held));

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(app.location, '/learn/grammar');
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.lift);
    await _finishLaunch(tester);
  });

  testWidgets('TC-12 screen readers get five named buttons in order, a group label, and the streak', (tester) async {
    final semantics = tester.ensureSemantics();
    await HomeApp.pump(tester);
    const names = [
      ('Từ vựng', 'Học từ theo chủ đề'),
      ('Flashcard', 'Ôn lại từ đã học'),
      ('Ngữ pháp', 'Trắc nghiệm vui'),
      ('Nói chuyện với AI', 'Luyện nói theo lượt'),
      ('Tiến độ', 'Xem bạn tiến bộ'),
    ];
    for (final (i, f) in OrbitStage.order.indexed) {
      final node = tester.getSemantics(find.byKey(OrbitStage.starKey(f)));
      expect(node, isSemantics(label: names[i].$1, hint: names[i].$2, isButton: true, hasTapAction: true));
      expect((node.sortKey! as OrdinalSortKey).order, i.toDouble());
    }
    expect(
      tester.getSemantics(find.byKey(OrbitStage.uniKey)).label,
      'Chọn phần muốn học',
      reason: 'Uni has no node of its own, the group does',
    );
    expect(
      tester.getSemantics(find.byKey(StreakPill.pillKey)),
      isSemantics(label: 'Chưa có chuỗi ngày. Mục tiêu hôm nay: 0/10 hoạt động', hint: 'Xem tiến độ', isButton: true),
    );
    semantics.dispose();
  });

  for (final dark in [false, true]) {
    testWidgets('TC-13 sky and star colors (${dark ? 'dark' : 'light'})', (tester) async {
      final app = await HomeApp.pump(tester, dark: dark);
      final shot = await app.grab(dark ? 'home_dark_375' : 'home_light_375_open');
      expect(shot.at(const Offset(4, 4)), isColor(Color(dark ? 0xFF100B20 : 0xFFECE6FF)));
      final tip = app.starCenter(_vocab) + Offset(0, -0.75 * app.starRadius(_vocab));
      expect(shot.at(tip), isColor(Color(dark ? 0xFFCDBBFF : 0xFFB9A2FF), tolerance: 6));
      await app.dumpFrames();
    });
  }

  testWidgets('TC-14 the streak pill sits in the top row and opens Progress without a star', (tester) async {
    final app = await HomeApp.pump(tester);
    final pill = find.byKey(StreakPill.pillKey);
    expect(tester.getSize(pill).height, closeTo(40, 1));
    expect(tester.getCenter(pill).dy, closeTo(12 + 24, 1));
    expect(find.text('0 ngày'), findsOneWidget);
    expect(find.text('0/10'), findsOneWidget);

    await tester.tap(pill);
    await tester.pump();
    expect(app.location, '/learn/progress');
    expect(find.byType(StarLaunchLayer), findsNothing);
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.idle);
    await tester.pump(ms(400));
  });

  testWidgets('TC-14 the pill shows the real streak and today\'s activities', (tester) async {
    await HomeApp.pump(tester, activity: const ActivitySummary(streak: 4, doneToday: 3));
    expect(find.text('4 ngày'), findsOneWidget);
    expect(find.text('3/10'), findsOneWidget);
  });

  testWidgets('TC-14 the pill never cuts its text, whatever the width and text size', (tester) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final (width, scale) in [(412.0, 1.0), (375.0, 1.0), (360.0, 1.6), (320.0, 1.6)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await HomeApp.pump(tester, size: Size(width, 812), activity: const ActivitySummary(streak: 365, doneToday: 50));
      final texts = find.descendant(of: find.byKey(StreakPill.pillKey), matching: find.byType(RichText));
      expect(texts, findsAtLeast(1));
      for (final t in tester.renderObjectList<RenderParagraph>(texts)) {
        expect(t.didExceedMaxLines, isFalse, reason: '${t.text.toPlainText()} at $width, text $scale');
      }
      expect(tester.takeException(), isNull);
      final next = tester.getRect(find.byType(ThemeToggleButton));
      expect(tester.getRect(find.byKey(StreakPill.pillKey)).right, lessThan(next.left));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('TC-14 on a 320 px screen the pill keeps only the flame and the days', (tester) async {
    await HomeApp.pump(tester, size: const Size(320, 568));
    expect(find.text('0 ngày'), findsOneWidget);
    expect(find.text('0/10'), findsNothing);
  });

  for (final layout in _layouts) {
    testWidgets('TC-17 layout at ${layout.view.width.toInt()}×${layout.view.height.toInt()}', (tester) async {
      final app = await HomeApp.pump(tester, size: layout.view);
      expect(tester.getSize(find.byType(OrbitStage)).width, closeTo(layout.w, 0.5));
      final uni = find.byKey(OrbitStage.uniKey);
      expect(tester.getSize(uni).width, closeTo(layout.uni, 2));
      expect(tester.getCenter(uni), within(distance: 2, from: Offset(layout.view.width / 2, 60 + layout.cy)));
      // Vocabulary starts in front (90°), Progress four stars on (18°).
      expect(app.starCenter(_vocab), within(distance: 2, from: _expectedStar(layout, math.pi / 2)));
      expect(app.starCenter(LearningFeature.progress), within(distance: 2, from: _expectedStar(layout, math.pi / 10)));
      await app.grab('home_${layout.view.width.toInt()}x${layout.view.height.toInt()}');
      await tester.pump(const Duration(seconds: 3));
      await app.dumpFrames();
    });
  }

  testWidgets('TC-18 a star on the far side passes above Uni, its label on top, and opens', (tester) async {
    final app = await HomeApp.pump(tester);
    // Grammar starts at 234° and reaches the far side (270°) after 4 s.
    await tester.pump(const Duration(seconds: 4));
    final radius = app.starRadius(LearningFeature.grammar);
    expect(radius, lessThan(0.82 * OrbitStage.starRadius), reason: 'it is far');
    final star = app.starCenter(LearningFeature.grammar);
    final uni = tester.getRect(find.byKey(OrbitStage.uniKey));
    expect(star.dy + 0.81 * radius, lessThan(uni.center.dy - 0.46 * uni.width), reason: 'clear of Uni, not behind it');
    expect(_labelPill(tester, LearningFeature.grammar).bottom, lessThanOrEqualTo(star.dy - radius), reason: 'label above');
    await app.grab('home_back_star');

    await tester.tapAt(star);
    await tester.pump();
    expect(app.location, '/learn/grammar');
    await _finishLaunch(tester);
    await app.dumpFrames();
  });

  for (final view in const [Size(375, 812), Size(412, 915), Size(360, 640), Size(1440, 900)]) {
    testWidgets('no label touches Uni over a whole lap at ${view.width.toInt()}×${view.height.toInt()}', (tester) async {
      await HomeApp.pump(tester, size: view);
      for (var t = 0; t < 40; t++) {
        final uni = tester.getRect(find.byKey(OrbitStage.uniKey));
        for (final f in OrbitStage.order) {
          final fade = tester
              .widget<AnimatedOpacity>(
                find.descendant(of: find.byKey(ValueKey('home-star-label-${f.name}')), matching: find.byType(AnimatedOpacity)),
              )
              .opacity;
          if (fade < 0.05) continue;
          final pill = _labelPill(tester, f);
          final nearest = Offset(
            uni.center.dx.clamp(pill.left, pill.right),
            uni.center.dy.clamp(pill.top, pill.bottom),
          );
          expect(
            (nearest - uni.center).distance,
            greaterThan(0.46 * uni.width),
            reason: '${f.name} label at ${t}s',
          );
        }
        await tester.pump(const Duration(seconds: 1));
      }
    });
  }

  testWidgets('TC-19 while the profile loads Home works with the defaults', (tester) async {
    final pending = StreamController<UserProfile?>();
    addTearDown(pending.close);
    final app = await HomeApp.pump(tester, profile: pending.stream);
    expect(find.text('0 ngày'), findsOneWidget);
    expect(find.text('0/${UserProfile.defaultDailyGoal}'), findsOneWidget);
    await tester.tapAt(app.starCenter(LearningFeature.conversation));
    await tester.pump();
    expect(app.location, AppRoutes.conversation);
    await _finishLaunch(tester);
  });

  testWidgets('TC-19 a profile error does not stop Home either', (tester) async {
    final app = await HomeApp.pump(tester, profile: Stream.error(Exception('offline')));
    await tester.pump();
    expect(find.text('0 ngày'), findsOneWidget);
    expect(find.text('0/${UserProfile.defaultDailyGoal}'), findsOneWidget);
    await tester.tapAt(app.starCenter(LearningFeature.progress));
    await tester.pump();
    expect(app.location, '/learn/progress');
    await _finishLaunch(tester);
  });
}
