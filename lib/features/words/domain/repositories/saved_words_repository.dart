// The learner's own word list, which flashcards are made from.
import '../../../../core/result/result.dart';
import '../entities/word_card.dart';

abstract interface class SavedWordsRepository {
  /// True when [card] is new, false when the word was already saved.
  Future<Result<bool>> add(WordCard card, WordSource source);

  /// The [WordCard.key] of every saved word.
  Future<Result<Set<String>>> keys();
}
