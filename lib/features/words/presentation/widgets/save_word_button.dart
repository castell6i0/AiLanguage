// Saves a word for flashcards, once: a full button, or only an icon in a list.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/constellation.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/word_card.dart';
import '../saved_words_providers.dart';

class SaveWordButton extends ConsumerStatefulWidget {
  const SaveWordButton({super.key, required this.card, required this.source, this.iconOnly = false});

  final WordCard card;
  final WordSource source;
  final bool iconOnly;

  @override
  ConsumerState<SaveWordButton> createState() => _SaveWordButtonState();
}

class _SaveWordButtonState extends ConsumerState<SaveWordButton> {
  var _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final result = await ref.read(saveWordProvider)(widget.card, widget.source);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failure(f)))),
      (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final saved = ref.watch(savedWordKeysProvider).value?.contains(widget.card.key) ?? false;
    final label = saved ? l.wordSaved : l.wordSave;
    if (widget.iconOnly) {
      return RoundIconButton(
        plain: true,
        icon: CuteIcons.cards,
        tooltip: label,
        onPressed: saved || _busy ? null : _save,
        child: saved ? const WordStar(lit: true, size: 20) : null,
      );
    }
    return AppButton(
      label: label,
      icon: saved ? CuteIcons.check : CuteIcons.cards,
      tone: saved ? ButtonTone.secondary : ButtonTone.primary,
      busy: _busy,
      onPressed: saved ? null : _save,
    );
  }
}
