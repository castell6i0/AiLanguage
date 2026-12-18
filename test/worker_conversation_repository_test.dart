import 'dart:convert';

import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/conversation/data/worker_conversation_repository.dart';
import 'package:ai_language/features/conversation/domain/entities/chat_turn.dart';
import 'package:ai_language/features/conversation/domain/entities/scenario.dart';
import 'package:ai_language/features/conversation/domain/entities/tutor_reply.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final history = [AiTurn(Scenario.orderingCoffee.opening), const UserTurn('I wants a tea')];

  WorkerConversationRepository repo(int status, String body, {String? token, void Function(http.Request)? seen}) =>
      WorkerConversationRepository(
        baseUrl: 'http://w.test',
        token: () => token,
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
    expect((json['history'] as List).map((t) => (t as Map)['role']), ['ai', 'user']);
    final reply = (r as Ok<TutorReply>).value;
    expect(reply.corrections.single.noteVi, 'I + động từ nguyên mẫu');
    expect(reply.reply, 'Hot or iced?');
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
    expect((await fail(502) as AiFailure).code, AiErrorCode.badResponse);
    expect((await fail(200, 'not json') as AiFailure).code, AiErrorCode.badResponse);
    expect((await fail(200, '{"reply": 3}') as AiFailure).code, AiErrorCode.badResponse);
  });
}
