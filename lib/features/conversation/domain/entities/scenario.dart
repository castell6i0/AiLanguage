/// A practice situation. Titles and openings are learning content, so they
/// stay in English and do not go through l10n.
enum Scenario {
  selfIntro(
    'self_intro',
    'Introduce yourself',
    "Hi, I'm Uni! Nice to meet you. What's your name, and where are you from?",
  ),
  orderingCoffee(
    'ordering_coffee',
    'Order a drink',
    'Hi there, welcome to Star Café! What would you like to drink today?',
  ),
  schoolDay('school_day', 'A day at school', 'Hey! How was school today? What was your favourite class?'),
  hobbies('hobbies', 'Hobbies', 'What do you like to do in your free time?'),
  freeTalk('free_talk', 'Free talk', "Hi! I'm Uni. What would you like to talk about today?");

  const Scenario(this.id, this.title, this.opening);

  /// The id the Worker expects, e.g. `ordering_coffee`.
  final String id;
  final String title;

  /// Uni's first line, said without calling the AI.
  final String opening;

  static Scenario? fromId(String? id) {
    for (final s in values) {
      if (s.id == id) return s;
    }
    return null;
  }
}
