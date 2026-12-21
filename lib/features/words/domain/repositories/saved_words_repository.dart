// The learner's own word list, which flashcards are made from.
import '../../../../core/result/result.dart';
import '../entities/saved_word.dart';
import '../entities/word_card.dart';

abstract interface class SavedWordsRepository {
  /// True when [card] is new, false when the word was already saved.
  Future<Result<bool>> add(WordCard card, WordSource source);

  /// Every saved word in the order to review them: never reviewed first, then the longest ago.
  Future<Result<List<SavedWord>>> list();

  Future<Result<void>> review(WordCard card, {required bool known});
}
