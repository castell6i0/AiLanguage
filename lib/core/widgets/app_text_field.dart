import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'cute_icons.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onSubmitted,
    this.enabled = true,
    this.focusNode,
    this.onRevealChanged,
  });

  final String label;
  final TextEditingController controller;
  final CuteIconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final FocusNode? focusNode;

  /// For an [obscure] field: called with true when the text is shown.
  final ValueChanged<bool>? onRevealChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _field = GlobalKey<FormFieldState<String>>();
  late bool _hidden = widget.obscure;

  void _revalidate(String _) {
    final field = _field.currentState;
    if (field != null && field.hasError) field.validate();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Space.xs, bottom: Space.sm),
          child: Text(widget.label, style: text.labelMedium?.copyWith(color: c.textSecondary)),
        ),
        TextFormField(
          key: _field,
          controller: widget.controller,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          obscureText: _hidden,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          validator: widget.validator,
          onChanged: _revalidate,
          onFieldSubmitted: widget.onSubmitted,
          autovalidateMode: AutovalidateMode.onUnfocus,
          style: text.bodyLarge,
          decoration: InputDecoration(
            prefixIcon: widget.icon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: Space.lg, right: Space.sm),
                    child: CuteIcon(widget.icon!, size: 22, color: c.textSecondary),
                  ),
            prefixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: _hidden ? context.l10n.showPassword : context.l10n.hidePassword,
                    onPressed: () {
                      setState(() => _hidden = !_hidden);
                      widget.onRevealChanged?.call(!_hidden);
                    },
                    icon: CuteIcon(
                      _hidden ? CuteIcons.eye : CuteIcons.eyeSlash,
                      size: 22,
                      color: c.textSecondary,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
