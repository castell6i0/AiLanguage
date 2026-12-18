import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/chat_turn.dart';
import '../entities/scenario.dart';
import '../entities/tutor_reply.dart';
import '../repositories/conversation_repository.dart';

typedef SendUserTurnParams = ({Scenario scenario, List<ChatTurn> history});

/// Asks Uni for an answer. Keeps the same limits the Worker enforces, so a
/// bad turn fails here instead of costing a request.
class SendUserTurn extends UseCase<TutorReply, SendUserTurnParams> {
  const SendUserTurn(this._repository);

  static const maxTurns = 20;
  static const maxChars = 500;

  final ConversationRepository _repository;

  @override
  Future<Result<TutorReply>> call(SendUserTurnParams params) async {
    final history = params.history;
    if (history.isEmpty || history.last is! UserTurn || history.last.text.trim().isEmpty) {
      return const Err(DataFailure('last turn must be a non-empty user turn'));
    }
    final recent = [
      for (final t in history.skip(history.length > maxTurns ? history.length - maxTurns : 0))
        t.text.length > maxChars ? _clip(t) : t,
    ];
    return _repository.reply(params.scenario, recent);
  }

  static ChatTurn _clip(ChatTurn t) => switch (t) {
        AiTurn() => AiTurn(t.text.substring(0, maxChars)),
        UserTurn() => UserTurn(t.text.substring(0, maxChars)),
      };
}
