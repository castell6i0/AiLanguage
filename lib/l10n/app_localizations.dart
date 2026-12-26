import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AiLanguage'**
  String get appName;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Learn English with Uni,\na little every day'**
  String get welcomeTagline;

  /// No description provided for @welcomeCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get welcomeCreate;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeHaveAccount;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uni missed you'**
  String get signInSubtitle;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It only takes a minute'**
  String get signUpSubtitle;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and Uni will send you a reset code'**
  String get forgotSubtitle;

  /// No description provided for @forgotSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get forgotSentTitle;

  /// No description provided for @forgotSentBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to {email} and choose a new password'**
  String forgotSentBody(String email);

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get fieldName;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @forgotLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotLink;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpButton;

  /// No description provided for @sendResetButton.
  ///
  /// In en, this message translates to:
  /// **'Send reset code'**
  String get sendResetButton;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get noAccount;

  /// No description provided for @goSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get goSignUp;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Have an account?'**
  String get haveAccount;

  /// No description provided for @goSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get goSignIn;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get nameRequired;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 40 characters'**
  String get nameTooLong;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'That email doesn\'t look right'**
  String get emailInvalid;

  /// No description provided for @passwordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordShort;

  /// No description provided for @passwordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordEmpty;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email doesn\'t look right'**
  String get errInvalidEmail;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get errInvalidCredentials;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is too weak, try a longer one'**
  String get errWeakPassword;

  /// No description provided for @errUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled'**
  String get errUserDisabled;

  /// No description provided for @errTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a little and try again'**
  String get errTooManyRequests;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again in a moment'**
  String get errNetwork;

  /// No description provided for @errData.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your data. Try again'**
  String get errData;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again'**
  String get errUnknown;

  /// No description provided for @dailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get dailyGoalTitle;

  /// No description provided for @dailyGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{goal, plural, =1{{done} of 1 activity} other{{done} of {goal} activities}}'**
  String dailyGoalProgress(int done, int goal);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{1-day streak} other{{count}-day streak}}'**
  String streakDays(int count);

  /// No description provided for @featureVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get featureVocabulary;

  /// No description provided for @featureVocabularyHint.
  ///
  /// In en, this message translates to:
  /// **'Words by topic'**
  String get featureVocabularyHint;

  /// No description provided for @featureFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get featureFlashcards;

  /// No description provided for @featureFlashcardsHint.
  ///
  /// In en, this message translates to:
  /// **'Review your words'**
  String get featureFlashcardsHint;

  /// No description provided for @featureGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get featureGrammar;

  /// No description provided for @featureGrammarHint.
  ///
  /// In en, this message translates to:
  /// **'Quick quizzes'**
  String get featureGrammarHint;

  /// No description provided for @featureConversation.
  ///
  /// In en, this message translates to:
  /// **'Talk with AI'**
  String get featureConversation;

  /// No description provided for @featureConversationHint.
  ///
  /// In en, this message translates to:
  /// **'Practice speaking'**
  String get featureConversationHint;

  /// No description provided for @featureProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get featureProgress;

  /// No description provided for @featureProgressHint.
  ///
  /// In en, this message translates to:
  /// **'See how you grow'**
  String get featureProgressHint;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navConversation.
  ///
  /// In en, this message translates to:
  /// **'Talk'**
  String get navConversation;

  /// No description provided for @streakShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakShort(int count);

  /// No description provided for @openProgress.
  ///
  /// In en, this message translates to:
  /// **'See your progress'**
  String get openProgress;

  /// No description provided for @homeStarsLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose what to learn'**
  String get homeStarsLabel;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileAvatar.
  ///
  /// In en, this message translates to:
  /// **'Pick Uni\'s color'**
  String get profileAvatar;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileSaved;

  /// No description provided for @profileDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get profileDailyGoal;

  /// No description provided for @profileGoalValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}}'**
  String profileGoalValue(int count);

  /// No description provided for @profileLevel.
  ///
  /// In en, this message translates to:
  /// **'Your English level'**
  String get profileLevel;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @profileJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String profileJoined(String date);

  /// No description provided for @toneLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get toneLavender;

  /// No description provided for @tonePeach.
  ///
  /// In en, this message translates to:
  /// **'Peach'**
  String get tonePeach;

  /// No description provided for @toneMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get toneMint;

  /// No description provided for @toneSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get toneSky;

  /// No description provided for @toneLemon.
  ///
  /// In en, this message translates to:
  /// **'Lemon'**
  String get toneLemon;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @settingsMotion.
  ///
  /// In en, this message translates to:
  /// **'Star transitions'**
  String get settingsMotion;

  /// No description provided for @settingsMotionHint.
  ///
  /// In en, this message translates to:
  /// **'Pages open with a twinkling little star'**
  String get settingsMotionHint;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageVi.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVi;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @settingsVoice.
  ///
  /// In en, this message translates to:
  /// **'Uni\'s voice'**
  String get settingsVoice;

  /// No description provided for @voiceMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get voiceMale;

  /// No description provided for @voiceFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get voiceFemale;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get settingsProfile;

  /// No description provided for @settingsStorage.
  ///
  /// In en, this message translates to:
  /// **'Data storage'**
  String get settingsStorage;

  /// No description provided for @storageCloud.
  ///
  /// In en, this message translates to:
  /// **'Supabase cloud'**
  String get storageCloud;

  /// No description provided for @storageLocal.
  ///
  /// In en, this message translates to:
  /// **'This device only, Supabase not connected yet'**
  String get storageLocal;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @themeToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get themeToLight;

  /// No description provided for @themeToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get themeToDark;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguage;

  /// No description provided for @fieldCode.
  ///
  /// In en, this message translates to:
  /// **'Code from email'**
  String get fieldCode;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from your email'**
  String get codeInvalid;

  /// No description provided for @fieldNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get fieldNewPassword;

  /// No description provided for @resetButton.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get resetButton;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'Sent a new code'**
  String get codeResent;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'Uni sent a code to {email}. Enter it to finish signing up'**
  String verifyBody(String email);

  /// No description provided for @verifyBodyNoEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and the code Uni sent you'**
  String get verifyBodyNoEmail;

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get verifyButton;

  /// No description provided for @photoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get photoAdd;

  /// No description provided for @photoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get photoChange;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// No description provided for @photoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Photo updated'**
  String get photoUpdated;

  /// No description provided for @photoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get photoRemoved;

  /// No description provided for @errEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first'**
  String get errEmailNotConfirmed;

  /// No description provided for @errInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired'**
  String get errInvalidCode;

  /// No description provided for @errCloudRequired.
  ///
  /// In en, this message translates to:
  /// **'This needs the online server, which isn\'t connected yet'**
  String get errCloudRequired;

  /// No description provided for @errPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That photo is too big, try another one'**
  String get errPhotoTooLarge;

  /// No description provided for @errPhotoUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Please use a JPG, PNG or WebP photo'**
  String get errPhotoUnsupported;

  /// No description provided for @helloBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String helloBack(String name);

  /// No description provided for @helloBackNoName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get helloBackNoName;

  /// No description provided for @helloNew.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, I\'m Uni!'**
  String helloNew(String name);

  /// No description provided for @helloNewNoName.
  ///
  /// In en, this message translates to:
  /// **'Hi there, I\'m Uni!'**
  String get helloNewNoName;

  /// No description provided for @helloContinue.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get helloContinue;

  /// No description provided for @errAiQuota.
  ///
  /// In en, this message translates to:
  /// **'Uni is a bit tired. Try again in a few seconds'**
  String get errAiQuota;

  /// No description provided for @errAiDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You have used all of today\'s turns with Uni. Come back tomorrow'**
  String get errAiDailyLimit;

  /// No description provided for @errAiUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to talk with Uni'**
  String get errAiUnauthorized;

  /// No description provided for @errAiBadResponse.
  ///
  /// In en, this message translates to:
  /// **'Uni got confused. Try again'**
  String get errAiBadResponse;

  /// No description provided for @errMicDenied.
  ///
  /// In en, this message translates to:
  /// **'The mic is blocked, so you can type instead'**
  String get errMicDenied;

  /// No description provided for @errSpeechUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Speaking isn\'t available here yet, so you can type instead'**
  String get errSpeechUnsupported;

  /// No description provided for @errSpeechModel.
  ///
  /// In en, this message translates to:
  /// **'The mic couldn\'t get ready, so you can type instead'**
  String get errSpeechModel;

  /// No description provided for @errSpeechNotHeard.
  ///
  /// In en, this message translates to:
  /// **'Uni didn\'t catch that. Tap the mic and try again'**
  String get errSpeechNotHeard;

  /// No description provided for @convEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get convEnd;

  /// No description provided for @convOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get convOnline;

  /// No description provided for @convInfo.
  ///
  /// In en, this message translates to:
  /// **'How this chat works'**
  String get convInfo;

  /// No description provided for @convInfoSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak, then tap again to stop. You can also type with the keyboard.'**
  String get convInfoSpeak;

  /// No description provided for @convInfoFix.
  ///
  /// In en, this message translates to:
  /// **'Words marked in red need fixing. Tap one to see why.'**
  String get convInfoFix;

  /// No description provided for @convInfoEnd.
  ///
  /// In en, this message translates to:
  /// **'Tap X to finish and see your review.'**
  String get convInfoEnd;

  /// No description provided for @convStatusNoAi.
  ///
  /// In en, this message translates to:
  /// **'Practice mode: no AI'**
  String get convStatusNoAi;

  /// No description provided for @convStatusThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get convStatusThinking;

  /// No description provided for @convMicStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to speak'**
  String get convMicStart;

  /// No description provided for @convMicStop.
  ///
  /// In en, this message translates to:
  /// **'Tap to stop'**
  String get convMicStop;

  /// No description provided for @convMicLocked.
  ///
  /// In en, this message translates to:
  /// **'Wait for Uni'**
  String get convMicLocked;

  /// No description provided for @convPreparingMic.
  ///
  /// In en, this message translates to:
  /// **'Getting the mic ready…'**
  String get convPreparingMic;

  /// No description provided for @convTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get convTypeHint;

  /// No description provided for @convSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get convSend;

  /// No description provided for @convUseKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Type instead'**
  String get convUseKeyboard;

  /// No description provided for @convUseMic.
  ///
  /// In en, this message translates to:
  /// **'Speak instead'**
  String get convUseMic;

  /// No description provided for @convRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get convRetry;

  /// No description provided for @reviewMistakes.
  ///
  /// In en, this message translates to:
  /// **'Things to fix'**
  String get reviewMistakes;

  /// No description provided for @reviewNoMistakes.
  ///
  /// In en, this message translates to:
  /// **'No mistakes, well done'**
  String get reviewNoMistakes;

  /// No description provided for @reviewPhrases.
  ///
  /// In en, this message translates to:
  /// **'More natural ways to say it'**
  String get reviewPhrases;

  /// No description provided for @reviewVocab.
  ///
  /// In en, this message translates to:
  /// **'Words worth learning'**
  String get reviewVocab;

  /// No description provided for @reviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Uni is writing your review…'**
  String get reviewLoading;

  /// No description provided for @reviewDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reviewDone;

  /// No description provided for @listenTo.
  ///
  /// In en, this message translates to:
  /// **'Listen: {text}'**
  String listenTo(String text);

  /// No description provided for @wordSave.
  ///
  /// In en, this message translates to:
  /// **'Add to flashcards'**
  String get wordSave;

  /// No description provided for @wordSaved.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get wordSaved;

  /// No description provided for @reviewSummary.
  ///
  /// In en, this message translates to:
  /// **'{ok} of {total} sentences correct'**
  String reviewSummary(int ok, int total);

  /// No description provided for @reviewFixes.
  ///
  /// In en, this message translates to:
  /// **'{fixes, plural, =1{1 thing to fix} other{{fixes} things to fix}}'**
  String reviewFixes(int fixes);

  /// No description provided for @reviewUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Uni didn\'t get to check the last sentence'**
  String get reviewUnchecked;

  /// No description provided for @convMistake.
  ///
  /// In en, this message translates to:
  /// **'{word}: mistake, tap to see the fix'**
  String convMistake(String word);

  /// No description provided for @wordsSaved.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {total} words saved'**
  String wordsSaved(int saved, int total);

  /// No description provided for @grammarIntro.
  ///
  /// In en, this message translates to:
  /// **'10 quick questions a round. Uni explains every one you miss.'**
  String get grammarIntro;

  /// No description provided for @progressToday.
  ///
  /// In en, this message translates to:
  /// **'Today {done}/{goal}'**
  String progressToday(int done, int goal);

  /// No description provided for @progressDays.
  ///
  /// In en, this message translates to:
  /// **'Studied on {studied} of {total} days, goal met on {met}'**
  String progressDays(int studied, int total, int met);

  /// No description provided for @progressStudied.
  ///
  /// In en, this message translates to:
  /// **'Studied'**
  String get progressStudied;

  /// No description provided for @progressGoalMet.
  ///
  /// In en, this message translates to:
  /// **'Goal met'**
  String get progressGoalMet;

  /// No description provided for @progressWords.
  ///
  /// In en, this message translates to:
  /// **'Saved words'**
  String get progressWords;

  /// No description provided for @flashEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cards yet. Save words in Vocabulary or after a talk.'**
  String get flashEmpty;

  /// No description provided for @flashOpenVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Open Vocabulary'**
  String get flashOpenVocabulary;

  /// No description provided for @flashLearning.
  ///
  /// In en, this message translates to:
  /// **'to learn'**
  String get flashLearning;

  /// No description provided for @flashKnown.
  ///
  /// In en, this message translates to:
  /// **'known'**
  String get flashKnown;

  /// No description provided for @flashReviewLearning.
  ///
  /// In en, this message translates to:
  /// **'Review {count} to learn'**
  String flashReviewLearning(int count);

  /// No description provided for @flashReviewAll.
  ///
  /// In en, this message translates to:
  /// **'Review all {count}'**
  String flashReviewAll(int count);

  /// No description provided for @flashFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap to see the meaning'**
  String get flashFlip;

  /// No description provided for @flashNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get flashNotYet;

  /// No description provided for @flashGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get flashGotIt;

  /// No description provided for @flashResult.
  ///
  /// In en, this message translates to:
  /// **'You remembered {known} of {total}'**
  String flashResult(int known, int total);

  /// No description provided for @flashAgain.
  ///
  /// In en, this message translates to:
  /// **'Review {count} again'**
  String flashAgain(int count);

  /// No description provided for @quizLast.
  ///
  /// In en, this message translates to:
  /// **'Last time {score}/{total}'**
  String quizLast(int score, int total);

  /// No description provided for @quizStart.
  ///
  /// In en, this message translates to:
  /// **'Start {count} questions'**
  String quizStart(int count);

  /// No description provided for @quizProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {total}'**
  String quizProgress(int n, int total);

  /// No description provided for @quizRight.
  ///
  /// In en, this message translates to:
  /// **'That\'s right'**
  String get quizRight;

  /// No description provided for @quizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite, the answer is {answer}'**
  String quizWrong(String answer);

  /// No description provided for @quizNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get quizNext;

  /// No description provided for @quizResults.
  ///
  /// In en, this message translates to:
  /// **'See results'**
  String get quizResults;

  /// No description provided for @quizScore.
  ///
  /// In en, this message translates to:
  /// **'{score} of {total} correct'**
  String quizScore(int score, int total);

  /// No description provided for @quizAgain.
  ///
  /// In en, this message translates to:
  /// **'New round'**
  String get quizAgain;

  /// No description provided for @answerRight.
  ///
  /// In en, this message translates to:
  /// **'right answer'**
  String get answerRight;

  /// No description provided for @answerWrong.
  ///
  /// In en, this message translates to:
  /// **'not right'**
  String get answerWrong;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
