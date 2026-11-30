import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../learning_feature.dart';

extension LearningFeatureBook on LearningFeature {
  /// Cover color of the feature's book on Uni's shelf (art color, both themes).
  Color get bookColor => switch (this) {
        LearningFeature.vocabulary => const Color(0xFF7152E6),
        LearningFeature.flashcards => const Color(0xFF2E9C7B),
        LearningFeature.grammar => const Color(0xFFDD7F2A),
        LearningFeature.progress => const Color(0xFFCB4D79),
        LearningFeature.conversation => const Color(0xFF4A72D9),
      };
}

/// One tappable book on Uni's shelf, with a round "···" bubble above it
/// telling the user it opens something. The bubble hops whenever [hopTick]
/// changes (Uni just asked what to practise).
class ShelfBook extends StatefulWidget {
  const ShelfBook({
    super.key,
    required this.feature,
    required this.width,
    required this.height,
    required this.onTap,
    this.hopTick = 0,
    this.hopDelay = Duration.zero,
  });

  /// Space above the book reserved for the "···" bubble.
  static const bubbleSpace = 30.0;

  /// Side padding added to the tap target around the cover.
  static const sidePad = 4.0;

  final LearningFeature feature;
  final double width;
  final double height;
  final VoidCallback onTap;
  final int hopTick;
  final Duration hopDelay;

  @override
  State<ShelfBook> createState() => _ShelfBookState();
}

class _ShelfBookState extends State<ShelfBook> with SingleTickerProviderStateMixin {
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  );
  Timer? _delay;
  bool _pressed = false;
  bool _hover = false;

  @override
  void didUpdateWidget(ShelfBook old) {
    super.didUpdateWidget(old);
    if (old.hopTick != widget.hopTick && MotionScope.of(context)) {
      _delay?.cancel();
      _delay = Timer(widget.hopDelay, () {
        if (mounted) _hop.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = widget.feature.title(l);
    final lift = _pressed ? 0.0 : (_hover ? -4.0 : 0.0);
    return Semantics(
      button: true,
      label: '$title. ${widget.feature.hint(l)}',
      excludeSemantics: true,
      child: Tooltip(
        message: title,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ShelfBook.sidePad),
              child: SizedBox(
                width: widget.width,
                height: widget.height + ShelfBook.bubbleSpace,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    AnimatedSlide(
                      duration: const Duration(milliseconds: 140),
                      offset: Offset(0, lift / widget.height),
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 120),
                        scale: _pressed ? 0.94 : 1,
                        alignment: Alignment.bottomCenter,
                        child: _BookSpine(feature: widget.feature, width: widget.width, height: widget.height),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      child: AnimatedBuilder(
                        animation: _hop,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(0, -8 * math.sin(_hop.value * 2 * math.pi).abs() + lift),
                          child: child,
                        ),
                        child: const _DotsBubble(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A book standing on the shelf, spine facing out.
class _BookSpine extends StatelessWidget {
  const _BookSpine({required this.feature, required this.width, required this.height});

  final LearningFeature feature;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = feature.bookColor;
    final band = Container(height: 3, color: const Color(0xFFFFE6A8).withValues(alpha: 0.85));
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(3)),
        border: Border.all(color: UniPalette.outline, width: 2),
      ),
      child: Column(
        children: [
          SizedBox(height: height * 0.1),
          band,
          const Spacer(),
          CuteIcon(
            feature.icon,
            size: math.min(24, width * 0.56),
            color: const Color(0xFFFFFFFF),
            backOpacity: 0.35,
          ),
          const Spacer(),
          band,
          SizedBox(height: height * 0.08),
        ],
      ),
    );
  }
}

/// The round "···" marker that says "tap me".
class _DotsBubble extends StatelessWidget {
  const _DotsBubble();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: c.surface,
        shape: BoxShape.circle,
        border: Border.all(color: c.primary, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 2.5),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
            ),
          ],
        ],
      ),
    );
  }
}
