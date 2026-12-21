import '../../../core/widgets/cute_icons.dart';
import '../../../l10n/l10n.dart';

enum LearningFeature {
  vocabulary,
  flashcards,
  grammar,
  progress,
  conversation;

  static LearningFeature? fromId(String? id) {
    for (final f in values) {
      if (f.name == id) return f;
    }
    return null;
  }

  CuteIconData get icon => switch (this) {
        vocabulary => CuteIcons.bookOpenText,
        flashcards => CuteIcons.cards,
        grammar => CuteIcons.puzzlePiece,
        progress => CuteIcons.plant,
        conversation => CuteIcons.chatsCircle,
      };

  String title(AppLocalizations l) => switch (this) {
        vocabulary => l.featureVocabulary,
        flashcards => l.featureFlashcards,
        grammar => l.featureGrammar,
        progress => l.featureProgress,
        conversation => l.featureConversation,
      };

  String hint(AppLocalizations l) => switch (this) {
        vocabulary => l.featureVocabularyHint,
        flashcards => l.featureFlashcardsHint,
        grammar => l.featureGrammarHint,
        progress => l.featureProgressHint,
        conversation => l.featureConversationHint,
      };

  /// What the section will do, while it is not open yet.
  String soon(AppLocalizations l) => switch (this) {
        flashcards => l.soonFlashcards,
        grammar => l.soonGrammar,
        progress => l.soonProgress,
        vocabulary || conversation => hint(l),
      };
}
