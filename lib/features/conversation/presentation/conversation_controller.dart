import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../activity/domain/entities/activity.dart';
import '../../activity/presentation/activity_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/entities/chat_turn.dart';
import '../domain/entities/scenario.dart';
import 'conversation_providers.dart';
import 'mic_phase.dart';

@immutable
class ConversationState {
  const ConversationState({
    required this.turns,
    required this.phase,
    this.failure,
    this.speechOff = false,
    this.micReady = false,
  });

  final List<ChatTurn> turns;
  final MicPhase phase;

  /// Why the last step failed: an AI error ([MicPhase.error]) or a speech
  /// error (shown as a notice while typing).
  final Failure? failure;

  /// Speech can't work here (no support, mic blocked): the screen offers
  /// typing instead of the mic.
  final bool speechOff;

  /// The speech model has loaded (the first time it downloads).
  final bool micReady;

  ConversationState copyWith({
    List<ChatTurn>? turns,
    MicPhase? phase,
    Failure? failure,
    bool? speechOff,
    bool? micReady,
  }) => ConversationState(
    turns: turns ?? this.turns,
    phase: phase ?? this.phase,
    failure: failure,
    speechOff: speechOff ?? this.speechOff,
    micReady: micReady ?? this.micReady,
  );
}

final conversationControllerProvider = NotifierProvider.autoDispose
    .family<ConversationController, ConversationState, (Scenario, Object)>(ConversationController.new);

class ConversationController extends Notifier<ConversationState> {
  ConversationController(this.talk);

  /// The situation, and the screen that talks: a closing chat must not share its talk with the one opened after it.
  final (Scenario, Object) talk;

  Scenario get scenario => talk.$1;

  // Kept apart from `state`, which can't be read on dispose.
  var _listening = false;
  var _ended = false;

  @override
  ConversationState build() {
    final tts = ref.watch(textToSpeechProvider);
    final stt = ref.watch(speechToTextProvider);
    // The AI takes the learner's level from the profile, and Home stops loading it once it is covered.
    ref.listen(currentProfileProvider, (_, _) {});
    final silence = stt.silence.listen((_) => stopListening());
    ref.onDispose(() {
      silence.cancel();
      // An ended talk is already quiet; by now the voice may belong to the next screen.
      if (_ended) return;
      tts.stop();
      if (_listening) stt.stop();
    });
    stt.warmUp().then((_) {
      if (ref.mounted) state = state.copyWith(micReady: true);
    }, onError: _speechFailed);
    final opening = AiTurn(scenario.opening);
    Future.microtask(() => _speak(opening));
    return ConversationState(turns: [opening], phase: MicPhase.aiSpeaking);
  }

  Future<void> startListening() async {
    if (_ended || state.phase != MicPhase.waitingUser || state.speechOff) return;
    state = state.copyWith(phase: MicPhase.listening);
    try {
      _listening = true;
      await ref.read(speechToTextProvider).start();
    } catch (e) {
      _listening = false;
      _speechFailed(e);
    }
  }

  Future<void> stopListening() async {
    if (_ended || state.phase != MicPhase.listening) return;
    state = state.copyWith(phase: MicPhase.transcribing);
    _listening = false;
    try {
      final text = await ref.read(speechToTextProvider).stop();
      if (!ref.mounted) return;
      if (text.trim().isEmpty) {
        state = state.copyWith(phase: MicPhase.waitingUser, failure: const SpeechFailure(SpeechError.notHeard));
      } else {
        await send(text);
      }
    } catch (e) {
      _speechFailed(e);
    }
  }

  /// Sends what the learner said or typed.
  Future<void> send(String text) async {
    final said = text.trim();
    final phase = state.phase;
    if (_ended || said.isEmpty || (phase != MicPhase.waitingUser && phase != MicPhase.transcribing)) return;
    state = state.copyWith(turns: [...state.turns, UserTurn(said)], phase: MicPhase.thinking);
    await _ask();
  }

  Future<void> retry() async {
    if (state.phase != MicPhase.error) return;
    state = state.copyWith(phase: MicPhase.thinking);
    await _ask();
  }

  /// Ends the talk: Uni stops speaking, the mic closes, and an answer still on its way is dropped.
  Future<void> end() async {
    _ended = true;
    if (_listening) {
      _listening = false;
      ref.read(speechToTextProvider).stop().ignore();
    }
    await ref.read(textToSpeechProvider).stop();
  }

  Future<void> _ask() async {
    final result = await ref.read(sendUserTurnProvider)((scenario: scenario, history: state.turns));
    if (!ref.mounted || _ended) return;
    await result.fold((failure) async => state = state.copyWith(phase: MicPhase.error, failure: failure), (reply) {
      final turns = [...state.turns];
      turns.last = UserTurn(turns.last.text, corrections: reply.corrections);
      state = state.copyWith(turns: turns);
      unawaited(ref.read(logActivityProvider)(ActivityKind.turn, about: scenario.id));
      return _speak(AiTurn(reply.reply, recast: reply.recast, fixedWords: [for (final c in reply.corrections) c.fix]));
    });
  }

  Future<void> _speak(AiTurn turn) async {
    if (!ref.mounted || _ended) return;
    final turns = state.turns.lastOrNull == turn ? state.turns : [...state.turns, turn];
    state = state.copyWith(turns: turns, phase: MicPhase.aiSpeaking);
    await ref.read(textToSpeechProvider).speak(turn.spoken);
    if (!ref.mounted) return;
    state = state.copyWith(phase: MicPhase.waitingUser);
  }

  void _speechFailed(Object e) {
    if (!ref.mounted) return;
    debugPrint('speech: $e');
    final failure = e is Failure ? e : SpeechFailure(SpeechError.unsupported, e.toString());
    final phase = state.phase == MicPhase.listening || state.phase == MicPhase.transcribing
        ? MicPhase.waitingUser
        : state.phase;
    state = state.copyWith(phase: phase, failure: failure, speechOff: true);
  }
}
