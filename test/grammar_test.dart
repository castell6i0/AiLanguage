// The bundled grammar questions, which ones a round picks, and how finished rounds are kept.
import 'dart:convert';
import 'dart:math';

import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/grammar/data/grammar_asset.dart';
import 'package:ai_language/features/grammar/data/local_quiz_repository.dart';
import 'package:ai_language/features/grammar/domain/entities/grammar_question.dart';
import 'package:ai_language/features/grammar/domain/entities/quiz_attempt.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

QuizAttempt _attempt(Iterable<String> ids) => QuizAttempt([for (final id in ids) (id: id, chosen: 0, right: true)]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('grammar.json is complete', () async {
    final questions = await loadGrammar(rootBundle);
    expect(questions, hasLength(50));
    expect({for (final q in questions) q.id}, hasLength(50), reason: 'no id twice');
    expect({for (final q in questions) q.question}, hasLength(50), reason: 'no question twice');
    final vietnamese = RegExp('[àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵ]');
    for (final q in questions) {
      expect(GrammarQuestion.blank.allMatches(q.question), hasLength(1), reason: q.id);
      expect(q.options.toSet(), hasLength(4), reason: q.id);
      expect(q.answer, inInclusiveRange(0, 3), reason: q.id);
      expect('${q.question} ${q.options.join(' ')}'.toLowerCase(), isNot(matches(vietnamese)), reason: q.id);
      expect(q.explanationVi.toLowerCase(), matches(vietnamese), reason: q.id);
      expect(q.explanationVi.split(' ').length, lessThan(30), reason: q.id);
    }
    for (var i = 0; i < 4; i++) {
      expect(questions.where((q) => q.answer == i).length, greaterThan(9), reason: 'no favorite place for the answer');
    }
    final raw = jsonDecode(await rootBundle.loadString('assets/content/grammar.json')) as List;
    final topics = [for (final q in raw) (q as Map)['topic'] as String];
    for (final topic in topics.toSet()) {
      expect(topics.where((t) => t == topic).length, greaterThan(5), reason: topic);
    }
  });

  test('four rounds in a row share no question, then the oldest ones come back', () async {
    final questions = await loadGrammar(rootBundle);
    final rounds = <QuizAttempt>[];
    for (var i = 0; i < 8; i++) {
      final round = pickRound(questions, rounds.take(3).toList(), Random(i)).map((q) => q.id).toSet();
      expect(round, hasLength(10));
      final before = {for (final r in rounds.take(3)) ...r.answers.map((a) => a.id)};
      expect(round.intersection(before), isEmpty);
      rounds.insert(0, _attempt(round));
    }
    final all = _attempt(questions.map((q) => q.id));
    expect(pickRound(questions, [all]), hasLength(10), reason: 'nothing new left still makes a round');
  });

  test('rounds come back newest first, per user, and unreadable data starts over', () async {
    SharedPreferences.setMockInitialValues({'localQuiz.u2': '[[{"oops'});
    final p = await SharedPreferences.getInstance();
    Future<List<QuizAttempt>> recent(String uid) async =>
        (await LocalQuizRepository(p, uid).recent(3) as Ok<List<QuizAttempt>>).value;

    final repo = LocalQuizRepository(p, 'u1');
    await repo.save(const QuizAttempt([(id: 'a', chosen: 2, right: true), (id: 'b', chosen: 1, right: false)]));
    for (final id in ['c', 'd', 'e']) {
      await repo.save(_attempt([id]));
    }
    expect([for (final r in await recent('u1')) r.answers.first.id], ['e', 'd', 'c']);
    final first = (await repo.recent(4) as Ok<List<QuizAttempt>>).value.last;
    expect(first.answers, const [(id: 'a', chosen: 2, right: true), (id: 'b', chosen: 1, right: false)]);
    expect(first.score, 1);

    expect(await recent('u2'), isEmpty);
    await LocalQuizRepository(p, 'u2').save(_attempt(['x']));
    expect(await recent('u2'), hasLength(1));
  });
}
