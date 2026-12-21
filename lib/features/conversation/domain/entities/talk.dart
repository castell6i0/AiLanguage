// A talk with Uni so far, and the part of it that is sent to the AI.
import 'chat_turn.dart';
import 'scenario.dart';

typedef Talk = ({Scenario scenario, List<ChatTurn> history});

/// Longest turn the Worker accepts.
const maxTurnChars = 500;

/// The last [max] turns of [history], each cut to what the Worker accepts.
List<ChatTurn> recentTurns(List<ChatTurn> history, int max) => [
  for (final t in history.skip(history.length > max ? history.length - max : 0))
    t.text.length <= maxTurnChars
        ? t
        : switch (t) {
            AiTurn() => AiTurn(t.text.substring(0, maxTurnChars)),
            UserTurn() => UserTurn(t.text.substring(0, maxTurnChars)),
          },
];
