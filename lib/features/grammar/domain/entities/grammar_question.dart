// A sentence with one blank and four ways to fill it, only one of them right.
class GrammarQuestion {
  const GrammarQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanationVi,
  });

  GrammarQuestion.fromJson(Map<String, dynamic> j)
    : this(
        id: j['id'] as String,
        question: j['question'] as String,
        options: (j['options'] as List).cast(),
        answer: j['answer'] as int,
        explanationVi: j['explanation_vi'] as String,
      );

  static const blank = '___';

  final String id;
  final String question;
  final List<String> options;

  /// The index of the right one in [options].
  final int answer;
  final String explanationVi;

  String get rightOption => options[answer];
  String get before => question.split(blank).first;
  String get after => question.split(blank).last;
}
