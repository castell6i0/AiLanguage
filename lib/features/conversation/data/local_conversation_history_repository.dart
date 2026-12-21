// Finished talks for local mode: the latest ones per user, in shared_preferences.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/conversation_feedback.dart';
import '../domain/entities/talk.dart';
import '../domain/repositories/conversation_history_repository.dart';
import 'talk_mapper.dart';

class LocalConversationHistoryRepository implements ConversationHistoryRepository {
  LocalConversationHistoryRepository(this._prefs, String uid) : _key = 'localConversations.$uid';

  static const maxTalks = 20;

  final SharedPreferences _prefs;
  final String _key;

  @override
  Future<Result<void>> save(Talk talk, ConversationFeedback feedback) => guard(() async {
    final talks = [
      jsonEncode({...talkToJson(talk, feedback), 'created_at': DateTime.now().toUtc().toIso8601String()}),
      ...?_prefs.getStringList(_key),
    ];
    await _prefs.setStringList(_key, talks.take(maxTalks).toList());
  }, (e) => DataFailure(e.toString()));
}
