import 'package:ai_language/core/motion/star_launch.dart';
import 'package:ai_language/core/widgets/icon_star.dart';
import 'package:ai_language/features/flashcards/presentation/screens/flashcards_screen.dart';
import 'package:ai_language/features/home/presentation/home_tab.dart';
import 'package:ai_language/features/home/presentation/learning_feature.dart';
import 'package:ai_language/features/home/presentation/widgets/home_nav_bar.dart';
import 'package:ai_language/features/home/presentation/widgets/orbit_stage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_harness.dart';

// 375×812: the body above the bar is 375×744, so the star blooms from its
// centre, and the big star's radius is 0.22 × 375.
const _bodyCenter = Offset(187.5, 372);
const _bigRadius = 82.5;
const _cellW = 75.0;
const _barRow = 812 - HomeNavBar.height + 46;

double _cellX(HomeTab t) => (t.index + 0.5) * _cellW;

/// One more frame after an animation's last moment, so it completes.
const _frame = Duration(milliseconds: 16);

Finder get _flying => find.descendant(of: find.byType(StarLaunchLayer), matching: find.byType(IconStar));

void main() {
  testWidgets('TC-06 a tab star lifts, twinkles, then blooms into its tab while the bar follows at 1000 ms', (
    tester,
  ) async {
    final app = await HomeApp.pump(tester);
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
      m,
    ) async {
      final data = (m! as Map)['data'] as Map;
      if (data['message'] case final String text) said.add(text);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(SystemChannels.accessibility, null),
    );

    await app.grab('launch_0000_home');
    await tester.tapAt(app.starCenter(LearningFeature.vocabulary));
    await tester.pump();
    expect(app.location, '/learn/vocabulary', reason: 'the router moves right away');
    expect(app.star(LearningFeature.vocabulary), findsNothing, reason: 'the orbit star leaves its place');
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.lift);

    await tester.pump(ms(200));
    await app.grab('launch_0200_lift');
    await tester.pump(ms(200));
    await app.grab('launch_0400_center');
    expect(tester.getCenter(_flying), within(distance: 2, from: _bodyCenter));
    expect(tester.widget<IconStar>(_flying).radius, closeTo(_bigRadius, 2));
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.twinkle);

    await tester.pump(ms(150));
    await app.grab('launch_0550_twinkle');
    expect(tester.widget<IconStar>(_flying).radius, closeTo(1.12 * _bigRadius, 3));

    await tester.pump(ms(449));
    expect(app.bubbleX, closeTo(_cellX(HomeTab.home), 1), reason: 'the bar waits for the bloom');

    await tester.pump(ms(201));
    await app.grab('launch_1200_bloom');
    await tester.pump(ms(200));
    expect((app.bubbleX - _cellX(HomeTab.vocabulary)).abs(), lessThanOrEqualTo(3));

    await tester.pump(ms(100));
    final blooming = await app.grab('launch_1500_bloom');
    expect(blooming.at(_bodyCenter), isColor(tabPageColor), reason: 'the tab shows inside the star');
    expect(blooming.at(const Offset(4, 4)), isNot(isColor(tabPageColor)), reason: 'Home still shows around it');

    await tester.pump(ms(500));
    await app.grab('launch_2000_bloom');
    await tester.pump(ms(400));
    await tester.pump(_frame);
    final done = await app.grab('launch_2400_done');
    expect(done.at(const Offset(4, 4)), isColor(tabPageColor));
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.idle);
    expect(find.byType(StarLaunchLayer), findsNothing);
    expect(said, ['Từ vựng'], reason: 'screen readers hear which section opened');
    await app.dumpFrames();
  });

  testWidgets('TC-07 taps, star taps and Enter during the launch do nothing', (tester) async {
    final app = await HomeApp.pump(tester);
    final grammarStar = app.starCenter(LearningFeature.grammar);
    await tester.tapAt(app.starCenter(LearningFeature.vocabulary));
    await tester.pump();
    await tester.pump(ms(500));

    await tester.tapAt(Offset(_cellX(HomeTab.grammar), _barRow));
    await tester.tapAt(grammarStar);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(app.location, '/learn/vocabulary');

    for (var i = 0; i < 25; i++) {
      await tester.pump(ms(100));
    }
    expect(app.location, '/learn/vocabulary');
    expect(app.bubbleX, closeTo(_cellX(HomeTab.vocabulary), 0.5));
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.idle);
  });

  testWidgets('TC-08 the flashcard star opens its page over the bar, and closing it brings Home back', (tester) async {
    final app = await HomeApp.pump(tester);
    final from = app.starCenter(LearningFeature.flashcards);
    await tester.tapAt(from);
    await tester.pump();
    expect(app.location, '/home/flashcards');

    await tester.pump(ms(400));
    final lifted = await app.grab('flashcards_0400');
    expect(lifted.at(_bodyCenter + const Offset(0, -0.75 * _bigRadius)), isColor(const Color(0xFF6FCDA8)));

    await tester.pump(ms(1100));
    await app.grab('flashcards_1500');
    await tester.pump(ms(900));
    await tester.pump(_frame);
    expect(find.byType(FlashcardsScreen), findsOneWidget);
    expect(find.byType(StarLaunchLayer), findsNothing);
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.idle);
    await app.grab('flashcards_2400');

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pump();
    await tester.pump(ms(600));
    await app.grab('flashcards_back_0600');
    expect(app.star(LearningFeature.flashcards), findsNothing, reason: 'the star is still flying home');
    await tester.pump(ms(700));
    expect(app.location, '/home');
    expect(
      app.starCenter(LearningFeature.flashcards),
      within(distance: 1, from: from),
      reason: 'it lands back on its own spot',
    );
    for (final f in OrbitStage.order) {
      expect(tester.widget<IconStar>(app.star(f)).alpha, greaterThanOrEqualTo(0.75));
    }
    final home = await app.grab('flashcards_back_done');
    expect(home.at(const Offset(4, 4)), isColor(const Color(0xFFECE6FF)), reason: 'no dimming left');
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.idle);
    await app.dumpFrames();
  });

  testWidgets('a second tab switch mid-launch shows the new tab at once', (tester) async {
    final app = await HomeApp.pump(tester);
    await tester.tapAt(app.starCenter(LearningFeature.grammar));
    await tester.pump();
    await tester.pump(ms(500));
    // Like the browser's back button: the router moves without a tap.
    app.router.go('/learn/progress');
    await tester.pump();
    await tester.pump();
    expect(find.byType(StarLaunchLayer), findsNothing);
    expect(StarLauncher.instance.phase.value, StarLaunchPhase.idle);
    final shown = await app.grab('interrupted');
    expect(shown.at(const Offset(4, 4)), isColor(tabPageColor));
  });
}
