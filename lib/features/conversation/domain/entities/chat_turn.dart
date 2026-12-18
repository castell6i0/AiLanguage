import 'correction.dart';

sealed class ChatTurn {
  const ChatTurn();

  /// What was said, as the Worker's history sends it.
  String get text;
}

final class AiTurn extends ChatTurn {
  const AiTurn(this.text, {this.recast, this.fixedWords = const []});

  @override
  final String text;

  /// "So you mean: ...?" shown above [text], or null.
  final String? recast;

  /// The fixed parts of [recast], shown in green.
  final List<String> fixedWords;

  /// Everything Uni says aloud, recast first.
  String get spoken => recast == null ? text : '$recast $text';
}

final class UserTurn extends ChatTurn {
  const UserTurn(this.text, {this.corrections = const []});

  @override
  final String text;
  final List<Correction> corrections;
}
