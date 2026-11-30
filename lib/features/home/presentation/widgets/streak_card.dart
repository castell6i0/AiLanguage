import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';

/// Compact streak + today's goal summary at the top of Home.
class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.streak,
    required this.done,
    required this.goal,
    required this.onTap,
  });

  final int streak;
  final int done;
  final int goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final progress = goal == 0 ? 0.0 : (done / goal).clamp(0.0, 1.0);
    final radius = BorderRadius.circular(Radii.card);
    return Semantics(
      button: true,
      child: Material(
        color: c.surface.withValues(alpha: 0.95),
        shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: c.line, width: 1.5)),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: c.sun.withValues(alpha: 0.16), shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: CuteIcon(CuteIcons.flame, size: 24, color: c.sun),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.streakDays(streak), style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(
                        '${l.dailyGoalTitle} · ${l.dailyGoalProgress(done, goal)}',
                        style: text.bodySmall?.copyWith(color: c.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: Space.sm),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: SizedBox(
                          height: 6,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) => LinearProgressIndicator(
                              value: value,
                              backgroundColor: c.primarySoft,
                              color: c.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Space.sm),
                CuteIcon(CuteIcons.caretRight, size: 18, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
