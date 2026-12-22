import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../mic_phase.dart';

/// The big round mic. Its look follows [phase]: faded while Uni talks or
/// thinks, a stop button ringed by the learner's voice while listening,
/// try-again after an error.
class MicButton extends StatelessWidget {
  const MicButton({
    super.key,
    required this.phase,
    required this.preparing,
    required this.level,
    required this.onPressed,
    required this.label,
  });

  final MicPhase phase;

  /// Looks faded until the speech model is ready, but can be pressed already.
  final bool preparing;

  /// Mic loudness 0..1 while listening.
  final Stream<double> level;
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final onTap = phase == MicPhase.aiSpeaking || phase.busy ? null : onPressed;
    final (bg, fg) = switch (phase) {
      MicPhase.listening => (c.danger, c.onPrimary),
      MicPhase.error => (c.primary, c.onPrimary),
      MicPhase.waitingUser when !preparing => (c.primary, c.onPrimary),
      _ => (c.surfaceSoft, c.textMuted),
    };
    final icon = switch (phase) {
      MicPhase.listening => CuteIcons.stop,
      MicPhase.error => CuteIcons.arrowClockwise,
      _ => CuteIcons.microphone,
    };
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: StreamBuilder<double>(
        stream: phase == MicPhase.listening && MotionScope.of(context) ? level : null,
        builder: (context, heard) => AnimatedContainer(
          duration: Motion.quick,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: c.danger.withValues(alpha: 0.35),
                spreadRadius: phase == MicPhase.listening ? 12 * (heard.data ?? 0).clamp(0, 1) : 0,
              ),
            ],
          ),
          child: Material(
            color: bg,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox.square(
                dimension: 72,
                child: Center(child: CuteIcon(icon, size: 32, color: fg, backOpacity: 0.35)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
