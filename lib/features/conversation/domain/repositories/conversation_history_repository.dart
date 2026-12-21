// Finished talks, kept with their review.
import '../../../../core/result/result.dart';
import '../entities/conversation_feedback.dart';
import '../entities/talk.dart';

abstract interface class ConversationHistoryRepository {
  Future<Result<void>> save(Talk talk, ConversationFeedback feedback);
}
