import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/uni.dart';

/// A message bubble, Messenger style: Uni's on the left with Uni's face on
/// the last one of a group, the learner's on the right. Bubbles in a group
/// share tighter corners on their joined side.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.mine, required this.child, this.first = true, this.last = true});

  final bool mine;
  final bool first;
  final bool last;
  final Widget child;

  static const _avatar = 30.0;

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
      decoration: BoxDecoration(color: mine ? c.primary : c.surfaceSoft, borderRadius: radius),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: mine ? c.onPrimary : c.textPrimary, fontSize: 16, height: 1.35),
        child: child,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: first ? Space.md : 2),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine) ...[
            SizedBox.square(
              dimension: _avatar,
              child: last ? const ExcludeSemantics(child: Uni(size: _avatar, orbit: false)) : null,
            ),
            const SizedBox(width: Space.sm),
          ],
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
  const TypingBubble({super.key, required this.label});

  final String label;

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
