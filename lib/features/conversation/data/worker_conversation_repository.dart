import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../domain/entities/chat_turn.dart';
import '../domain/entities/correction.dart';
import '../domain/entities/scenario.dart';
import '../domain/entities/tutor_reply.dart';
import '../domain/repositories/conversation_repository.dart';

/// Uni with real AI: the app's Cloudflare Worker, which calls Gemini.
/// The Gemini key lives only in the Worker; the app sends the user's Supabase token.
class WorkerConversationRepository implements ConversationRepository {
  WorkerConversationRepository({required this.baseUrl, required this.token, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;

  /// The signed-in user's access token, or null in local dev (Worker with DEV_SKIP_AUTH).
  final String? Function() token;
  final http.Client _client;

  @override
  Future<Result<TutorReply>> reply(Scenario scenario, List<ChatTurn> history) async {
    final t = token();
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/v1/chat'),
            headers: {'Content-Type': 'application/json', 'Authorization': ?(t == null ? null : 'Bearer $t')},
            body: jsonEncode({
              'scenario': scenario.id,
              'level': 'beginner',
              'history': [
                for (final turn in history) {'role': turn is AiTurn ? 'ai' : 'user', 'text': turn.text},
              ],
            }),
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) debugPrint('worker ${res.statusCode}: ${res.body}');
      return switch (res.statusCode) {
        200 => Ok(parseTutorReply(utf8.decode(res.bodyBytes))),
        401 => const Err(AiFailure(AiErrorCode.unauthorized)),
        429 => const Err(AiFailure(AiErrorCode.quota)),
        _ => Err(AiFailure(AiErrorCode.badResponse, 'worker ${res.statusCode}')),
      };
    } on FormatException catch (e) {
      return Err(AiFailure(AiErrorCode.badResponse, e.message));
    } on TypeError catch (e) {
      return Err(AiFailure(AiErrorCode.badResponse, '$e'));
    } on TimeoutException {
      return const Err(NetworkFailure());
    } on http.ClientException catch (e) {
      return Err(NetworkFailure(e.message));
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
