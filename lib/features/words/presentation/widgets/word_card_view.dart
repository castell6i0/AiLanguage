// A word the AI suggests in a talk's review: how it sounds, what it means, and an icon to save it for flashcards.
import 'package:material_ui/material_ui.dart';

import '../../../conversation/presentation/widgets/speak_button.dart';
import '../../domain/entities/word_card.dart';
import 'save_word_button.dart';

class WordCardView extends StatelessWidget {
  const WordCardView({super.key, required this.card, required this.source});

  final WordCard card;
  final WordSource source;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(card.word, style: text.titleMedium),
              Text('${card.ipa} · ${card.partOfSpeech}', style: text.bodySmall),
              Text(card.definition, style: text.bodyMedium),
            ],
          ),
        ),
        SpeakButton(card.word),
        SaveWordButton(card: card, source: source, iconOnly: true),
      ],
    );
  }
}
