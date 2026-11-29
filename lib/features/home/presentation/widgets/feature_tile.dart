import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../l10n/l10n.dart';
import '../learning_feature.dart';

class FeatureTile extends StatefulWidget {
  const FeatureTile({super.key, required this.feature, required this.onTap, this.wide = false});

  final LearningFeature feature;
  final VoidCallback onTap;
  final bool wide;

  @override
  State<FeatureTile> createState() => _FeatureTileState();
}

class _FeatureTileState extends State<FeatureTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.card),
      side: BorderSide(color: c.line, width: 1.5),
    );
    final title = Text(widget.feature.title(l), style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis);
    final hint = Text(widget.feature.hint(l), style: text.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis);
    final badge = _SoonBadge(label: l.comingSoon);

    return Semantics(
      button: true,
      label: '${widget.feature.title(l)}, ${widget.feature.hint(l)}, ${l.comingSoon}',
      excludeSemantics: true,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: Motion.quick,
        curve: Curves.easeOut,
        child: Material(
          color: c.surface,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: widget.wide
                  ? Row(
                      children: [
                        IconBubble(icon: widget.feature.icon, size: 56),
                        const SizedBox(width: Space.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [title, const SizedBox(height: 2), hint],
                          ),
                        ),
                        const SizedBox(width: Space.sm),
                        badge,
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [IconBubble(icon: widget.feature.icon), const Spacer(), badge],
                        ),
                        const SizedBox(height: Space.md),
                        title,
                        const SizedBox(height: 2),
                        hint,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SoonBadge extends StatelessWidget {
  const _SoonBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
      decoration: BoxDecoration(color: c.surfaceSoft, borderRadius: BorderRadius.circular(Space.md)),
      child: Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12)),
    );
  }
}
