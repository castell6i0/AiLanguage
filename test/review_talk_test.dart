// Asking for the review of a talk: what is sent, and that the talk is kept only once it has a review.
import 'dart:convert';

import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/conversation/data/fake_conversation_repository.dart';
import 'package:ai_language/features/conversation/data/local_conversation_history_repository.dart';
import 'package:ai_language/features/conversation/domain/entities/chat_turn.dart';
import 'package:ai_language/features/conversation/domain/entities/conversation_feedback.dart';
import 'package:ai_language/features/conversation/domain/entities/correction.dart';
import 'package:ai_language/features/conversation/domain/entities/scenario.dart';
import 'package:ai_language/features/conversation/domain/usecases/review_talk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Spy extends FakeConversationRepository {
  _Spy({this.fails = false}) : super(delay: Duration.zero);

  final bool fails;
  final sent = <List<ChatTurn>>[];

  @override
  Future<Result<ConversationFeedback>> review(Scenario scenario, List<ChatTurn> history) {
    sent.add(history);
    return fails ? Future.value(const Err(NetworkFailure())) : super.review(scenario, history);
  }
}

void main() {
  late SharedPreferences prefs;
  late LocalConversationHistoryRepository history;

  List<String>? stored() => prefs.getStringList('localConversations.u1');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    history = LocalConversationHistoryRepository(prefs, 'u1');
  });

  test('sends the last 40 turns, long ones cut, and keeps the whole talk with its review', () async {
    final spy = _Spy();
    const wrong = Correction(wrong: 'I is', fix: 'I am', noteVi: 'Với I phải dùng "am".');
    final turns = <ChatTurn>[
      const UserTurn('I is here', corrections: [wrong]),
      for (var i = 0; i < 25; i++) ...[const AiTurn('Hi'), UserTurn('x' * 600)],
    ];
    final result = await ReviewTalk(spy, history)((scenario: Scenario.freeTalk, history: turns));
    await pumpEventQueue();

    expect(result.isOk, isTrue);
    expect(spy.sent.single, hasLength(40));
    expect(spy.sent.single.last.text, hasLength(500));
    final talk = jsonDecode(stored()!.single) as Map;
    expect(talk['scenario'], 'free_talk');
    expect(talk['turns'], hasLength(51));
    expect(talk['turns'][0]['corrections'][0]['fix'], 'I am');
    expect(talk['feedback']['vocab'], isNotEmpty);
  });

  test('nothing said is never sent; a failed review keeps nothing', () async {
    final spy = _Spy(fails: true);
    final review = ReviewTalk(spy, history);
    expect((await review((scenario: Scenario.freeTalk, history: [const AiTurn('Hi')]))).isOk, isFalse);
    expect(spy.sent, isEmpty);
    expect((await review((scenario: Scenario.freeTalk, history: [const UserTurn('Hi')]))).isOk, isFalse);
    await pumpEventQueue();
    expect(stored(), isNull);
  });

  test('local mode keeps the latest 20 talks, newest first', () async {
    const feedback = ConversationFeedback(phrases: [], vocab: []);
    for (var i = 0; i < 22; i++) {
      await history.save((scenario: Scenario.freeTalk, history: [UserTurn('talk $i')]), feedback);
    }
    expect(stored(), hasLength(20));
    expect(stored()!.first, contains('talk 21'));
  });
}
