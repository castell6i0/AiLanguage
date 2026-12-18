import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';

/// Messenger-style "Write a message…" row, for when speaking isn't possible
/// or the learner prefers typing.
class TextInputFallback extends StatefulWidget {
  const TextInputFallback({super.key, required this.enabled, required this.onSend, this.onUseMic});

  final bool enabled;
  final ValueChanged<String> onSend;

  /// Back to the mic; null when speech isn't available.
  final VoidCallback? onUseMic;

  @override
  State<TextInputFallback> createState() => _TextInputFallbackState();
}

class _TextInputFallbackState extends State<TextInputFallback> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    if (!widget.enabled || _text.text.trim().isEmpty) return;
    widget.onSend(_text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return Row(
      children: [
        if (widget.onUseMic != null)
          IconButton(
            tooltip: l.convUseMic,
            onPressed: widget.onUseMic,
            icon: CuteIcon(CuteIcons.microphone, color: c.primary),
          ),
        Expanded(
          child: TextField(
            controller: _text,
            autofocus: true,
            maxLength: 500,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              hintText: l.convTypeHint,
              counterText: '',
              isDense: true,
              filled: true,
              fillColor: c.surfaceSoft,
              contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide(color: c.primary, width: 1.5),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: l.convSend,
          onPressed: widget.enabled ? _send : null,
          icon: CuteIcon(CuteIcons.paperPlaneTilt, color: widget.enabled ? c.primary : c.textMuted),
        ),
      ],
    );
  }
}
