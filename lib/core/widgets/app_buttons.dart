import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'cute_icons.dart';

enum ButtonTone { primary, secondary, danger }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = ButtonTone.primary,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final CuteIconData? icon;
  final ButtonTone tone;
  final bool busy;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (widget.tone) {
      ButtonTone.primary => (c.primary, c.onPrimary),
      ButtonTone.secondary => (c.primarySoft, c.onPrimarySoft),
      ButtonTone.danger => (c.dangerSoft, c.onDangerSoft),
    };
    final enabled = widget.onPressed != null && !widget.busy;
    final label = Theme.of(context).textTheme.labelLarge?.copyWith(color: fg);

    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: Motion.quick,
        curve: Curves.easeOut,
        child: Material(
          color: enabled || widget.busy ? bg : bg.withValues(alpha: 0.5),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? widget.onPressed : null,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            overlayColor: WidgetStateProperty.resolveWith(
              (s) => fg.withValues(alpha: s.contains(WidgetState.pressed) ? 0.14 : 0.08),
            ),
            child: SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.busy)
                      SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
                      )
                    else if (widget.icon != null)
                      CuteIcon(widget.icon!, size: 22, color: fg),
                    if (widget.busy || widget.icon != null) const SizedBox(width: 10),
                    Flexible(
                      child: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.label, style: label)),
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

class AppLinkButton extends StatelessWidget {
  const AppLinkButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: c.onPrimarySoft,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        shape: const StadiumBorder(),
        textStyle: Theme.of(context).textTheme.labelLarge,
      ),
      child: Text(label),
    );
  }
}

class RoundIconButton extends StatefulWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor,
    this.child,
    this.plain = false,
  });

  final CuteIconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Widget? child;

  /// No circle around the icon.
  final bool plain;

  @override
  State<RoundIconButton> createState() => _RoundIconButtonState();
}

class _RoundIconButtonState extends State<RoundIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = CircleBorder(side: widget.plain ? BorderSide.none : BorderSide(color: c.line, width: 1.5));
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        excludeSemantics: true,
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1,
          duration: Motion.quick,
          curve: Curves.easeOut,
          child: Material(
            color: widget.plain ? Colors.transparent : c.surface,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              customBorder: shape,
              onHighlightChanged: (v) => setState(() => _pressed = v),
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: widget.child ??
                      CuteIcon(widget.icon, size: 24, color: widget.iconColor ?? c.textPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
