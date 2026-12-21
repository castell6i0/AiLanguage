import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/chat_turn.dart';
import '../entities/talk.dart';
import '../entities/tutor_reply.dart';
import '../repositories/conversation_repository.dart';

/// Asks Uni for an answer. Keeps the same limits the Worker enforces, so a
/// bad turn fails here instead of costing a request.
class SendUserTurn extends UseCase<TutorReply, Talk> {
  const SendUserTurn(this._repository);

  static const maxTurns = 20;

  final ConversationRepository _repository;

  @override
  Future<Result<TutorReply>> call(Talk params) async {
    final history = params.history;
    if (history.isEmpty || history.last is! UserTurn || history.last.text.trim().isEmpty) {
      return const Err(DataFailure('last turn must be a non-empty user turn'));
    }
    return _repository.reply(params.scenario, recentTurns(history, maxTurns));
  }
}
