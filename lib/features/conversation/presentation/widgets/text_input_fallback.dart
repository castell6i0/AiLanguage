import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';
import '../mic_phase.dart';
import 'turn_dock.dart';

/// Uni and a "Write a message…" field, for when speaking isn't possible or
/// the learner prefers typing. While the field is empty its button goes back
/// to the mic.
class TextInputFallback extends StatefulWidget {
  const TextInputFallback({super.key, required this.phase, required this.onSend, this.onUseMic});

  final MicPhase phase;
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

  bool get _enabled => widget.phase == MicPhase.waitingUser;

  void _send() {
    if (!_enabled || _text.text.trim().isEmpty) return;
    widget.onSend(_text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return Row(
      children: [
        const SizedBox(width: Space.sm),
        TalkingUni(phase: widget.phase, size: 44),
        const SizedBox(width: Space.sm),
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
        ValueListenableBuilder(
          valueListenable: _text,
          builder: (context, typed, _) => typed.text.trim().isEmpty && widget.onUseMic != null
              ? IconButton(
                  tooltip: l.convUseMic,
                  onPressed: widget.onUseMic,
                  icon: CuteIcon(CuteIcons.microphone, color: c.primary),
                )
              : IconButton(
                  tooltip: l.convSend,
                  onPressed: _enabled ? _send : null,
                  icon: CuteIcon(CuteIcons.paperPlaneTilt, color: _enabled ? c.primary : c.textMuted),
                ),
        ),
      ],
    );
  }
}
