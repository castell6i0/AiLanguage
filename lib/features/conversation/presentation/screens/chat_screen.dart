import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/chat_turn.dart';
import '../../domain/entities/scenario.dart';
import '../conversation_controller.dart';
import '../conversation_providers.dart';
import '../mic_phase.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/corrected_text.dart';
import '../widgets/mic_button.dart';
import '../widgets/recast_text.dart';
import '../widgets/text_input_fallback.dart';

/// The chat with Uni, full screen over the tab bar.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.scenario});

  final Scenario scenario;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _opened = TimeOfDay.now();
  var _typing = false;

  void _leave() {
    ref.read(conversationControllerProvider(widget.scenario).notifier).end();
    context.canPop() ? context.pop() : context.go(AppRoutes.learn('conversation'));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final provider = conversationControllerProvider(widget.scenario);
    final s = ref.watch(provider);
    final ctrl = ref.read(provider.notifier);
    final typing = _typing || s.speechOff;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
            child: Column(
              children: [
                _Header(scenario: widget.scenario, phase: s.phase, onBack: _leave),
                Divider(height: 1, thickness: 1, color: c.line),
                Expanded(
                  child: _Messages(scenario: widget.scenario, opened: _opened, state: s),
                ),
                if (s.phase == MicPhase.error && s.failure != null)
                  _Notice(message: context.l10n.failure(s.failure!), onRetry: ctrl.retry)
                else if (s.failure is SpeechFailure)
                  _Notice(message: context.l10n.failure(s.failure!)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.sm, Space.sm),
                  child: typing
                      ? TextInputFallback(
                          enabled: s.phase == MicPhase.waitingUser,
                          onSend: ctrl.send,
                          onUseMic: s.speechOff ? null : () => setState(() => _typing = false),
                        )
                      : _MicRow(
                          phase: s.phase,
                          preparing: !s.micReady,
                          level: ref.watch(speechToTextProvider).level,
                          onMic: () => switch (s.phase) {
                            MicPhase.waitingUser => ctrl.startListening(),
                            MicPhase.listening => ctrl.stopListening(),
                            MicPhase.error => ctrl.retry(),
                            _ => null,
                          },
                          onKeyboard: () => setState(() => _typing = true),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.scenario, required this.phase, required this.onBack});

  final Scenario scenario;
  final MicPhase phase;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final status = switch (phase) {
      MicPhase.aiSpeaking => l.convStatusSpeaking,
      MicPhase.listening => l.convStatusListening,
      MicPhase.transcribing || MicPhase.thinking => l.convStatusThinking,
      _ => aiWorkerUrl.isEmpty ? l.convStatusNoAi : l.convStatusOnline,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.md, Space.sm),
      child: Row(
        children: [
          IconButton(
            tooltip: l.back,
            onPressed: onBack,
            icon: CuteIcon(CuteIcons.arrowLeft, color: c.primary),
          ),
          const ExcludeSemantics(child: Uni(size: 42, orbit: false)),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Uni', style: text.titleMedium),
                Semantics(
                  liveRegion: true,
                  child: Text(status, style: text.bodySmall?.copyWith(color: c.textMuted)),
                ),
              ],
            ),
          ),
          AppLinkButton(label: l.convEnd, onPressed: onBack),
        ],
      ),
    );
  }
}

class _Messages extends StatelessWidget {
  const _Messages({required this.scenario, required this.opened, required this.state});

  final Scenario scenario;
  final TimeOfDay opened;
  final ConversationState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final turns = state.turns;
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 16, height: 1.35);
    final items = <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: Space.sm, bottom: Space.xs),
        child: Text(
          '${scenario.title} · ${MaterialLocalizations.of(context).formatTimeOfDay(opened)}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c.textMuted),
        ),
      ),
    ];
    for (final (i, turn) in turns.indexed) {
      final sameBefore = i > 0 && turns[i - 1].runtimeType == turn.runtimeType;
      final sameAfter = i + 1 < turns.length && turns[i + 1].runtimeType == turn.runtimeType;
      switch (turn) {
        case UserTurn():
          items.add(
            ChatBubble(
              mine: true,
              first: !sameBefore,
              last: !sameAfter,
              child: CorrectedText(
                text: turn.text,
                corrections: turn.corrections,
                style: style?.copyWith(color: c.onPrimary),
              ),
            ),
          );
        case AiTurn(:final recast):
          if (recast != null) {
            items.add(
              ChatBubble(
                mine: false,
                first: !sameBefore,
                last: false,
                child: RecastText(recast: recast, fixedWords: turn.fixedWords, style: style),
              ),
            );
          }
          items.add(
            ChatBubble(
              mine: false,
              first: !sameBefore && recast == null,
              last: !sameAfter,
              child: Text(turn.text, style: style),
            ),
          );
      }
    }
    if (state.phase == MicPhase.thinking) items.add(TypingBubble(label: l.convStatusThinking));

    // Reversed, so the newest message stays at the bottom like any chat.
    return ListView(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.md),
      children: items.reversed.toList(),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, 0),
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
        decoration: BoxDecoration(color: c.dangerSoft, borderRadius: BorderRadius.circular(Radii.control)),
        child: Row(
          children: [
            CuteIcon(CuteIcons.warningCircle, size: 20, color: c.onDangerSoft),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(message, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.onDangerSoft)),
            ),
            if (onRetry != null) AppLinkButton(label: context.l10n.convRetry, onPressed: onRetry!),
          ],
        ),
      ),
    );
  }
}

class _MicRow extends StatelessWidget {
  const _MicRow({
    required this.phase,
    required this.preparing,
    required this.level,
    required this.onMic,
    required this.onKeyboard,
  });

  final MicPhase phase;

  /// The speech model is still loading (first time only).
  final bool preparing;
  final Stream<double> level;
  final VoidCallback onMic;
  final VoidCallback onKeyboard;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final hint = switch (phase) {
      MicPhase.waitingUser || MicPhase.listening when preparing => l.convPreparingMic,
      MicPhase.waitingUser => l.convMicStart,
      MicPhase.listening => l.convMicStop,
      MicPhase.error => l.convRetry,
      MicPhase.aiSpeaking => l.convMicLocked,
      MicPhase.transcribing || MicPhase.thinking => l.convStatusThinking,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const SizedBox(width: Space.lg),
            RoundIconButton(icon: CuteIcons.keyboard, tooltip: l.convUseKeyboard, onPressed: onKeyboard),
            Expanded(
              child: Center(
                child: MicButton(phase: phase, level: level, onPressed: onMic, label: hint),
              ),
            ),
            const SizedBox(width: 48 + Space.lg),
          ],
        ),
        Text(hint, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.textSecondary)),
      ],
    );
  }
}
