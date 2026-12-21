import '../../../core/result/result.dart';
import '../domain/entities/chat_turn.dart';
import '../domain/entities/conversation_feedback.dart';
import '../domain/entities/correction.dart';
import '../domain/entities/scenario.dart';
import '../domain/entities/tutor_reply.dart';
import '../domain/repositories/conversation_repository.dart';
import '../../words/domain/entities/word_card.dart';

/// Uni without the AI: a few fixed grammar rules and canned questions.
/// Used in local mode (no Supabase/Worker) and in tests.
class FakeConversationRepository implements ConversationRepository {
  const FakeConversationRepository({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  static final _rules = <(RegExp, String Function(Match), String)>[
    (
      RegExp(r'\b(I|you|we|they) (wants|likes|goes|has|needs|loves|plays)\b', caseSensitive: false),
      (m) => '${m[1]} ${_base(m[2]!)}',
      'Chủ ngữ I/you/we/they đi với động từ nguyên mẫu, không thêm -s.',
    ),
    (
      RegExp(r'\b(he|she|it) (want|like|go|have|need|love|play)\b', caseSensitive: false),
      (m) => '${m[1]} ${_third(m[2]!)}',
      'Chủ ngữ he/she/it thì động từ thêm -s/-es.',
    ),
    (RegExp(r'\bI is\b', caseSensitive: false), (m) => 'I am', 'Với I phải dùng "am": I am.'),
    (
      RegExp(r'\b(he|she|it) are\b', caseSensitive: false),
      (m) => '${m[1]} is',
      'He/she/it đi với "is", không phải "are".',
    ),
    (
      RegExp(r'\ba ([aeiou]\w*)', caseSensitive: false),
      (m) => 'an ${m[1]}',
      'Trước từ bắt đầu bằng nguyên âm dùng "an".',
    ),
    (
      RegExp(r'\bmore (better|bigger|faster)\b', caseSensitive: false),
      (m) => m[1]!,
      '"better" đã là so sánh hơn, bỏ "more".',
    ),
  ];

  static String _base(String v) => switch (v.toLowerCase()) {
    'goes' => 'go',
    'has' => 'have',
    _ => v.substring(0, v.length - 1),
  };

  static String _third(String v) => switch (v.toLowerCase()) {
    'go' => 'goes',
    'have' => 'has',
    _ => '${v}s',
  };

  static const _questions = {
    Scenario.selfIntro: [
      'How old are you?',
      'What do you like about your hometown?',
      'Do you have any brothers or sisters?',
    ],
    Scenario.orderingCoffee: [
      'Would you like it hot or iced?',
      'What size would you like?',
      'Anything to eat with that?',
    ],
    Scenario.schoolDay: [
      'Who is your best friend at school?',
      'What did you have for lunch?',
      'Do you have a lot of homework?',
    ],
    Scenario.hobbies: ['How often do you do that?', 'Who taught you?', 'What else do you enjoy?'],
    Scenario.freeTalk: ['Tell me more!', 'Why do you think so?', 'What happened next?'],
  };

  @override
  Future<Result<TutorReply>> reply(Scenario scenario, List<ChatTurn> history) async {
    await Future<void>.delayed(delay);
    final said = history.last.text.trim();
    final corrections = <Correction>[];
    var corrected = said;
    for (final (pattern, fix, note) in _rules) {
      for (final m in pattern.allMatches(said)) {
        corrections.add(Correction(wrong: m[0]!, fix: fix(m), noteVi: note));
      }
      corrected = corrected.replaceAllMapped(pattern, fix);
    }
    final asked = history.whereType<UserTurn>().length;
    final questions = _questions[scenario]!;
    final question = questions[(asked - 1) % questions.length];
    return Ok(
      TutorReply(
        corrections: corrections,
        corrected: corrected,
        recast: corrections.isEmpty ? null : 'So you mean: "$corrected"?',
        reply: corrections.isEmpty ? 'Nice! $question' : 'Got it! $question',
      ),
    );
  }

  @override
  Future<Result<ConversationFeedback>> review(Scenario scenario, List<ChatTurn> history) async {
    await Future<void>.delayed(delay);
    return const Ok(
      ConversationFeedback(
        phrases: [
          (said: 'I want a hot chocolate.', natural: 'Could I get a hot chocolate, please?'),
          (said: 'I very like music.', natural: "I'm really into music."),
          (said: 'I don\'t know.', natural: "I'm not sure, to be honest."),
        ],
        vocab: [
          WordCard(
            word: 'actually',
            ipa: '/ˈæktʃuəli/',
            partOfSpeech: 'adverb',
            definition: 'Used to say what is really true.',
            example: "Actually, I don't drink coffee.",
          ),
          WordCard(
            word: 'be into',
            ipa: '/bi ˈɪntuː/',
            partOfSpeech: 'phrase',
            definition: 'To like something a lot.',
            example: 'She is into Korean music.',
          ),
          WordCard(
            word: 'prefer',
            ipa: '/prɪˈfɜːr/',
            partOfSpeech: 'verb',
            definition: 'To like one thing more than another.',
            example: 'I prefer tea to coffee.',
          ),
        ],
      ),
    );
  }
}
