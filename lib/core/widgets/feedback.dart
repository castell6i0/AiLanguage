import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'cute_icons.dart';

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: size);
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: 'Ai', style: base?.copyWith(color: c.primary)),
        TextSpan(text: 'Language', style: base),
      ]),
      semanticsLabel: 'AiLanguage',
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedSize(
      duration: Motion.medium,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: Space.lg),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
                  decoration: BoxDecoration(
                    color: c.dangerSoft,
                    borderRadius: BorderRadius.circular(Radii.control),
                  ),
                  child: Row(
                    children: [
                      CuteIcon(CuteIcons.warningCircle, size: 22, color: c.onDangerSoft),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Text(
                          message!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.onDangerSoft),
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

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: Space.xs, bottom: Space.sm),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.colors.textSecondary),
      ),
    );
  }
}

/// The quiet title of a group in a list to read.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.xl, bottom: Space.xs),
    child: Semantics(
      header: true,
      child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.colors.textMuted)),
    ),
  );
}

class ChoiceOption<T> {
  const ChoiceOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final CuteIconData? icon;
}

class ChoiceGroup<T> extends StatelessWidget {
  const ChoiceGroup({super.key, required this.options, required this.selected, required this.onChanged});

  final List<ChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = Theme.of(context).textTheme.labelMedium;
    return Container(
      padding: const EdgeInsets.all(Space.xs),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: c.line, width: 1.5),
      ),
      child: Row(
        children: [
          for (final o in options)
            Expanded(
              child: Semantics(
                selected: o.value == selected,
                button: true,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Radii.card - Space.xs),
                    onTap: () => onChanged(o.value),
                    child: AnimatedContainer(
                      duration: Motion.medium,
                      curve: Curves.easeOutCubic,
                      height: 48,
                      decoration: BoxDecoration(
                        color: o.value == selected ? c.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(Radii.card - Space.xs),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (o.icon != null) ...[
                            CuteIcon(
                              o.icon!,
                              size: 20,
                              color: o.value == selected ? c.onPrimary : c.textSecondary,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              o.label,
                              overflow: TextOverflow.ellipsis,
                              style: label?.copyWith(
                                color: o.value == selected ? c.onPrimary : c.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(Space.xl), this.tinted = false});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: tinted ? c.primarySoft : c.surface,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: tinted ? Colors.transparent : c.line, width: 1.5),
      ),
      child: child,
    );
  }
}

class IconBubble extends StatelessWidget {
  const IconBubble({super.key, required this.icon, this.size = 48});

  final CuteIconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
      child: Center(
        child: CuteIcon(icon, size: size * 0.54, color: c.onPrimarySoft, backOpacity: 0.3),
      ),
    );
  }
}
