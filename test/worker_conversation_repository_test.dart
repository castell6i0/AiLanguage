import 'dart:convert';
import 'dart:io';

import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/conversation/data/worker_conversation_repository.dart';
import 'package:ai_language/features/conversation/domain/entities/chat_turn.dart';
import 'package:ai_language/features/conversation/domain/entities/conversation_feedback.dart';
import 'package:ai_language/features/conversation/domain/entities/scenario.dart';
import 'package:ai_language/features/conversation/domain/entities/tutor_reply.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final history = [AiTurn(Scenario.orderingCoffee.opening), const UserTurn('I wants a tea')];

  WorkerConversationRepository repo(int status, String body, {String? token, void Function(http.Request)? seen}) =>
      WorkerConversationRepository(
        baseUrl: 'http://w.test',
        token: () => token,
        level: () => LearnerLevel.advanced,
        client: MockClient((req) async {
          seen?.call(req);
          return http.Response.bytes(utf8.encode(body), status);
        }),
      );

  test('sends scenario, roles and token; reads the reply', () async {
    late http.Request sent;
    const body =
        '{"corrections":[{"wrong":"I wants","fix":"I want","note_vi":"I + động từ nguyên mẫu"}],'
        '"corrected":"I want a tea","recast":"So you mean: \\"I want a tea\\"?","reply":"Hot or iced?"}';
    final r = await repo(200, body, token: 'abc', seen: (q) => sent = q).reply(Scenario.orderingCoffee, history);

    expect(sent.url.toString(), 'http://w.test/v1/chat');
    expect(sent.headers['Authorization'], 'Bearer abc');
    final json = jsonDecode(sent.body) as Map;
    expect(json['scenario'], 'ordering_coffee');
    expect(json['level'], 'advanced');
    expect((json['history'] as List).map((t) => (t as Map)['role']), ['ai', 'user']);
    final reply = (r as Ok<TutorReply>).value;
    expect(reply.corrections.single.noteVi, 'I + động từ nguyên mẫu');
    expect(reply.reply, 'Hot or iced?');
  });

  test('review asks /v1/feedback and reads phrases and words', () async {
    late http.Request sent;
    const body =
        '{"phrases":[{"said":"I wants a tea","natural":"Could I get a tea?"}],'
        '"vocab":[{"word":"iced","ipa":"/aɪst/","part_of_speech":"adjective","definition":"With ice.","example":"Iced tea."}]}';
    final r = await repo(200, body, seen: (q) => sent = q).review(Scenario.orderingCoffee, history);
    expect(sent.url.toString(), 'http://w.test/v1/feedback');
    expect((jsonDecode(sent.body) as Map)['level'], 'advanced');
    final feedback = (r as Ok<ConversationFeedback>).value;
    expect(feedback.phrases.single.natural, 'Could I get a tea?');
    expect(feedback.vocab.single.ipa, '/aɪst/');

    for (final broken in ['{"phrases":[]}', '{"phrases":[],"vocab":[]}']) {
      final bad = await repo(200, broken).review(Scenario.orderingCoffee, history);
      expect(((bad as Err).failure as AiFailure).code, AiErrorCode.badResponse, reason: broken);
    }
  });

  test('any network error ends the wait, a TLS one too', () async {
    for (final error in [http.ClientException('gone'), const HandshakeException('captive portal')]) {
      final broken = WorkerConversationRepository(
        baseUrl: 'http://w.test',
        token: () => null,
        level: () => LearnerLevel.beginner,
        client: MockClient((_) async => throw error),
      );
      final reply = await broken.reply(Scenario.orderingCoffee, history);
      expect((reply as Err).failure, isA<NetworkFailure>(), reason: '$error');
      final review = await broken.review(Scenario.orderingCoffee, history);
      expect((review as Err).failure, isA<NetworkFailure>(), reason: '$error');
    }
  });

  test('no token: no Authorization header', () async {
    late http.Request sent;
    await repo(401, '{}', seen: (q) => sent = q).reply(Scenario.freeTalk, history);
    expect(sent.headers.containsKey('Authorization'), isFalse);
  });

  test('status codes become AI failures', () async {
    Future<Failure> fail(int status, [String body = '{}']) async =>
        ((await repo(status, body).reply(Scenario.freeTalk, history)) as Err).failure;
    expect((await fail(401) as AiFailure).code, AiErrorCode.unauthorized);
    expect((await fail(429) as AiFailure).code, AiErrorCode.quota);
    expect((await fail(429, '{"error":"daily_limit"}') as AiFailure).code, AiErrorCode.dailyLimit);
    expect((await fail(502) as AiFailure).code, AiErrorCode.badResponse);
    expect((await fail(200, 'not json') as AiFailure).code, AiErrorCode.badResponse);
    expect((await fail(200, '{"reply": 3}') as AiFailure).code, AiErrorCode.badResponse);
  });
}
