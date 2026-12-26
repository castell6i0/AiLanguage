import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// A message with its speaker at the top, on the side the bubble's sharp corner points to: Uni on the left in an
/// outlined bubble, the learner on the right in a filled one.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.mine, required this.child, this.avatar});

  static const avatarSize = 36.0;

  /// Uni's outline, from purple to blue in both themes.
  static const edge = LinearGradient(colors: [Color(0xFFA855E8), Color(0xFF5E6BF0)]);

  final bool mine;
  final Widget child;

  /// Who is speaking. Null on a further bubble of the same turn, which keeps its place empty.
  final Widget? avatar;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const round = Radius.circular(22), tip = Radius.circular(4);
    final shape = BorderRadius.only(
      topLeft: mine ? round : tip,
      topRight: mine ? tip : round,
      bottomLeft: round,
      bottomRight: round,
    );
    const line = 1.5;
    final body = Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
      decoration: BoxDecoration(
        color: mine ? c.primarySoft : c.surface,
        borderRadius: mine ? shape : shape - BorderRadius.circular(line),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: c.textPrimary, fontSize: 16, height: 1.5),
        child: child,
      ),
    );
    final side = mine ? Alignment.topRight : Alignment.topLeft;
    final row = [
      SizedBox.square(dimension: avatarSize, child: avatar),
      const SizedBox(width: Space.sm),
      Expanded(
        child: FractionallySizedBox(
          widthFactor: 0.9,
          alignment: side,
          child: Align(
            alignment: side,
            child: mine
                ? body
                : Container(
                    padding: const EdgeInsets.all(line),
                    decoration: BoxDecoration(gradient: edge, borderRadius: shape),
                    child: body,
                  ),
          ),
        ),
      ),
    ];
    return Padding(
      padding: EdgeInsets.only(top: avatar == null ? Space.sm : Space.lg),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: mine ? row.reversed.toList() : row),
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
          height: 24,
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
