// The bottom of the chat: Uni on the left, the mic on the right, and a star on the line between them at whoever's turn it is.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/constellation.dart';
import '../../../../core/widgets/uni.dart';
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
    final turn = switch (phase) {
      MicPhase.aiSpeaking => Alignment.centerLeft,
      MicPhase.waitingUser || MicPhase.listening => Alignment.centerRight,
      _ => Alignment.center,
    };
    return Row(
      children: [
        TalkingUni(phase: phase, size: 72),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  height: 28,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _Signal(phase: phase, level: level),
                      AnimatedAlign(
                        alignment: turn,
                        duration: MotionScope.of(context) ? Motion.medium : Duration.zero,
                        curve: Curves.easeOutCubic,
                        child: const WordStar(lit: true, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w600, color: context.colors.textSecondary),
                ),
              ),
              AppLinkButton(label: l.convUseKeyboard, onPressed: onKeyboard),
            ],
          ),
        ),
        const SizedBox(width: Space.sm),
        MicButton(phase: phase, preparing: preparing, onPressed: onMic, label: hint),
      ],
    );
  }
}

/// Uni in the talk: cheerful while speaking, eyes shut while thinking, worried when something failed.
class TalkingUni extends StatelessWidget {
  const TalkingUni({super.key, required this.phase, required this.size});

  final MicPhase phase;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Uni(
      size: size,
      orbit: false,
      mood: phase.busy ? UniMood.sleepy : UniMood.happy,
      face: UniFace(joy: phase == MicPhase.aiSpeaking ? 0.6 : 0, sorrow: phase == MicPhase.error ? 0.6 : 0),
    ),
  );
}

/// The line between Uni and the mic: it ripples from whoever is speaking.
class _Signal extends StatefulWidget {
  const _Signal({required this.phase, required this.level});

  final MicPhase phase;
  final Stream<double> level;

  @override
  State<_Signal> createState() => _SignalState();
}

class _SignalState extends State<_Signal> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  bool get _voiced => widget.phase == MicPhase.aiSpeaking || widget.phase == MicPhase.listening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(_Signal old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    if (!_voiced || !MotionScope.of(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fromMic = widget.phase == MicPhase.listening;
    return StreamBuilder<double>(
      stream: fromMic ? widget.level : null,
      builder: (context, level) => CustomPaint(
        painter: _SignalPainter(
          clock: _clock,
          color: !_voiced ? c.textMuted.withValues(alpha: 0.42) : (fromMic ? c.danger : c.primary),
          height: !_voiced || !MotionScope.of(context) ? 0 : (fromMic ? 2 + 8 * (level.data ?? 0).clamp(0, 1) : 8),
          fromMic: fromMic,
        ),
      ),
    );
  }
}

class _SignalPainter extends CustomPainter {
  _SignalPainter({required this.clock, required this.color, required this.height, required this.fromMic})
    : super(repaint: clock);

  final Animation<double> clock;
  final Color color;
  final double height;

  /// Tallest at the mic's end instead of Uni's.
  final bool fromMic;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, y = size.height / 2;
    final line = Path()..moveTo(0, y);
    for (var x = 2.0; x <= w; x += 2) {
      final near = fromMic ? x / w : 1 - x / w;
      final away = fromMic ? w - x : x;
      line.lineTo(x, y + height * near * math.sin(away * 0.33 - 2 * math.pi * clock.value));
    }
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_SignalPainter old) => old.color != color || old.height != height || old.fromMic != fromMic;
}
