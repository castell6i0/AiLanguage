// A finished quiz round, and which questions the next round asks.
import 'dart:math';

import 'grammar_question.dart';

typedef QuizAnswer = ({String id, int chosen, bool right});

class QuizAttempt {
  const QuizAttempt(this.answers);

  QuizAttempt.fromJson(List<dynamic> json)
    : answers = [
        for (final a in json.cast<Map<String, dynamic>>())
          (id: a['question_id'] as String, chosen: a['chosen'] as int, right: a['correct'] as bool),
      ];

  static const roundSize = 10;

  final List<QuizAnswer> answers;

  int get score => answers.where((a) => a.right).length;

  List<Map<String, dynamic>> toJson() => [
    for (final (:id, :chosen, :right) in answers) {'question_id': id, 'chosen': chosen, 'correct': right},
  ];
}

/// A round in random order, from questions that were not in the [recent] rounds as long as there are any.
List<GrammarQuestion> pickRound(List<GrammarQuestion> questions, List<QuizAttempt> recent, [Random? random]) {
  final seen = {
    for (final attempt in recent)
      for (final a in attempt.answers) a.id,
  };
  final shuffled = [...questions]..shuffle(random);
  return shuffled
      .where((q) => !seen.contains(q.id))
      .followedBy(shuffled.where((q) => seen.contains(q.id)))
      .take(QuizAttempt.roundSize)
      .toList();
}
