// Quiz rounds for local mode: the latest ones of each user as JSON in shared_preferences, newest first.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/quiz_attempt.dart';
import '../domain/repositories/quiz_repository.dart';

class LocalQuizRepository implements QuizRepository {
  LocalQuizRepository(this._prefs, String uid) : _key = 'localQuiz.$uid';

  static const _kept = 20;

  final SharedPreferences _prefs;
  final String _key;

  List<QuizAttempt> _read() {
    try {
      return [for (final a in jsonDecode(_prefs.getString(_key) ?? '[]') as List) QuizAttempt.fromJson(a as List)];
    } catch (e) {
      // Unreadable data starts over, so the next round writes a clean copy.
      debugPrint('localQuiz: $e');
      return [];
    }
  }

  @override
  Future<Result<void>> save(QuizAttempt attempt) => guard(() async {
    await _prefs.setString(_key, jsonEncode([attempt, ..._read()].take(_kept).toList()));
  }, (e) => DataFailure(e.toString()));

  @override
  Future<Result<List<QuizAttempt>>> recent(int count) async => Ok(_read().take(count).toList());
}
