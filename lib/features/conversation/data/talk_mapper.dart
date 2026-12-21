// A finished talk as the JSON both history repositories store.
import '../domain/entities/chat_turn.dart';
import '../domain/entities/conversation_feedback.dart';
import '../domain/entities/talk.dart';

Map<String, dynamic> talkToJson(Talk talk, ConversationFeedback feedback) => {
  'scenario': talk.scenario.id,
  'turns': [
    for (final t in talk.history)
      {
        'role': t is AiTurn ? 'ai' : 'user',
        'text': t.text,
        if (t case UserTurn(:final corrections) when corrections.isNotEmpty)
          'corrections': [
            for (final c in corrections) {'wrong': c.wrong, 'fix': c.fix, 'note_vi': c.noteVi},
          ],
      },
  ],
  'feedback': feedback.toJson(),
};
