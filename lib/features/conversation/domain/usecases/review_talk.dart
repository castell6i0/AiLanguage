// Asks for the AI review of a finished talk and keeps the talk with it.
import 'dart:async';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/chat_turn.dart';
import '../entities/conversation_feedback.dart';
import '../entities/talk.dart';
import '../repositories/conversation_history_repository.dart';
import '../repositories/conversation_repository.dart';

class ReviewTalk extends UseCase<ConversationFeedback, Talk> {
  const ReviewTalk(this._repository, this._history);

  static const maxTurns = 40;

  final ConversationRepository _repository;
  final ConversationHistoryRepository _history;

  @override
  Future<Result<ConversationFeedback>> call(Talk params) async {
    if (!params.history.any((t) => t is UserTurn)) return const Err(DataFailure('nothing said'));
    final result = await _repository.review(params.scenario, recentTurns(params.history, maxTurns));
    if (result case Ok(value: final feedback)) unawaited(_history.save(params, feedback));
    return result;
  }
}
