// Reads the grammar questions that ship with the app, so the quiz works offline and in both backends.
import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/entities/grammar_question.dart';

Future<List<GrammarQuestion>> loadGrammar(AssetBundle bundle) async {
  final questions = jsonDecode(await bundle.loadString('assets/content/grammar.json')) as List;
  return [for (final q in questions.cast<Map<String, dynamic>>()) GrammarQuestion.fromJson(q)];
}
