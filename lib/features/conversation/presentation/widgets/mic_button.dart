import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../mic_phase.dart';

/// The big round mic. Its look follows [phase]: locked while Uni talks,
/// breathing when it's the learner's turn, waves that follow the voice while
/// listening, a spinner while Uni thinks. Reduced motion keeps only colour
/// and icon.
class MicButton extends StatefulWidget {
  const MicButton({super.key, required this.phase, required this.level, required this.onPressed, required this.label});

  final MicPhase phase;

  /// Mic loudness 0..1 while listening.
  final Stream<double> level;
  final VoidCallback onPressed;
  final String label;

  static const size = 76.0;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MotionScope.of(context) ? _clock.repeat() : _clock.stop();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final motion = MotionScope.of(context);
    final phase = widget.phase;
    final enabled = phase == MicPhase.waitingUser || phase == MicPhase.listening || phase == MicPhase.error;
    final (bg, fg) = switch (phase) {
      MicPhase.listening => (c.danger, c.onPrimary),
      MicPhase.aiSpeaking || MicPhase.transcribing || MicPhase.thinking => (c.surfaceSoft, c.textMuted),
      _ => (c.primary, c.onPrimary),
    };
    final icon = phase == MicPhase.listening ? CuteIcons.stop : CuteIcons.microphone;
    const s = MicButton.size;

    final core = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: s,
      height: s,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Center(child: CuteIcon(icon, size: 34, color: fg, backOpacity: 0.35)),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: enabled ? widget.onPressed : null,
        child: SizedBox.square(
          dimension: s * 1.9,
          child: StreamBuilder<double>(
            stream: phase == MicPhase.listening ? widget.level : null,
            builder: (context, level) => AnimatedBuilder(
              animation: _clock,
              builder: (context, _) {
                final t = _clock.value;
                final loud = (level.data ?? 0).clamp(0.0, 1.0);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    if (motion && phase == MicPhase.listening)
                      for (var i = 0; i < 3; i++) _ring(c.danger, (t + i / 3) % 1, loud),
                    if (phase.busy)
                      SizedBox.square(
                        dimension: s + 14,
                        child: CircularProgressIndicator(strokeWidth: 3, color: c.primary, value: motion ? null : 0.75),
                      ),
                    Transform.scale(
                      // Breathing on the learner's turn: 1.0 <-> 1.06 every 1.6 s.
                      scale: motion && phase == MicPhase.waitingUser ? 1 + 0.06 * (1 - (2 * t - 1).abs()) : 1,
                      child: Opacity(opacity: phase == MicPhase.aiSpeaking ? 0.55 : 1, child: core),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// One wave: grows out and fades; louder voice makes it reach further.
  Widget _ring(Color color, double progress, double loud) {
    final grow = 1 + progress * (0.25 + 0.6 * loud);
    return Container(
      width: MicButton.size * grow,
      height: MicButton.size * grow,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.28 * (1 - progress) * (0.4 + 0.6 * loud)),
      ),
    );
  }
}
