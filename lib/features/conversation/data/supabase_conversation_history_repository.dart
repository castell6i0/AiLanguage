// Finished talks in the Supabase `conversations` table.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/conversation_feedback.dart';
import '../domain/entities/talk.dart';
import '../domain/repositories/conversation_history_repository.dart';
import 'talk_mapper.dart';

class SupabaseConversationHistoryRepository implements ConversationHistoryRepository {
  SupabaseConversationHistoryRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Result<void>> save(Talk talk, ConversationFeedback feedback) => guard(
    () => _client.from('conversations').insert(talkToJson(talk, feedback)),
    (e) => e is PostgrestException ? DataFailure('${e.code}: ${e.message}') : UnexpectedFailure(e.toString()),
  );
}
