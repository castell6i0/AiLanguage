/// What Uni and the learner talk about: free talk only, since 2026-12-23. The
/// Worker still takes the id. Title and opening are learning content, so they
/// stay in English and do not go through l10n.
enum Scenario {
  freeTalk('free_talk', 'Free talk', "Hi! I'm Uni. What would you like to talk about today?");

  const Scenario(this.id, this.title, this.opening);

  /// The id the Worker expects.
  final String id;
  final String title;

  /// Uni's first line, said without calling the AI.
  final String opening;
}
