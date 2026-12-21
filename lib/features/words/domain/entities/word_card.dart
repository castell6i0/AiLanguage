// A word to learn with its English meaning, as the vocabulary file, the AI feedback and the saved words all store it.
import 'package:flutter/foundation.dart';

enum WordSource { vocab, feedback }

@immutable
class WordCard {
  const WordCard({
    required this.word,
    required this.ipa,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
  });

  WordCard.fromJson(Map<String, dynamic> j)
    : this(
        word: j['word'] as String,
        ipa: j['ipa'] as String,
        partOfSpeech: j['part_of_speech'] as String,
        definition: j['definition'] as String,
        example: j['example'] as String,
      );

  final String word;
  final String ipa;
  final String partOfSpeech;
  final String definition;
  final String example;

  /// The same word in any case is saved once.
  String get key => word.toLowerCase();

  /// The word as the example writes it: "commutes" for "commute".
  String? get usedInExample => RegExp('\\b${RegExp.escape(word)}\\w*', caseSensitive: false).stringMatch(example);

  Map<String, dynamic> toJson() => {
    'word': word,
    'ipa': ipa,
    'part_of_speech': partOfSpeech,
    'definition': definition,
    'example': example,
  };
}
