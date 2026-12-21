// Reads the vocabulary that ships with the app, so it works offline and in both backends.
import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/entities/vocabulary_topic.dart';

Future<List<VocabularyTopic>> loadVocabulary(AssetBundle bundle) async {
  final topics = jsonDecode(await bundle.loadString('assets/content/vocabulary.json')) as List;
  return [for (final t in topics.cast<Map<String, dynamic>>()) VocabularyTopic.fromJson(t)];
}
