import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';

/// Streak and today's goal in a small pill on Home's top row. With little
/// room it shows only the streak.
class StreakPill extends StatelessWidget {
  const StreakPill({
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

  static const pillKey = ValueKey('home-streak');

  /// Below this width only the flame and the day count show.
  static const _compactBelow = 150.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme.labelMedium;
    final progress = goal == 0 ? 0.0 : (done / goal).clamp(0.0, 1.0);
    const shape = StadiumBorder();

    return Semantics(
      button: true,
      label: '${l.streakDays(streak)}. ${l.dailyGoalTitle}: ${l.dailyGoalProgress(done, goal)}',
      hint: l.openProgress,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: l.openProgress,
        // The pill is 40 high; the row's full 48 still takes the tap.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: LayoutBuilder(
              builder: (context, box) {
                final compact = box.maxWidth < _compactBelow;
                return Material(
                  key: pillKey,
                  color: c.surface.withValues(alpha: 0.92),
                  shape: StadiumBorder(side: BorderSide(color: c.line, width: 1.5)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    customBorder: shape,
                    child: SizedBox(
                      height: 40,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.md),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CuteIcon(CuteIcons.flame, size: 20, color: streak > 0 ? c.sun : c.textMuted),
                              const SizedBox(width: 6),
                              Text(l.streakShort(streak), style: text?.copyWith(color: c.textPrimary)),
                              if (!compact) ...[
                                const SizedBox(width: Space.sm),
                                SizedBox(width: 1, height: 16, child: ColoredBox(color: c.line)),
                                const SizedBox(width: Space.sm),
                                SizedBox.square(
                                  dimension: 16,
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0, end: progress),
                                    duration: const Duration(milliseconds: 900),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, value, _) => CircularProgressIndicator(
                                      value: value,
                                      strokeWidth: 2.5,
                                      color: c.primary,
                                      backgroundColor: c.primarySoft,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text('$done/$goal', style: text?.copyWith(color: c.textSecondary)),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
