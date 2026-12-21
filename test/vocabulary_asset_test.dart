// The bundled vocabulary: topics of 20 complete, unique, English-only words that fit the `user_words` table.
import 'package:ai_language/core/widgets/constellation.dart';
import 'package:ai_language/features/vocabulary/data/vocabulary_asset.dart';
import 'package:ai_language/features/vocabulary/presentation/topic_shapes.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('vocabulary.json is complete', () async {
    final topics = await loadVocabulary(rootBundle);
    expect({for (final t in topics) t.id}, hasLength(topics.length), reason: 'no topic id twice');
    int count(LearnerLevel level) => topics.where((t) => t.level == level).expand((t) => t.words).length;
    expect(LearnerLevel.values.map(count), [200, 100, 100]);
    final words = topics.expand((t) => t.words).toList();
    expect({for (final w in words) w.key}, hasLength(400), reason: 'no word twice');
    for (final t in topics) {
      expect(t.words, hasLength(20), reason: t.id);
      final stars = StarShape.parse(topicShapes[t.id]!).points;
      expect(stars.toSet(), hasLength(t.words.length), reason: '${t.id}: one star per word, none on top of another');
      expect(stars.every((p) => p.dx <= 23 && p.dy <= 15), isTrue, reason: t.id);
    }

    const kinds = {'noun', 'verb', 'adjective', 'phrase', 'phrasal verb'};
    final vietnamese = RegExp('[àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵ]');
    for (final w in words) {
      expect(w.ipa, matches(r'^/[^/]+/$'), reason: w.word);
      expect(kinds, contains(w.partOfSpeech), reason: w.word);
      expect(w.word.length, inInclusiveRange(1, 80));
      expect(w.ipa.length, lessThanOrEqualTo(80));
      for (final s in [w.definition, w.example]) {
        expect(s.trim(), isNotEmpty, reason: w.word);
        expect(s.length, lessThanOrEqualTo(400), reason: w.word);
        expect(s.toLowerCase(), isNot(matches(vietnamese)), reason: w.word);
      }
    }
  });
}
