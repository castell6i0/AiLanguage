// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AiLanguage';

  @override
  String get welcomeTagline => 'Learn English with Uni,\na little every day';

  @override
  String get welcomeCreate => 'Create account';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'Uni missed you';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpSubtitle => 'It only takes a minute';

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get forgotSubtitle =>
      'Enter your email and Uni will send you a reset code';

  @override
  String get forgotSentTitle => 'Check your inbox';

  @override
  String forgotSentBody(String email) {
    return 'Enter the code sent to $email and choose a new password';
  }

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get fieldName => 'Your name';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotLink => 'Forgot password?';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signUpButton => 'Create account';

  @override
  String get sendResetButton => 'Send reset code';

  @override
  String get noAccount => 'New here?';

  @override
  String get goSignUp => 'Sign up';

  @override
  String get haveAccount => 'Have an account?';

  @override
  String get goSignIn => 'Sign in';

  @override
  String get nameRequired => 'Please enter your name';

  @override
  String get nameTooLong => 'Keep it under 40 characters';

  @override
  String get emailInvalid => 'That email doesn\'t look right';

  @override
  String get passwordShort => 'Use at least 8 characters';

  @override
  String get passwordEmpty => 'Enter your password';

  @override
  String get errInvalidEmail => 'That email doesn\'t look right';

  @override
  String get errInvalidCredentials => 'Wrong email or password';

  @override
  String get errEmailInUse => 'This email is already registered';

  @override
  String get errWeakPassword => 'That password is too weak, try a longer one';

  @override
  String get errUserDisabled => 'This account has been disabled';

  @override
  String get errTooManyRequests =>
      'Too many tries. Wait a little and try again';

  @override
  String get errNetwork => 'No connection. Try again in a moment';

  @override
  String get errData => 'Couldn\'t save your data. Try again';

  @override
  String get errUnknown => 'Something went wrong. Try again';

  @override
  String get dailyGoalTitle => 'Today\'s goal';

  @override
  String dailyGoalProgress(int done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$done of $goal activities',
      one: '$done of 1 activity',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String get featureVocabulary => 'Vocabulary';

  @override
  String get featureVocabularyHint => 'Words by topic';

  @override
  String get featureFlashcards => 'Flashcards';

  @override
  String get featureFlashcardsHint => 'Review your words';

  @override
  String get featureGrammar => 'Grammar';

  @override
  String get featureGrammarHint => 'Quick quizzes';

  @override
  String get featureConversation => 'Talk with AI';

  @override
  String get featureConversationHint => 'Practice speaking';

  @override
  String get featureProgress => 'Progress';

  @override
  String get featureProgressHint => 'See how you grow';

  @override
  String get navHome => 'Home';

  @override
  String get navConversation => 'Talk';

  @override
  String streakShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get openProgress => 'See your progress';

  @override
  String get homeStarsLabel => 'Choose what to learn';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileAvatar => 'Pick Uni\'s color';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileSaved => 'Saved';

  @override
  String get profileDailyGoal => 'Daily goal';

  @override
  String profileGoalValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
    );
    return '$_temp0';
  }

  @override
  String get profileLevel => 'Your English level';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String profileJoined(String date) {
    return 'Joined $date';
  }

  @override
  String get toneLavender => 'Lavender';

  @override
  String get tonePeach => 'Peach';

  @override
  String get toneMint => 'Mint';

  @override
  String get toneSky => 'Sky';

  @override
  String get toneLemon => 'Lemon';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsMotion => 'Star transitions';

  @override
  String get settingsMotionHint => 'Pages open with a twinkling little star';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get settingsVoice => 'Uni\'s voice';

  @override
  String get voiceMale => 'Male';

  @override
  String get voiceFemale => 'Female';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsProfile => 'Your profile';

  @override
  String get settingsStorage => 'Data storage';

  @override
  String get storageCloud => 'Supabase cloud';

  @override
  String get storageLocal => 'This device only, Supabase not connected yet';

  @override
  String get signOut => 'Sign out';

  @override
  String get themeToLight => 'Switch to light mode';

  @override
  String get themeToDark => 'Switch to dark mode';

  @override
  String get back => 'Back';

  @override
  String get openSettings => 'Open settings';

  @override
  String get openProfile => 'Open profile';

  @override
  String get switchLanguage => 'Switch language';

  @override
  String get fieldCode => 'Code from email';

  @override
  String get codeInvalid => 'Enter the code from your email';

  @override
  String get fieldNewPassword => 'New password';

  @override
  String get resetButton => 'Save new password';

  @override
  String get resendCode => 'Send a new code';

  @override
  String get codeResent => 'Sent a new code';

  @override
  String get verifyTitle => 'Confirm your email';

  @override
  String verifyBody(String email) {
    return 'Uni sent a code to $email. Enter it to finish signing up';
  }

  @override
  String get verifyBodyNoEmail => 'Enter your email and the code Uni sent you';

  @override
  String get verifyButton => 'Confirm';

  @override
  String get photoAdd => 'Add a photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoUpdated => 'Photo updated';

  @override
  String get photoRemoved => 'Photo removed';

  @override
  String get errEmailNotConfirmed => 'Confirm your email first';

  @override
  String get errInvalidCode => 'That code is wrong or has expired';

  @override
  String get errCloudRequired =>
      'This needs the online server, which isn\'t connected yet';

  @override
  String get errPhotoTooLarge => 'That photo is too big, try another one';

  @override
  String get errPhotoUnsupported => 'Please use a JPG, PNG or WebP photo';

  @override
  String helloBack(String name) {
    return 'Welcome back, $name!';
  }

  @override
  String get helloBackNoName => 'Welcome back!';

  @override
  String helloNew(String name) {
    return 'Hi $name, I\'m Uni!';
  }

  @override
  String get helloNewNoName => 'Hi there, I\'m Uni!';

  @override
  String get helloContinue => 'Go to Home';

  @override
  String get errAiQuota => 'Uni is a bit tired. Try again in a few seconds';

  @override
  String get errAiDailyLimit =>
      'You have used all of today\'s turns with Uni. Come back tomorrow';

  @override
  String get errAiUnauthorized => 'Please sign in again to talk with Uni';

  @override
  String get errAiBadResponse => 'Uni got confused. Try again';

  @override
  String get errMicDenied => 'The mic is blocked, so you can type instead';

  @override
  String get errSpeechUnsupported =>
      'Speaking isn\'t available here yet, so you can type instead';

  @override
  String get errSpeechModel =>
      'The mic couldn\'t get ready, so you can type instead';

  @override
  String get errSpeechNotHeard =>
      'Uni didn\'t catch that. Tap the mic and try again';

  @override
  String get convEnd => 'End';

  @override
  String get convOnline => 'Online';

  @override
  String get convInfo => 'How this chat works';

  @override
  String get convInfoSpeak =>
      'Tap the mic and speak, then tap again to stop. You can also type with the keyboard.';

  @override
  String get convInfoFix =>
      'Words marked in red need fixing. Tap one to see why.';

  @override
  String get convInfoEnd => 'Tap X to finish and see your review.';

  @override
  String get convStatusNoAi => 'Practice mode: no AI';

  @override
  String get convStatusThinking => 'Thinking…';

  @override
  String get convMicStart => 'Tap to speak';

  @override
  String get convMicStop => 'Tap to stop';

  @override
  String get convMicLocked => 'Wait for Uni';

  @override
  String get convPreparingMic => 'Getting the mic ready…';

  @override
  String get convTypeHint => 'Write a message…';

  @override
  String get convSend => 'Send';

  @override
  String get convUseKeyboard => 'Type instead';

  @override
  String get convUseMic => 'Speak instead';

  @override
  String get convRetry => 'Try again';

  @override
  String get reviewMistakes => 'Things to fix';

  @override
  String get reviewNoMistakes => 'No mistakes, well done';

  @override
  String get reviewPhrases => 'More natural ways to say it';

  @override
  String get reviewVocab => 'Words worth learning';

  @override
  String get reviewLoading => 'Uni is writing your review…';

  @override
  String get reviewDone => 'Done';

  @override
  String listenTo(String text) {
    return 'Listen: $text';
  }

  @override
  String get wordSave => 'Add to flashcards';

  @override
  String get wordSaved => 'Added';

  @override
  String reviewSummary(int ok, int total) {
    return '$ok of $total sentences correct';
  }

  @override
  String reviewFixes(int fixes) {
    String _temp0 = intl.Intl.pluralLogic(
      fixes,
      locale: localeName,
      other: '$fixes things to fix',
      one: '1 thing to fix',
    );
    return '$_temp0';
  }

  @override
  String get reviewUnchecked => 'Uni didn\'t get to check the last sentence';

  @override
  String convMistake(String word) {
    return '$word: mistake, tap to see the fix';
  }

  @override
  String wordsSaved(int saved, int total) {
    return '$saved of $total words saved';
  }

  @override
  String get grammarIntro =>
      '10 quick questions a round. Uni explains every one you miss.';

  @override
  String progressToday(int done, int goal) {
    return 'Today $done/$goal';
  }

  @override
  String progressDays(int studied, int total, int met) {
    return 'Studied on $studied of $total days, goal met on $met';
  }

  @override
  String get progressStudied => 'Studied';

  @override
  String get progressGoalMet => 'Goal met';

  @override
  String get progressWords => 'Saved words';

  @override
  String get flashEmpty =>
      'No cards yet. Save words in Vocabulary or after a talk.';

  @override
  String get flashOpenVocabulary => 'Open Vocabulary';

  @override
  String get flashLearning => 'to learn';

  @override
  String get flashKnown => 'known';

  @override
  String flashReviewLearning(int count) {
    return 'Review $count to learn';
  }

  @override
  String flashReviewAll(int count) {
    return 'Review all $count';
  }

  @override
  String get flashFlip => 'Tap to see the meaning';

  @override
  String get flashNotYet => 'Not yet';

  @override
  String get flashGotIt => 'Got it';

  @override
  String flashResult(int known, int total) {
    return 'You remembered $known of $total';
  }

  @override
  String flashAgain(int count) {
    return 'Review $count again';
  }

  @override
  String quizLast(int score, int total) {
    return 'Last time $score/$total';
  }

  @override
  String quizStart(int count) {
    return 'Start $count questions';
  }

  @override
  String quizProgress(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String get quizRight => 'That\'s right';

  @override
  String quizWrong(String answer) {
    return 'Not quite, the answer is $answer';
  }

  @override
  String get quizNext => 'Next';

  @override
  String get quizResults => 'See results';

  @override
  String quizScore(int score, int total) {
    return '$score of $total correct';
  }

  @override
  String get quizAgain => 'New round';

  @override
  String get answerRight => 'right answer';

  @override
  String get answerWrong => 'not right';
}
