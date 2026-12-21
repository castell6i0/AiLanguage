import 'dart:async';

import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/activity/domain/entities/activity.dart';
import 'package:ai_language/features/activity/domain/repositories/activity_repository.dart';
import 'package:ai_language/features/activity/presentation/activity_providers.dart';
import 'package:ai_language/features/conversation/data/fake_conversation_repository.dart';
import 'package:ai_language/features/conversation/domain/entities/chat_turn.dart';
import 'package:ai_language/features/conversation/domain/entities/conversation_feedback.dart';
import 'package:ai_language/features/conversation/domain/entities/scenario.dart';
import 'package:ai_language/features/conversation/domain/entities/tutor_reply.dart';
import 'package:ai_language/features/conversation/domain/repositories/conversation_repository.dart';
import 'package:ai_language/features/conversation/domain/services/speech_to_text_service.dart';
import 'package:ai_language/features/conversation/domain/services/text_to_speech_service.dart';
import 'package:ai_language/features/conversation/presentation/conversation_controller.dart';
import 'package:ai_language/features/conversation/presentation/conversation_providers.dart';
import 'package:ai_language/features/conversation/presentation/mic_phase.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:ai_language/features/profile/presentation/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Speaks until the test calls [finish].
class ScriptedTts implements TextToSpeechService {
  final said = <String>[];
  Completer<void>? _talk;

  bool get talking => _talk != null && !_talk!.isCompleted;

  void finish() {
    if (talking) _talk!.complete();
  }

  @override
  Future<void> speak(String text) {
    said.add(text);
    return (_talk = Completer<void>()).future;
  }

  @override
  Future<void> stop() async => finish();
}

class ScriptedStt implements SpeechToTextService {
  ScriptedStt({this.heard = 'I wants a hot chocolate', this.blocked = false});

  final String heard;
  final bool blocked;
  final silenceCtrl = StreamController<void>.broadcast();
  var listening = false;

  @override
  Future<void> warmUp() async {}

  @override
  Future<void> start() async {
    if (blocked) throw const SpeechFailure(SpeechError.micDenied);
    listening = true;
  }

  @override
  Future<String> stop() async {
    listening = false;
    return heard;
  }

  @override
  Stream<double> get level => const Stream.empty();

  @override
  Stream<void> get silence => silenceCtrl.stream;
}

class FailingRepository implements ConversationRepository {
  var calls = 0;

  @override
  Future<Result<TutorReply>> reply(Scenario scenario, List<ChatTurn> history) async {
    calls++;
    return const Err(AiFailure(AiErrorCode.quota));
  }

  @override
  Future<Result<ConversationFeedback>> review(Scenario scenario, List<ChatTurn> history) async =>
      const Err(AiFailure(AiErrorCode.quota));
}

class RecordingActivities implements ActivityRepository {
  RecordingActivities({this.fails = false});

  final bool fails;
  final logged = <(ActivityKind, String?)>[];

  @override
  Future<Result<void>> log(ActivityKind kind, {String? ref}) async {
    logged.add((kind, ref));
    return fails ? const Err(DataFailure('disk full')) : okVoid;
  }

  @override
  Future<Result<Map<DateTime, int>>> dailyCounts(int days) async => const Ok({});
}

void main() {
  late ScriptedTts tts;
  late ScriptedStt stt;
  late RecordingActivities activities;

  ProviderContainer make({ConversationRepository? repo, ScriptedStt? speech, bool activityFails = false}) {
    tts = ScriptedTts();
    stt = speech ?? ScriptedStt();
    activities = RecordingActivities(fails: activityFails);
    final c = ProviderContainer(
      overrides: [
        activityRepositoryProvider.overrideWithValue(activities),
        textToSpeechProvider.overrideWithValue(tts),
        speechToTextProvider.overrideWithValue(stt),
        currentProfileProvider.overrideWith(
          (ref) => Stream.value(
            const UserProfile(uid: 'u1', email: 'an@example.com', displayName: 'An', level: LearnerLevel.advanced),
          ),
        ),
        conversationRepositoryProvider.overrideWithValue(
          repo ?? const FakeConversationRepository(delay: Duration.zero),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  final provider = conversationControllerProvider((Scenario.orderingCoffee, 'first screen'));

  test('a talk loads the profile, so the AI knows the level even when no other screen has', () async {
    final c = make();
    c.listen(provider, (_, _) {});
    await pumpEventQueue();
    expect(c.read(currentProfileProvider).value?.level, LearnerLevel.advanced);
  });

  test('AI speaks -> waits -> listens -> thinks -> AI speaks, never overlapping', () async {
    final c = make();
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    final phases = <MicPhase>[];
    c.listen(provider, (_, next) => phases.add(next.phase));
    final ctrl = c.read(provider.notifier);

    await pumpEventQueue();
    expect(c.read(provider).phase, MicPhase.aiSpeaking);
    expect(tts.said, [Scenario.orderingCoffee.opening]);

    await ctrl.startListening(); // Uni is still talking: ignored.
    expect(stt.listening, isFalse);

    tts.finish();
    await pumpEventQueue();
    expect(c.read(provider).phase, MicPhase.waitingUser);

    await ctrl.startListening();
    expect(c.read(provider).phase, MicPhase.listening);
    expect(tts.talking, isFalse);

    unawaited(ctrl.stopListening());
    await pumpEventQueue();
    expect(
      phases,
      containsAllInOrder([MicPhase.listening, MicPhase.transcribing, MicPhase.thinking, MicPhase.aiSpeaking]),
    );

    final turns = c.read(provider).turns;
    final me = turns[1] as UserTurn;
    expect(me.text, 'I wants a hot chocolate');
    expect(me.corrections.single.wrong, 'I wants');
    final uni = turns[2] as AiTurn;
    expect(uni.recast, 'So you mean: "I want a hot chocolate"?');
    expect(tts.said.last, startsWith('So you mean'));
    expect(activities.logged, [(ActivityKind.turn, 'ordering_coffee')]);

    tts.finish();
    await pumpEventQueue();
    expect(c.read(provider).phase, MicPhase.waitingUser);
  });

  test('a correct sentence gets no "So you mean"', () async {
    final c = make();
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();

    unawaited(c.read(provider.notifier).send('I want a latte'));
    await pumpEventQueue();
    final uni = c.read(provider).turns.last as AiTurn;
    expect(uni.recast, isNull);
    expect((c.read(provider).turns[1] as UserTurn).corrections, isEmpty);
  });

  test('silence stops listening by itself', () async {
    final c = make();
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();
    await c.read(provider.notifier).startListening();

    stt.silenceCtrl.add(null);
    await pumpEventQueue();
    expect(stt.listening, isFalse);
    expect(c.read(provider).turns.whereType<UserTurn>(), hasLength(1));
  });

  test('hearing nothing says so and keeps the mic, sending nothing', () async {
    final c = make(speech: ScriptedStt(heard: ''));
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();
    final ctrl = c.read(provider.notifier);
    await ctrl.startListening();
    await ctrl.stopListening();

    final s = c.read(provider);
    expect(s.phase, MicPhase.waitingUser);
    expect((s.failure as SpeechFailure?)?.error, SpeechError.notHeard);
    expect(s.speechOff, isFalse);
    expect(s.turns.whereType<UserTurn>(), isEmpty);

    await ctrl.startListening();
    expect(c.read(provider).failure, isNull);
  });

  test('a blocked mic switches to typing, and typing still works', () async {
    final c = make(speech: ScriptedStt(blocked: true));
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();

    await c.read(provider.notifier).startListening();
    final s = c.read(provider);
    expect(s.speechOff, isTrue);
    expect(s.phase, MicPhase.waitingUser);
    expect(s.failure, isA<SpeechFailure>());

    unawaited(c.read(provider.notifier).send('He go to school'));
    await pumpEventQueue();
    expect((c.read(provider).turns[1] as UserTurn).corrections.single.fix, 'He goes');
  });

  test('a failed activity log does not stop the talk', () async {
    final c = make(activityFails: true);
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();

    unawaited(c.read(provider.notifier).send('I wants a hot chocolate'));
    await pumpEventQueue();
    expect(activities.logged, hasLength(1));
    expect(c.read(provider).phase, MicPhase.aiSpeaking);
    tts.finish();
    await pumpEventQueue();
    expect(c.read(provider).phase, MicPhase.waitingUser);
    expect(c.read(provider).failure, isNull);
  });

  test('ending the talk closes the mic and drops an answer still on its way', () async {
    final c = make();
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    final ctrl = c.read(provider.notifier);
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();

    await ctrl.startListening();
    expect(stt.listening, isTrue);
    await ctrl.end();
    expect(stt.listening, isFalse);
    await ctrl.stopListening();
    expect(c.read(provider).turns, hasLength(1), reason: 'nothing is sent after the end');
  });

  test('an answer that arrives after the end is neither shown nor spoken', () async {
    final c = make();
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    final ctrl = c.read(provider.notifier);
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();

    unawaited(ctrl.send('I like tea'));
    await ctrl.end();
    await pumpEventQueue();
    expect(c.read(provider).turns, hasLength(2));
    expect(tts.said, hasLength(1));
  });

  test('the same situation opened again while the old chat is still closing starts a talk of its own', () async {
    final c = make();
    final closing = c.listen(provider, (_, _) {});
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();
    await c.read(provider.notifier).end();

    final again = conversationControllerProvider((Scenario.orderingCoffee, 'second screen'));
    c.listen(again, (_, _) {});
    await pumpEventQueue();
    expect(tts.talking, isTrue);
    closing.close();
    await pumpEventQueue();
    expect(tts.talking, isTrue, reason: 'the closed chat must not cut the new greeting');

    tts.finish();
    await pumpEventQueue();
    await c.read(again.notifier).startListening();
    expect(stt.listening, isTrue);
    unawaited(c.read(again.notifier).stopListening());
    await pumpEventQueue();
    expect(stt.listening, isFalse);
    expect(c.read(again).turns.whereType<UserTurn>(), hasLength(1));
  });

  test('the mic stays shut once the talk has ended', () async {
    final c = make();
    c.listen(provider, (_, _) {});
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();
    await c.read(provider.notifier).end();
    await c.read(provider.notifier).startListening();
    expect(stt.listening, isFalse);
  });

  test('an AI error shows the error phase and retry asks again', () async {
    final repo = FailingRepository();
    final c = make(repo: repo);
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    tts.finish();
    await pumpEventQueue();

    await c.read(provider.notifier).send('Hello');
    expect(c.read(provider).phase, MicPhase.error);
    expect(c.read(provider).failure, isA<AiFailure>());

    await c.read(provider.notifier).retry();
    expect(repo.calls, 2);
    expect(c.read(provider).turns.whereType<UserTurn>(), hasLength(1));
    expect(activities.logged, isEmpty);
  });
}
