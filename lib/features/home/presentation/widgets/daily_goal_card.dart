import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/sparkle.dart';
import '../../../../l10n/l10n.dart';

class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({super.key, required this.done, required this.goal, required this.streak});

  final int done;
  final int goal;
  final int streak;

  static const _ring = 96.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return SoftCard(
      tinted: true,
      padding: const EdgeInsets.symmetric(horizontal: Space.lg + Space.xs, vertical: Space.xl),
      child: Row(
        children: [
          SizedBox.square(
            dimension: _ring,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: goal == 0 ? 0 : (done / goal).clamp(0, 1)),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CustomPaint(
                    size: const Size.square(_ring),
                    painter: _GoalRingPainter(value, track: c.surface, ink: c.primary),
                  ),
                ),
                Center(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '$done', style: text.headlineSmall),
                      TextSpan(
                        text: '/$goal',
                        style: text.titleMedium?.copyWith(color: c.textSecondary),
                      ),
                    ]),
                    style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                ),
                const Positioned(right: 2, top: 2, child: Sparkle(size: 18)),
              ],
            ),
          ),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.dailyGoalTitle, style: text.titleMedium),
                const SizedBox(height: Space.xs),
                Text(l.dailyGoalProgress(done, goal), style: text.bodyMedium),
                const SizedBox(height: Space.md),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(Radii.control),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CuteIcon(CuteIcons.flame, size: 16, color: c.sun),
                        const SizedBox(width: Space.xs),
                        Text(
                          l.streakDays(streak),
                          style: text.bodySmall?.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalRingPainter extends CustomPainter {
  _GoalRingPainter(this.progress, {required this.track, required this.ink});

  final double progress;
  final Color track;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 12.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(width / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, 0, 2 * math.pi, false, base..color = track);
    if (progress > 0) {
      canvas.drawArc(arcRect, -math.pi / 2, 2 * math.pi * progress, false, base..color = ink);
    }
  }

  @override
  bool shouldRepaint(_GoalRingPainter old) =>
      old.progress != progress || old.track != track || old.ink != ink;
}
