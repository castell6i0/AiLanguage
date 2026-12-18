import 'correction.dart';

/// Uni's answer to one learner turn.
class TutorReply {
  const TutorReply({required this.corrections, required this.corrected, required this.recast, required this.reply});

  final List<Correction> corrections;

  /// The learner's sentence, fixed.
  final String corrected;

  /// "So you mean: ...?", or null when there was nothing to fix.
  final String? recast;

  /// Uni's answer, ending with a question.
  final String reply;
}
