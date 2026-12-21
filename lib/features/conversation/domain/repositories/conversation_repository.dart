import '../../../../core/result/result.dart';
import '../entities/chat_turn.dart';
import '../entities/conversation_feedback.dart';
import '../entities/scenario.dart';
import '../entities/tutor_reply.dart';

abstract interface class ConversationRepository {
  /// Uni's answer to the last turn of [history], which is always a [UserTurn].
  Future<Result<TutorReply>> reply(Scenario scenario, List<ChatTurn> history);

  /// Uni's review of a finished talk, which has at least one [UserTurn].
  Future<Result<ConversationFeedback>> review(Scenario scenario, List<ChatTurn> history);
}
