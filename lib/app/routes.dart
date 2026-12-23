abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const signIn = '/welcome/sign-in';
  static const forgotPassword = '/welcome/sign-in/forgot';
  static const signUp = '/welcome/sign-up';
  static const verifyEmail = '/welcome/verify';
  static const home = '/home';

  /// Uni's greeting right after signing in or up, before Home opens.
  static const hello = '/hello';
  static String helloFor({required bool firstTime}) => firstTime ? '$hello?first=1' : hello;
  static const profile = '/home/profile';
  static const settings = '/home/settings';

  /// The learner's cards, opened from their star on Home: this section has no tab.
  static const flashcards = '/home/flashcards';
  static String flashcardReview({required bool all}) => '$flashcards/review${all ? '?all=1' : ''}';

  /// A learning section shown as a tab of the bottom bar.
  static String learn(String feature) => '/learn/$feature';

  /// The chat with Uni, full screen over the tabs: the Talk tab and Home's star open it straight away.
  static const conversation = '/talk';

  /// The review of the talk that just ended.
  static const conversationReview = '/talk-review';

  static String vocabularyTopic(String topic) => '/learn/vocabulary/$topic';
  static String vocabularyWord(String topic, String word) => '${vocabularyTopic(topic)}/${Uri.encodeComponent(word)}';
}
