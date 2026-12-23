// The bottom of the chat: the mic in the middle, the keyboard to its left, and whose turn it is.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';
import '../mic_phase.dart';
import 'mic_button.dart';

class TurnDock extends StatelessWidget {
  const TurnDock({
    super.key,
    required this.phase,
    required this.preparing,
    required this.level,
    required this.onMic,
    required this.onKeyboard,
  });

  final MicPhase phase;

  /// The speech model is still loading (first time only).
  final bool preparing;

  /// Mic loudness 0..1 while listening.
  final Stream<double> level;
  final VoidCallback onMic;
  final VoidCallback onKeyboard;

  @override
  Widget build(BuildContext context) {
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RoundIconButton(icon: CuteIcons.keyboard, tooltip: l.convUseKeyboard, onPressed: onKeyboard),
            const SizedBox(width: Space.lg),
            MicButton(phase: phase, preparing: preparing, level: level, onPressed: onMic, label: hint),
            // As wide as the keyboard, so the mic stays in the middle.
            const SizedBox(width: Space.lg + 48),
          ],
        ),
        const SizedBox(height: Space.sm),
        Semantics(
          liveRegion: true,
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w600, color: context.colors.textSecondary),
          ),
        ),
      ],
    );
  }
}
