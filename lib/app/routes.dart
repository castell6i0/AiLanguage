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

  /// A chat with Uni in one situation, full screen over the tab bar.
  static String conversationChat(String scenario) => '/learn/conversation/chat/$scenario';

  /// The review of the talk that just ended.
  static const conversationReview = '/learn/conversation/review';

  static String vocabularyTopic(String topic) => '/learn/vocabulary/$topic';
  static String vocabularyWord(String topic, String word) => '${vocabularyTopic(topic)}/${Uri.encodeComponent(word)}';
}
