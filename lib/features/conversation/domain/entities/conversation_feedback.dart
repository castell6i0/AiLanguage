// What the AI adds to the review after a talk: more natural phrasings and words worth learning.
import '../../../words/domain/entities/word_card.dart';

typedef NaturalPhrase = ({String said, String natural});

class ConversationFeedback {
  const ConversationFeedback({required this.phrases, required this.vocab});

  ConversationFeedback.fromJson(Map<String, dynamic> j)
    : this(
        phrases: [
          for (final p in (j['phrases'] as List).cast<Map<String, dynamic>>())
            (said: p['said'] as String, natural: p['natural'] as String),
        ],
        vocab: [for (final v in (j['vocab'] as List).cast<Map<String, dynamic>>()) WordCard.fromJson(v)],
      );

  final List<NaturalPhrase> phrases;
  final List<WordCard> vocab;

  Map<String, dynamic> toJson() => {
    'phrases': [
      for (final p in phrases) {'said': p.said, 'natural': p.natural},
    ],
    'vocab': [for (final v in vocab) v.toJson()],
  };
}
