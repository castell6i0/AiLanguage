import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/uni.dart' show UniPalette, UniTone;

/// A message bubble, Messenger style: Uni's on the left, the learner's on the
/// right in the talk's sky blue. Bubbles in a group share tighter corners on
/// their joined side.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.mine,
    required this.child,
    this.first = true,
    this.last = true,
    this.avatar,
  });

  final bool mine;
  final bool first;
  final bool last;
  final Widget child;

  /// Who is speaking, at the left of the bubble's foot.
  final Widget? avatar;

  /// Dark on the sky blue, which is the same in both themes.
  static final myInk = AppColors.light.textPrimary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const big = Radius.circular(20), small = Radius.circular(6);
    final near = (top: first ? big : small, bottom: last ? big : small);
    final radius = mine
        ? BorderRadius.only(topLeft: big, bottomLeft: big, topRight: near.top, bottomRight: near.bottom)
        : BorderRadius.only(topRight: big, bottomRight: big, topLeft: near.top, bottomLeft: near.bottom);
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(color: mine ? UniPalette.of(UniTone.sky).ocean : c.surfaceSoft, borderRadius: radius),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: mine ? myInk : c.textPrimary, fontSize: 16, height: 1.35),
        child: child,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: first ? Space.md : 2),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (avatar case final who?) ...[who, const SizedBox(width: Space.sm)],
          Flexible(
            child: FractionallySizedBox(
              widthFactor: 0.82,
              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
              child: Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: bubble),
            ),
          ),
        ],
      ),
    );
  }
}

/// Uni's "typing…" bubble while the answer is on its way.
class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key, required this.label, this.avatar});

  final String label;
  final Widget? avatar;

  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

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
    final dot = context.colors.textMuted;
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: ChatBubble(
        mine: false,
        avatar: widget.avatar,
        child: SizedBox(
          height: 22,
          child: AnimatedBuilder(
            animation: _clock,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Transform.translate(
                    offset: Offset(0, -3 * math.max(0, math.sin((_clock.value - i * 0.15) * 2 * math.pi))),
                    child: Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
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
