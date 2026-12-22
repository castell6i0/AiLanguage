import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../domain/entities/chat_turn.dart';
import '../domain/entities/conversation_feedback.dart';
import '../domain/entities/correction.dart';
import '../domain/entities/scenario.dart';
import '../domain/entities/tutor_reply.dart';
import '../domain/repositories/conversation_repository.dart';

/// Uni with real AI: the app's Cloudflare Worker, which calls Gemini.
/// The Gemini key lives only in the Worker; the app sends the user's Supabase token.
class WorkerConversationRepository implements ConversationRepository {
  WorkerConversationRepository({required this.baseUrl, required this.token, required this.level, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;

  /// The signed-in user's access token, or null in local dev (Worker with DEV_SKIP_AUTH).
  final String? Function() token;
  final LearnerLevel Function() level;
  final http.Client _client;

  @override
  Future<Result<TutorReply>> reply(Scenario scenario, List<ChatTurn> history) =>
      _post('/v1/chat', scenario, history, parseTutorReply);

  @override
  Future<Result<ConversationFeedback>> review(Scenario scenario, List<ChatTurn> history) =>
      _post('/v1/feedback', scenario, history, (body) {
        final feedback = ConversationFeedback.fromJson(jsonDecode(body) as Map<String, dynamic>);
        if (feedback.phrases.isEmpty && feedback.vocab.isEmpty) throw const FormatException('empty feedback');
        return feedback;
      });

  Future<Result<T>> _post<T>(
    String path,
    Scenario scenario,
    List<ChatTurn> history,
    T Function(String body) parse,
  ) async {
    final t = token();
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {'Content-Type': 'application/json', 'Authorization': ?(t == null ? null : 'Bearer $t')},
            body: jsonEncode({
              'scenario': scenario.id,
              'level': level().name,
              'history': [
                for (final turn in history) {'role': turn is AiTurn ? 'ai' : 'user', 'text': turn.text},
              ],
            }),
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) debugPrint('worker ${res.statusCode}: ${res.body}');
      final Result<T> result = switch (res.statusCode) {
        200 => Ok(parse(utf8.decode(res.bodyBytes))),
        401 => const Err(AiFailure(AiErrorCode.unauthorized)),
        429 => Err(AiFailure(res.body.contains('daily_limit') ? AiErrorCode.dailyLimit : AiErrorCode.quota)),
        _ => Err(AiFailure(AiErrorCode.badResponse, 'worker ${res.statusCode}')),
      };
      return result;
    } on FormatException catch (e) {
      return Err(AiFailure(AiErrorCode.badResponse, e.message));
    } on TypeError catch (e) {
      return Err(AiFailure(AiErrorCode.badResponse, '$e'));
    } on Exception catch (e) {
      // Not only ClientException: a TLS error or a timeout must end the wait too.
      return Err(NetworkFailure('$e'));
    }
  }
}

/// The Worker's JSON (snake_case) as a [TutorReply]. Throws on a bad shape.
TutorReply parseTutorReply(String body) {
  final j = jsonDecode(body) as Map<String, dynamic>;
  return TutorReply(
    corrections: [
      for (final c in j['corrections'] as List)
        Correction(wrong: (c as Map)['wrong'] as String, fix: c['fix'] as String, noteVi: c['note_vi'] as String),
    ],
    corrected: j['corrected'] as String,
    recast: j['recast'] as String?,
    reply: j['reply'] as String,
  );
}
