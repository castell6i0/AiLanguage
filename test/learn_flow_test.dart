// Walks the real routes: a talk ends in its review, and a word is learnt from the Vocabulary tab, in local mode.
import 'dart:async';
import 'dart:convert';

import 'package:ai_language/app/app.dart';
import 'package:ai_language/app/router.dart';
import 'package:ai_language/app/routes.dart';
import 'package:ai_language/core/config/backend_mode.dart';
import 'package:ai_language/core/di/core_providers.dart';
import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/core/theme/app_theme.dart';
import 'package:ai_language/core/widgets/app_buttons.dart';
import 'package:ai_language/core/widgets/constellation.dart';
import 'package:ai_language/core/widgets/learn_row.dart';
import 'package:ai_language/core/widgets/speech_bubble.dart';
import 'package:ai_language/core/widgets/uni.dart';
import 'package:ai_language/features/activity/data/local_activity_repository.dart';
import 'package:ai_language/features/activity/domain/entities/activity.dart';
import 'package:ai_language/features/activity/presentation/activity_providers.dart';
import 'package:ai_language/features/auth/domain/entities/app_user.dart';
import 'package:ai_language/features/auth/presentation/auth_providers.dart';
import 'package:ai_language/features/conversation/data/fake_conversation_repository.dart';
import 'package:ai_language/features/conversation/domain/entities/chat_turn.dart';
import 'package:ai_language/features/conversation/domain/entities/conversation_feedback.dart';
import 'package:ai_language/features/conversation/domain/entities/correction.dart';
import 'package:ai_language/features/conversation/domain/entities/scenario.dart';
import 'package:ai_language/features/conversation/domain/services/speech_to_text_service.dart';
import 'package:ai_language/features/conversation/domain/services/text_to_speech_service.dart';
import 'package:ai_language/features/conversation/presentation/conversation_providers.dart';
import 'package:ai_language/features/conversation/presentation/screens/review_screen.dart';
import 'package:ai_language/features/grammar/data/grammar_asset.dart';
import 'package:ai_language/features/grammar/domain/entities/grammar_question.dart';
import 'package:ai_language/features/grammar/domain/entities/quiz_attempt.dart';
import 'package:ai_language/features/grammar/presentation/grammar_providers.dart';
import 'package:ai_language/features/grammar/presentation/screens/grammar_screen.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:ai_language/features/profile/presentation/profile_providers.dart';
import 'package:ai_language/features/vocabulary/presentation/widgets/topic_star.dart';
import 'package:ai_language/features/conversation/presentation/widgets/chat_bubble.dart';
import 'package:ai_language/features/conversation/presentation/widgets/recast_text.dart';
import 'package:ai_language/features/words/domain/entities/word_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Tts implements TextToSpeechService {
  final said = <String>[];

  @override
  Future<void> speak(String text) async => said.add(text);

  @override
  Future<void> stop() async {}
}

class _NoStt implements SpeechToTextService {
  @override
  Future<void> warmUp() async => throw const SpeechFailure(SpeechError.unsupported);

  @override
  Future<void> start() async {}

  @override
  Future<String> stop() async => '';

  @override
  Stream<double> get level => const Stream.empty();

  @override
  Stream<void> get silence => const Stream.empty();
}

class _Ai extends FakeConversationRepository {
  _Ai() : super(delay: Duration.zero);

  var offline = false;

  @override
  Future<Result<ConversationFeedback>> review(Scenario scenario, List<ChatTurn> history) =>
      offline ? Future.value(const Err(NetworkFailure())) : super.review(scenario, history);
}

class _Activity extends LocalActivityRepository {
  _Activity(SharedPreferences prefs) : super(prefs, 'u1');

  var offline = false;

  @override
  Future<Result<Map<DateTime, int>>> dailyCounts(int days) =>
      offline ? Future.value(const Err(NetworkFailure())) : super.dailyCounts(days);
}

class _App {
  _App(this.tester, this.container, this.tts, this.ai, this.activity, this.auth, this.profile);

  final WidgetTester tester;
  final ProviderContainer container;
  final _Tts tts;
  final _Ai ai;
  final _Activity activity;
  final StreamController<AppUser?> auth;
  final StreamController<UserProfile?> profile;

  GoRouter get router => container.read(routerProvider);
  String get location => router.state.uri.path;

  static const user = AppUser(uid: 'u1', email: 'an@example.com');
  static UserProfile profileAt(LearnerLevel level) =>
      UserProfile(uid: 'u1', email: 'an@example.com', displayName: 'An', level: level);

  static Future<_App> open(
    WidgetTester tester,
    String location, {
    double width = 375,
    double textScale = 1,
    LearnerLevel level = LearnerLevel.beginner,
    List<String> words = const [],
    Map<int, int> learnt = const {},
    bool motion = true,
    bool offline = false,
  }) async {
    tester.view.physicalSize = Size(width, 2600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // A file cached by the last test belongs to its finished clock and would never load here.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({
      'settings.locale': 'vi',
      'settings.motion': motion,
      // Activities by how many days ago.
      'localActivity.u1': jsonEncode({
        for (final MapEntry(key: ago, value: n) in learnt.entries)
          vnDay(DateTime.now()).subtract(Duration(days: ago)).toIso8601String(): n,
      }),
      'localWords.u1': jsonEncode({
        for (final w in words)
          w: WordCard(
            word: w,
            ipa: '/$w/',
            partOfSpeech: 'noun',
            definition: 'Means $w.',
            example: 'Two ${w}s here.',
          ).toJson(),
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final tts = _Tts();
    final ai = _Ai();
    final activity = _Activity(prefs)..offline = offline;
    final auth = StreamController<AppUser?>()..add(user);
    final profile = StreamController<UserProfile?>()..add(profileAt(level));
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        backendModeProvider.overrideWithValue(BackendMode.local),
        splashDelayProvider.overrideWith((ref) async {}),
        authStateProvider.overrideWith((ref) => auth.stream),
        currentProfileProvider.overrideWith((ref) => profile.stream),
        activityRepositoryProvider.overrideWithValue(activity),
        textToSpeechProvider.overrideWithValue(tts),
        speechToTextProvider.overrideWithValue(_NoStt()),
        conversationRepositoryProvider.overrideWithValue(ai),
      ],
    );
    addTearDown(container.dispose);
    // The app watches the router; only reading it would leave its sign-in stream paused.
    container.listen(routerProvider, (_, _) {});
    final app = _App(tester, container, tts, ai, activity, auth, profile);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const AiLanguageApp()));
    await app.settle();
    app.router.go(location);
    await app.settle();
    return app;
  }

  /// Uni never stops moving, so wait out the page transitions instead of settling.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> tap(Finder what) async {
    await tester.ensureVisible(what);
    await tester.pump();
    await tester.tap(what);
    await settle();
  }

  /// How many words the topic star on top counts as saved.
  int get lit => tester.widget<TopicStar>(find.byType(TopicStar).hitTestable().last).saved;

  Future<void> say(String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tap(find.byTooltip('Gửi'));
  }

  Future<int> doneToday() async => (await container.read(activitySummaryProvider.future)).doneToday;
}

void main() {
  const chat = AppRoutes.conversation;

  testWidgets('ending a talk opens its review, where a word can be saved', (tester) async {
    final app = await _App.open(tester, chat);
    await app.say('I likes music');
    await app.say('I play chess');
    await app.tap(find.byTooltip('Kết thúc'));

    expect(app.location, AppRoutes.conversationReview);
    expect(find.text('Đúng 1 trong 2 câu'), findsOneWidget);
    expect(find.bySemanticsLabel('I likes → I like'), findsOneWidget);
    expect(find.textContaining('không thêm -s'), findsOneWidget);
    expect(find.text('Could I get a hot chocolate, please?'), findsOneWidget);

    await app.tap(find.byTooltip('Nghe: prefer'));
    expect(app.tts.said.last, 'prefer');

    expect(await app.doneToday(), 2);
    await app.tap(find.byTooltip('Thêm vào flashcard').first);
    expect(find.byTooltip('Đã thêm'), findsOneWidget);
    expect(await app.doneToday(), 3);

    app.auth.add(const AppUser(uid: 'u1', email: 'an@example.com', displayName: 'New name'));
    await app.settle();
    expect(find.text('Đúng 1 trong 2 câu'), findsOneWidget, reason: 'a sign-in refresh keeps the review');
    expect(tester.takeException(), isNull);

    await app.tap(find.text('Xong'));
    expect(app.location, AppRoutes.home);
    expect(find.byType(ReviewScreen), findsNothing);
  });

  testWidgets('Uni stands beside each of its messages, and only the newest one moves', (tester) async {
    final app = await _App.open(tester, chat);
    await app.say('I likes music');
    await app.say('I play chess');
    final unis = find.descendant(of: find.byType(ChatBubble), matching: find.byType(Uni));
    expect(find.byType(Uni), findsNWidgets(4), reason: 'the header, then one a turn: the opening and two answers');
    expect(find.descendant(of: find.byType(ChatBubble), matching: find.text('A')), findsNWidgets(2), reason: 'An');
    expect(unis, findsNWidgets(3));
    for (final (text, uni) in [(Scenario.freeTalk.opening, 2), ('I like music', 1)]) {
      final bubble = tester.getRect(find.textContaining(text, findRichText: true).first);
      expect(tester.getRect(unis.at(uni)).right, lessThan(bubble.left), reason: text);
    }
    expect([for (final uni in unis.evaluate()) TickerMode.valuesOf(uni).enabled], [true, false, false]);
  });

  testWidgets('the Talk tab opens the chat straight away, and leaving it comes back to the tab', (tester) async {
    final app = await _App.open(tester, AppRoutes.learn('vocabulary'));
    await app.tap(find.text('Trò chuyện'));
    expect(app.location, chat);
    expect(find.text(Scenario.freeTalk.opening), findsOneWidget);
    await app.tap(find.byTooltip('Cách dùng khung chat'));
    expect(find.textContaining('Từ tô đỏ'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.textContaining('Từ tô đỏ'), findsNothing);
    expect(app.location, chat);
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(app.location, AppRoutes.learn('vocabulary'));

    await app.tap(find.text('Trò chuyện'));
    await app.tap(find.byTooltip('Kết thúc'));
    expect(app.location, AppRoutes.learn('vocabulary'), reason: 'ending before saying anything just leaves');

    app.router.go(AppRoutes.learn('conversation'));
    await app.settle();
    expect(app.location, chat, reason: 'an old link to the tab');
  });

  testWidgets('a sentence Uni had no time to check is not praised', (tester) async {
    final app = await _App.open(tester, chat);
    app.container.read(finishedTalkProvider.notifier).set((
      scenario: Scenario.freeTalk,
      history: const [AiTurn('Hi'), UserTurn('I wants a orange')],
    ));
    app.router.go(AppRoutes.conversationReview);
    await app.settle();
    expect(find.text('Uni chưa kịp chấm câu cuối'), findsOneWidget);
    expect(find.textContaining('Không có lỗi nào'), findsNothing);
  });

  testWidgets('offline, the mistakes still show and the review can be retried', (tester) async {
    final app = await _App.open(tester, chat);
    await app.say('He go home');
    app.ai.offline = true;
    await app.tap(find.byTooltip('Kết thúc'));

    expect(find.text('Có 1 chỗ cần sửa'), findsOneWidget);
    expect(find.bySemanticsLabel('He go → He goes'), findsOneWidget);
    expect(find.text('Mất kết nối mạng, thử lại sau nhé'), findsOneWidget);
    expect(find.text('Từ vựng nên học'), findsNothing);

    app.ai.offline = false;
    await app.tap(find.text('Thử lại'));
    expect(find.text('Từ vựng nên học'), findsOneWidget);
    expect(find.text('Mất kết nối mạng, thử lại sau nhé'), findsNothing);
  });

  testWidgets('opening the review address without a talk goes back Home', (tester) async {
    final app = await _App.open(tester, AppRoutes.conversationReview);
    expect(app.location, AppRoutes.home);
    expect(tester.takeException(), isNull);
  });

  testWidgets('topic, word, listen, save: the list then marks the word', (tester) async {
    final app = await _App.open(tester, AppRoutes.learn('vocabulary'));
    expect(find.byType(TopicStar), findsNWidgets(10));
    await app.tap(find.text('Daily life'));
    expect(find.byType(LearnRow).hitTestable(), findsNWidgets(20));
    expect(app.lit, 0);

    await app.tap(find.text('wake up'));
    expect(app.location, '/learn/vocabulary/daily_life/wake%20up');
    await app.tap(find.byTooltip('Nghe: I wake up at six every morning.'));
    expect(app.tts.said.last, 'I wake up at six every morning.');
    await app.tap(find.text('Thêm vào flashcard'));
    expect(find.text('Đã thêm'), findsOneWidget);
    expect(app.lit, 1);
    expect(await app.doneToday(), 1);

    await app.tap(find.byTooltip('Quay lại').hitTestable());
    expect(app.location, '/learn/vocabulary/daily_life');
    expect(find.bySemanticsLabel(RegExp('Đã thêm[^]*wake up')), findsOneWidget);
    expect(find.text('1/20'), findsOneWidget);
  });

  testWidgets('the tab opens at the learner\'s level and keeps another one picked there', (tester) async {
    final app = await _App.open(tester, AppRoutes.learn('vocabulary'), level: LearnerLevel.intermediate);
    expect(find.byType(TopicStar), findsNWidgets(5));
    expect(find.text('Travel'), findsOneWidget);
    expect(find.text('Daily life'), findsNothing);

    await app.tap(find.text('Nâng cao'));
    expect(find.text('Travel'), findsNothing);
    await app.tap(find.text('Society'));
    expect(find.text('inequality'), findsOneWidget);
    await app.tap(find.byTooltip('Quay lại').hitTestable());
    expect(find.text('Society').hitTestable(), findsOneWidget);

    app.profile.add(_App.profileAt(LearnerLevel.beginner));
    await app.settle();
    expect(find.text('Daily life'), findsOneWidget, reason: 'a new level in the profile wins over the tab');
  });

  testWidgets('a chat left and opened again at once is a working new talk', (tester) async {
    final app = await _App.open(tester, AppRoutes.learn('vocabulary'));
    await tester.tap(find.text('Trò chuyện'));
    await app.settle();
    await app.say('I likes music');
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    unawaited(app.router.push(chat));
    await app.settle();
    expect(find.textContaining('I likes', findRichText: true), findsNothing);
    await app.say('I play chess');
    expect(find.text('I play chess', findRichText: true), findsOneWidget);
    expect(find.byTooltip('Gửi'), findsOneWidget);
  });

  testWidgets('the example marks the word also when it is written another way', (tester) async {
    await _App.open(tester, AppRoutes.vocabularyWord('daily_life', 'commute'));
    final example = tester.widget<RecastText>(find.byType(RecastText));
    expect(example.recast, 'She commutes to school by bus.');
    expect(example.fixedWords, ['commutes']);
  });

  testWidgets('Uni wears the color of the profile on every learning page', (tester) async {
    final app = await _App.open(tester, AppRoutes.learn('vocabulary'));
    for (final tone in [UniTone.peach, UniTone.mint]) {
      app.profile.add(_App.profileAt(LearnerLevel.beginner).copyWith(avatar: tone.name));
      for (final page in [
        AppRoutes.vocabularyWord('daily_life', 'commute'),
        chat,
        AppRoutes.learn('grammar'),
        AppRoutes.learn('progress'),
      ]) {
        app.router.go(page);
        await app.settle();
        final drawn = tester.widgetList<CustomPaint>(
          find.descendant(of: find.byType(Uni), matching: find.byType(CustomPaint)),
        );
        expect({for (final d in drawn) (d.painter as dynamic).palette}, {UniPalette.of(tone)}, reason: page);
      }
    }
  });

  testWidgets('a quiz round: each answer explained, then the score, the mistakes and a new round', (tester) async {
    final app = await _App.open(tester, AppRoutes.learn('grammar'));
    expect(find.textContaining('10 câu trắc nghiệm'), findsOneWidget);
    expect(find.textContaining('Lần trước'), findsNothing);
    final questions = await loadGrammar(rootBundle);
    GrammarQuestion asked() => questions.firstWhere(
      (q) => find.bySemanticsLabel(q.question.replaceFirst('___', 'blank')).evaluate().isNotEmpty,
    );
    Finder option(String text) => find.widgetWithText(InkWell, text);
    await app.tap(find.text('Bắt đầu 10 câu'));

    final first = asked();
    final places = [for (final o in first.options) tester.getRect(option(o))];
    expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull, reason: 'no next before an answer');
    final wrong = first.options[(first.answer + 1) % 4];
    await app.tap(option(wrong));
    expect(
      [for (final o in first.options) tester.getRect(option(o))],
      places,
      reason: 'filling the blank moves nothing',
    );
    expect(find.text(first.explanationVi), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Chưa đúng, đáp án là ')), findsOneWidget);
    expect(find.bySemanticsLabel(first.question.replaceFirst('___', first.rightOption)), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('${RegExp.escape(first.rightOption)}[^]*đáp án đúng')), findsOneWidget);
    await app.tap(option(first.options[(first.answer + 2) % 4]));
    expect(await app.doneToday(), 1, reason: 'one answer a question');
    await app.tap(find.text('Câu tiếp'));

    final second = asked();
    expect(second.id, isNot(first.id));
    expect(find.text(second.explanationVi), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.settle();
    expect(asked().id, second.id, reason: 'Enter waits for an answer');
    await tester.sendKeyEvent(LogicalKeyboardKey(0x31 + second.answer), character: '${second.answer + 1}');
    await app.settle();
    expect(find.text('Đúng rồi'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.settle();

    for (var i = 2; i < 10; i++) {
      await app.tap(option(asked().rightOption));
      await app.tap(find.text(i < 9 ? 'Câu tiếp' : 'Xem kết quả'));
    }
    expect(find.text('9/10 câu đúng'), findsOneWidget);
    expect(find.text('Chỗ cần sửa'), findsOneWidget);
    expect(find.bySemanticsLabel('$wrong → ${first.rightOption}'), findsOneWidget);
    expect(await app.doneToday(), 10);

    final seen = {...app.container.read(recentRoundsProvider).value!.single.answers.map((a) => a.id)};
    expect(seen, hasLength(10));
    await app.tap(find.text('Làm lượt mới'));
    for (var i = 0; i < 10; i++) {
      expect(seen.add(asked().id), isTrue, reason: 'a new round asks new questions');
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1, character: '1');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
    }
    expect(find.textContaining('câu đúng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final motion in [true, false]) {
    testWidgets('a right answer spins its star in once, ${motion ? 'then it rests' : 'or at once without motion'}', (
      tester,
    ) async {
      final app = await _App.open(tester, AppRoutes.learn('grammar'), motion: motion);
      final questions = await loadGrammar(rootBundle);
      GrammarQuestion asked() => questions.firstWhere(
        (q) => find.bySemanticsLabel(q.question.replaceFirst('___', 'blank')).evaluate().isNotEmpty,
      );
      double earned() =>
          (tester
                      .widget<CustomPaint>(
                        find.descendant(of: find.byType(StarArc), matching: find.byType(CustomPaint)).hitTestable(),
                      )
                      .painter
                  as dynamic)
              .earned;
      Future<void> press(int option) async {
        await tester.sendKeyEvent(LogicalKeyboardKey(0x31 + option), character: '${option + 1}');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      await app.tap(find.text('Bắt đầu 10 câu'));
      expect(earned(), 0);
      await press(asked().answer);
      expect(earned(), motion ? allOf(greaterThan(0), lessThan(1)) : 1);
      await app.settle();
      expect(earned(), 1);

      await app.tap(find.text('Câu tiếp'));
      expect(earned(), 0, reason: 'the next star waits for its own answer');
      await press((asked().answer + 1) % 4);
      expect(earned(), 0, reason: 'a wrong answer earns nothing');
    });
  }

  testWidgets('the grammar tab shows the last score', (tester) async {
    final app = await _App.open(tester, AppRoutes.home);
    await app.container
        .read(quizRepositoryProvider)
        .save(QuizAttempt([for (var i = 0; i < 10; i++) (id: 'present_$i', chosen: 0, right: i < 8)]));
    app.router.go(AppRoutes.learn('grammar'));
    await app.settle();
    expect(find.text('Lần trước 8/10'), findsOneWidget);
    expect(tester.widget<StarArc>(find.byType(StarArc)).marks, [...List.filled(8, true), false, false]);
  });

  testWidgets('cards are reviewed by button, swipe and key, and the piles follow', (tester) async {
    final app = await _App.open(tester, AppRoutes.flashcards, words: ['alpha', 'beta', 'gamma', 'delta']);
    expect(find.bySemanticsLabel('4 chưa nhớ'), findsOneWidget);
    expect(find.text('Ôn cả 4 từ'), findsNothing, reason: 'the same as the main button');
    await app.tap(find.text('Ôn 4 từ chưa nhớ'));
    expect(app.location, '/home/flashcards/review');

    expect(find.text('1/4'), findsOneWidget);
    expect(find.text('Means alpha.'), findsNothing);
    await app.tap(find.text('Chạm để xem nghĩa'));
    expect(find.text('Means alpha.'), findsOneWidget);
    await app.tap(find.byTooltip('Nghe: Two alphas here.'));
    expect(app.tts.said.last, 'Two alphas here.');
    await app.tap(find.text('Đã nhớ'));

    expect(find.text('2/4'), findsOneWidget);
    expect(find.text('Means beta.'), findsNothing, reason: 'the next card starts on its front');
    await tester.drag(find.text('beta'), const Offset(40, 0));
    await app.settle();
    expect(find.text('2/4'), findsOneWidget, reason: 'a short drag falls back');
    await tester.drag(find.text('beta'), const Offset(-200, 0));
    await app.settle();

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await app.settle();
    expect(find.text('Means gamma.'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await app.settle();
    await tester.drag(find.text('delta'), const Offset(200, 0));
    await app.settle();

    expect(find.text('Nhớ 3 trong 4 từ'), findsOneWidget);
    expect(find.text('Means beta.'), findsOneWidget);
    expect(await app.doneToday(), 4);
    await app.tap(find.text('Ôn lại 1 từ chưa nhớ'));
    expect(find.text('1/1'), findsOneWidget);
    await app.tap(find.text('Đã nhớ'));
    expect(find.text('Nhớ 1 trong 1 từ'), findsOneWidget);
    await app.tap(find.text('Xong'));

    expect(app.location, AppRoutes.flashcards);
    expect(find.bySemanticsLabel('0 chưa nhớ'), findsOneWidget);
    expect(find.bySemanticsLabel('4 đã nhớ'), findsOneWidget);
    await app.tap(find.text('Ôn cả 4 từ'));
    expect(find.text('1/4'), findsOneWidget);
    expect(await app.doneToday(), 5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without cards the page leads to the words, and there is nothing to review', (tester) async {
    final app = await _App.open(tester, AppRoutes.flashcardReview(all: true));
    expect(app.location, AppRoutes.flashcards);
    expect(find.textContaining('Chưa có thẻ nào'), findsOneWidget);
    await app.tap(find.text('Mở Từ vựng'));
    expect(app.location, AppRoutes.learn('vocabulary'));
  });

  testWidgets('without motion a card flips and leaves at once', (tester) async {
    final app = await _App.open(tester, AppRoutes.flashcardReview(all: false), words: ['alpha', 'beta'], motion: false);
    await tester.tap(find.text('alpha'));
    await tester.pump();
    expect(find.text('Means alpha.'), findsOneWidget);
    await tester.tap(find.text('Chưa nhớ'));
    await tester.pump();
    expect(find.text('beta'), findsOneWidget);
    expect(find.text('2/2'), findsOneWidget);
    await app.settle();
  });

  testWidgets('progress shows the streak, the goal, five weeks of days and the words of each level', (tester) async {
    final app = await _App.open(
      tester,
      AppRoutes.learn('progress'),
      words: ['wake up', 'commute', 'inequality', 'not in any topic'],
      learnt: {0: 3, 1: 10, 2: 12, 5: 1, 40: 9},
    );
    expect(find.text('3 ngày liên tiếp'), findsOneWidget);
    expect(find.text('Hôm nay 3/10'), findsOneWidget);
    expect(find.bySemanticsLabel('Có học 4 trong 35 ngày, đạt mục tiêu 2 ngày'), findsOneWidget);
    expect(
      [
        for (final n in ['2/200', '0/100', '1/100']) find.text(n).evaluate().length,
      ],
      [1, 1, 1],
    );

    await app.container.read(logActivityProvider)(ActivityKind.turn);
    await app.settle();
    expect(find.text('Hôm nay 4/10'), findsOneWidget, reason: 'the open page follows');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new learner sees an empty calendar, not an error', (tester) async {
    await _App.open(tester, AppRoutes.learn('progress'));
    expect(find.text('Chưa có chuỗi ngày'), findsOneWidget);
    expect(find.bySemanticsLabel('Có học 0 trong 35 ngày, đạt mục tiêu 0 ngày'), findsOneWidget);
    expect(find.text('0/200'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline, progress says so and can be retried; what was loaded before stays', (tester) async {
    final app = await _App.open(tester, AppRoutes.home, learnt: {0: 3, 1: 1});
    expect(find.text('2 ngày'), findsOneWidget);
    app.activity.offline = true;
    app.container.invalidate(activitySummaryProvider);
    await app.settle();
    expect(find.text('2 ngày'), findsOneWidget, reason: 'Home keeps the streak');

    app.router.go(AppRoutes.learn('progress'));
    await app.settle();
    expect(find.text('Mất kết nối mạng, thử lại sau nhé'), findsOneWidget);
    expect(find.text('2 ngày liên tiếp'), findsOneWidget);
    app.activity.offline = false;
    await app.tap(find.text('Thử lại'));
    expect(find.text('Mất kết nối mạng, thử lại sau nhé'), findsNothing);
    expect(find.text('2 ngày liên tiếp'), findsOneWidget);
  });

  testWidgets('offline from the start, progress shows no made-up zeros', (tester) async {
    await _App.open(tester, AppRoutes.learn('progress'), offline: true);
    expect(find.text('Mất kết nối mạng, thử lại sau nhé'), findsOneWidget);
    expect(find.text('Chưa có chuỗi ngày'), findsNothing);
    expect(find.text('Từ đã lưu'), findsOneWidget, reason: 'the words did load');
  });

  for (final (name, recent, strokes) in [
    ('today counts', [0, 5, 0, 5, 5, 5], [2.0, 2.0]),
    ('nothing yet today keeps the streak bright', [5, 5, 0, 5, 5, 0], [1.5, 2.0]),
    ('a missed day ends it', [0, 5, 5, 5, 0, 0], [1.5, 1.5]),
  ]) {
    testWidgets('the calendar joins days in a row: $name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: StarDays([...List.filled(29, 0), ...recent], goal: 5, weekday: 1)),
        ),
      );
      final canvas = TestRecordingCanvas();
      final paint = find.descendant(of: find.byType(StarDays), matching: find.byType(CustomPaint)).first;
      tester.widget<CustomPaint>(paint).painter!.paint(canvas, tester.getSize(paint));
      final lines = canvas.invocations.map((i) => i.invocation).where((i) => i.memberName == #drawLine);
      expect([for (final l in lines) (l.positionalArguments[2] as Paint).strokeWidth], strokes);
    });
  }

  for (final (width, height) in [(320.0, 568.0), (375.0, 812.0), (1200.0, 700.0)]) {
    testWidgets('every learning page fits ${width.round()}×${height.round()} with large text', (tester) async {
      final app = await _App.open(
        tester,
        AppRoutes.learn('vocabulary'),
        width: width,
        textScale: 1.6,
        words: ['accommodation', 'get along with', 'tea', 'cup', 'jam', 'egg'],
      );
      tester.view.physicalSize = Size(width, height);
      app.container.read(finishedTalkProvider.notifier).set((
        scenario: Scenario.freeTalk,
        history: const [
          AiTurn('Hi'),
          UserTurn(
            'I likes music',
            corrections: [Correction(wrong: 'I likes', fix: 'I like', noteVi: 'Bỏ -s.')],
          ),
          AiTurn('Nice!'),
          UserTurn('Hello'),
          AiTurn('Hi!'),
        ],
      ));
      for (final page in [
        AppRoutes.learn('vocabulary'),
        AppRoutes.vocabularyTopic('getting_around'),
        AppRoutes.vocabularyWord('food_drinks', 'vegetarian'),
        chat,
        AppRoutes.conversationReview,
        AppRoutes.learn('grammar'),
        AppRoutes.learn('progress'),
        AppRoutes.flashcards,
        AppRoutes.flashcardReview(all: true),
      ]) {
        app.router.go(page);
        await app.settle();
        expect(app.location, Uri.parse(page).path);
        expect(tester.takeException(), isNull, reason: page);
      }
      await app.tap(find.text('Chạm để xem nghĩa'));
      expect(tester.takeException(), isNull, reason: 'the back of a card');
      for (var i = 0; i < 6; i++) {
        await app.tap(find.text('Chưa nhớ'));
      }
      expect(find.text('Nhớ 0 trong 6 từ'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'the end of a review');

      app.router.go(AppRoutes.learn('grammar'));
      await app.settle();
      await app.tap(find.text('Bắt đầu 10 câu'));
      for (var i = 0; i < 10; i++) {
        final options = find.descendant(of: find.byType(GrammarScreen), matching: find.byType(InkWell));
        await app.tap(options.first);
        expect(tester.takeException(), isNull, reason: 'an answered question');
        final uni = tester.getRect(find.byType(UniSays));
        expect(uni.bottom, lessThanOrEqualTo(tester.getRect(find.byType(AppButton)).top), reason: 'explained in sight');
        await app.tap(find.byType(AppButton));
      }
      expect(find.textContaining('câu đúng'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'the end of a round');
    });
  }
}
