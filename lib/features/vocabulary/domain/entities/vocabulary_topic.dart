// A topic of the vocabulary file and its words.
import '../../../profile/domain/entities/user_profile.dart';
import '../../../words/domain/entities/word_card.dart';

class VocabularyTopic {
  const VocabularyTopic({required this.id, required this.title, required this.level, required this.words});

  VocabularyTopic.fromJson(Map<String, dynamic> j)
    : this(
        id: j['id'] as String,
        title: j['title'] as String,
        level: LearnerLevel.values.byName(j['level'] as String),
        words: [for (final w in (j['words'] as List).cast<Map<String, dynamic>>()) WordCard.fromJson(w)],
      );

  final String id;
  final String title;
  final LearnerLevel level;
  final List<WordCard> words;
}
