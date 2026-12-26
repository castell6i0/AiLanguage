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
import '../../../../core/widgets/uni_backdrop.dart';
import '../../../../l10n/l10n.dart';
import '../../../profile/presentation/profile_providers.dart';
import '../../domain/entities/chat_turn.dart';
import '../../domain/entities/scenario.dart';
import '../conversation_controller.dart';
import '../conversation_providers.dart';
import '../mic_phase.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/corrected_text.dart';
import '../widgets/recast_text.dart';
import '../widgets/text_input_fallback.dart';
import '../widgets/turn_dock.dart';

/// The chat with Uni, full screen over the tab bar.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.scenario});

  final Scenario scenario;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  var _typing = false;

  NotifierProvider<ConversationController, ConversationState> get _talk =>
      conversationControllerProvider((widget.scenario, this));

  void _leave() {
    ref.read(_talk.notifier).end();
    context.canPop() ? context.pop() : context.go(AppRoutes.home);
  }

  void _finish() {
    final turns = ref.read(_talk).turns;
    if (!turns.any((t) => t is UserTurn)) return _leave();
    ref.read(_talk.notifier).end();
    ref.read(finishedTalkProvider.notifier).set((scenario: widget.scenario, history: turns));
    context.pushReplacement(AppRoutes.conversationReview);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(_talk);
    final ctrl = ref.read(_talk.notifier);
    final typing = _typing || s.speechOff;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: UniBackdrop()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
                child: Column(
                  children: [
                    _Header(onEnd: _finish),
                    Expanded(child: _Messages(state: s)),
                    if (s.phase == MicPhase.error && s.failure != null)
                      _Notice(message: context.l10n.failure(s.failure!), onRetry: ctrl.retry)
                    else if (s.failure is SpeechFailure)
                      _Notice(message: context.l10n.failure(s.failure!)),
                    Padding(
                      padding: typing
                          ? const EdgeInsets.all(Space.sm)
                          : const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.sm),
                      child: typing
                          ? TextInputFallback(
                              phase: s.phase,
                              onSend: ctrl.send,
                              onUseMic: s.speechOff ? null : () => setState(() => _typing = false),
                            )
                          : TurnDock(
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
                              onEnd: _finish,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onEnd});

  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final online = aiWorkerUrl.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.sm),
      child: Row(
        children: [
          RoundIconButton(icon: CuteIcons.x, tooltip: l.convEnd, onPressed: onEnd),
          const SizedBox(width: Space.md),
          Stack(
            children: [
              const _Speaker(phase: null),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: online ? c.success : c.textMuted,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.background, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text('Uni', style: text.titleMedium)),
                Text(
                  online ? l.convOnline : l.convStatusNoAi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          RoundIconButton(
            plain: true,
            icon: CuteIcons.info,
            tooltip: l.convInfo,
            onPressed: () => showModalBottomSheet<void>(context: context, builder: (_) => const _HowTo()),
          ),
        ],
      ),
    );
  }
}

class _HowTo extends StatelessWidget {
  const _HowTo();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(l.convInfo, style: text.titleMedium)),
            for (final (icon, line) in [
              (CuteIcons.microphone, l.convInfoSpeak),
              (CuteIcons.warningCircle, l.convInfoFix),
              (CuteIcons.x, l.convInfoEnd),
            ])
              Padding(
                padding: const EdgeInsets.only(top: Space.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CuteIcon(icon, color: context.colors.primary),
                    const SizedBox(width: Space.md),
                    Expanded(child: Text(line, style: text.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Messages extends StatelessWidget {
  const _Messages({required this.state});

  final ConversationState state;

  @override
  Widget build(BuildContext context) {
    final turns = state.turns;
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 16, height: 1.5);
    final thinking = state.phase == MicPhase.thinking;
    final latest = thinking ? -1 : turns.lastIndexWhere((t) => t is AiTurn);
    final items = <Widget>[];
    for (final (i, turn) in turns.indexed) {
      switch (turn) {
        case UserTurn():
          items.add(
            ChatBubble(
              // New messages come in at index 0; the key keeps an opened explanation, and Uni, on its own message.
              key: ValueKey(i),
              mine: true,
              avatar: const _Learner(),
              child: CorrectedText(text: turn.text, corrections: turn.corrections, style: style, explains: true),
            ),
          );
        case AiTurn(:final recast):
          final uni = _Speaker(phase: i == latest ? state.phase : null);
          if (recast != null) {
            items.add(
              ChatBubble(
                mine: false,
                avatar: uni,
                child: RecastText(recast: recast, fixedWords: turn.fixedWords, style: style),
              ),
            );
          }
          items.add(
            ChatBubble(
              key: ValueKey(i),
              mine: false,
              avatar: recast == null ? uni : null,
              child: Text(turn.text, style: style),
            ),
          );
      }
    }
    if (thinking) {
      items.add(
        TypingBubble(
          label: context.l10n.convStatusThinking,
          avatar: _Speaker(phase: state.phase),
        ),
      );
    }

    // Reversed, so the newest message stays at the bottom like any chat.
    return ListView(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.md),
      children: items.reversed.toList(),
    );
  }
}

/// Uni beside its messages. Only the newest one moves: cheerful while speaking, eyes shut while thinking, worried
/// when something failed.
class _Speaker extends StatelessWidget {
  const _Speaker({required this.phase});

  /// Null on older messages.
  final MicPhase? phase;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TickerMode(
      enabled: phase != null,
      child: Uni(
        size: ChatBubble.avatarSize,
        orbit: false,
        mood: phase?.busy ?? false ? UniMood.sleepy : UniMood.happy,
        face: UniFace(joy: phase == MicPhase.aiSpeaking ? 0.6 : 0, sorrow: phase == MicPhase.error ? 0.6 : 0),
      ),
    ),
  );
}

/// The learner beside their messages: their photo, or the first letter of their name so that only Uni looks like Uni.
class _Learner extends ConsumerWidget {
  const _Learner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final profile = ref.watch(currentProfileProvider).value;
    final path = profile?.photoPath;
    final photo = path == null ? null : ref.watch(profilePhotoProvider(path)).value;
    return ExcludeSemantics(
      child: CircleAvatar(
        backgroundColor: c.primary,
        foregroundImage: photo == null ? null : MemoryImage(photo),
        child: Text(
          (profile?.displayName ?? '').characters.take(1).toString().toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 16, color: c.onPrimary),
        ),
      ),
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
