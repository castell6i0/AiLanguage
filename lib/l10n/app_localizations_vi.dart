// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'AiLanguage';

  @override
  String get welcomeTagline => 'Học tiếng Anh cùng Uni,\nmỗi ngày một chút';

  @override
  String get welcomeCreate => 'Tạo tài khoản';

  @override
  String get welcomeHaveAccount => 'Mình đã có tài khoản';

  @override
  String get signInTitle => 'Đăng nhập';

  @override
  String get signInSubtitle => 'Uni nhớ bạn lắm đó';

  @override
  String get signUpTitle => 'Tạo tài khoản';

  @override
  String get signUpSubtitle => 'Chỉ mất một phút thôi';

  @override
  String get forgotTitle => 'Quên mật khẩu';

  @override
  String get forgotSubtitle =>
      'Nhập email, Uni sẽ gửi mã đặt lại mật khẩu cho bạn';

  @override
  String get forgotSentTitle => 'Kiểm tra hộp thư nhé';

  @override
  String forgotSentBody(String email) {
    return 'Nhập mã Uni vừa gửi tới $email và chọn mật khẩu mới nhé';
  }

  @override
  String get backToSignIn => 'Về trang đăng nhập';

  @override
  String get fieldName => 'Tên của bạn';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Mật khẩu';

  @override
  String get showPassword => 'Hiện mật khẩu';

  @override
  String get hidePassword => 'Ẩn mật khẩu';

  @override
  String get forgotLink => 'Quên mật khẩu?';

  @override
  String get signInButton => 'Đăng nhập';

  @override
  String get signUpButton => 'Tạo tài khoản';

  @override
  String get sendResetButton => 'Gửi mã đặt lại';

  @override
  String get noAccount => 'Chưa có tài khoản?';

  @override
  String get goSignUp => 'Đăng ký';

  @override
  String get haveAccount => 'Đã có tài khoản?';

  @override
  String get goSignIn => 'Đăng nhập';

  @override
  String get nameRequired => 'Nhập tên của bạn nhé';

  @override
  String get nameTooLong => 'Tên dài tối đa 40 ký tự';

  @override
  String get emailInvalid => 'Email chưa đúng định dạng';

  @override
  String get passwordShort => 'Mật khẩu cần ít nhất 8 ký tự';

  @override
  String get passwordEmpty => 'Nhập mật khẩu của bạn';

  @override
  String get errInvalidEmail => 'Email chưa đúng định dạng';

  @override
  String get errInvalidCredentials => 'Email hoặc mật khẩu chưa đúng';

  @override
  String get errEmailInUse => 'Email này đã được đăng ký';

  @override
  String get errWeakPassword => 'Mật khẩu hơi yếu, thử dài hơn nhé';

  @override
  String get errUserDisabled => 'Tài khoản này đã bị khóa';

  @override
  String get errTooManyRequests =>
      'Bạn thử nhiều lần quá, đợi một chút rồi thử lại nhé';

  @override
  String get errNetwork => 'Mất kết nối mạng, thử lại sau nhé';

  @override
  String get errData => 'Chưa lưu được dữ liệu, thử lại nhé';

  @override
  String get errUnknown => 'Có lỗi xảy ra, thử lại nhé';

  @override
  String get dailyGoalTitle => 'Mục tiêu hôm nay';

  @override
  String dailyGoalProgress(int done, int goal) {
    return '$done/$goal hoạt động';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày liên tiếp',
      zero: 'Chưa có chuỗi ngày',
    );
    return '$_temp0';
  }

  @override
  String get featureVocabulary => 'Từ vựng';

  @override
  String get featureVocabularyHint => 'Học từ theo chủ đề';

  @override
  String get featureFlashcards => 'Flashcard';

  @override
  String get featureFlashcardsHint => 'Ôn lại từ đã học';

  @override
  String get featureGrammar => 'Ngữ pháp';

  @override
  String get featureGrammarHint => 'Trắc nghiệm vui';

  @override
  String get featureConversation => 'Nói chuyện với AI';

  @override
  String get featureConversationHint => 'Luyện nói theo lượt';

  @override
  String get featureProgress => 'Tiến độ';

  @override
  String get featureProgressHint => 'Xem bạn tiến bộ';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navConversation => 'Trò chuyện';

  @override
  String streakShort(int count) {
    return '$count ngày';
  }

  @override
  String get openProgress => 'Xem tiến độ';

  @override
  String get homeStarsLabel => 'Chọn phần muốn học';

  @override
  String get profileTitle => 'Hồ sơ';

  @override
  String get profileAvatar => 'Chọn màu cho Uni';

  @override
  String get profileSave => 'Lưu thay đổi';

  @override
  String get profileSaved => 'Đã lưu';

  @override
  String get profileDailyGoal => 'Mục tiêu mỗi ngày';

  @override
  String profileGoalValue(int count) {
    return '$count hoạt động';
  }

  @override
  String get profileLevel => 'Trình độ tiếng Anh';

  @override
  String get levelBeginner => 'Mới bắt đầu';

  @override
  String get levelIntermediate => 'Trung cấp';

  @override
  String get levelAdvanced => 'Nâng cao';

  @override
  String profileJoined(String date) {
    return 'Tham gia từ $date';
  }

  @override
  String get toneLavender => 'Oải hương';

  @override
  String get tonePeach => 'Hồng đào';

  @override
  String get toneMint => 'Bạc hà';

  @override
  String get toneSky => 'Trời xanh';

  @override
  String get toneLemon => 'Chanh vàng';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get themeSystem => 'Theo máy';

  @override
  String get settingsMotion => 'Hiệu ứng ngôi sao';

  @override
  String get settingsMotionHint => 'Mở trang mới bằng một ngôi sao lấp lánh';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get settingsVoice => 'Giọng Uni';

  @override
  String get voiceMale => 'Nam';

  @override
  String get voiceFemale => 'Nữ';

  @override
  String get settingsAccount => 'Tài khoản';

  @override
  String get settingsProfile => 'Hồ sơ của bạn';

  @override
  String get settingsStorage => 'Lưu dữ liệu';

  @override
  String get storageCloud => 'Supabase (đám mây)';

  @override
  String get storageLocal => 'Chỉ trên máy này, chưa nối Supabase';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get themeToLight => 'Chuyển sang nền sáng';

  @override
  String get themeToDark => 'Chuyển sang nền tối';

  @override
  String get back => 'Quay lại';

  @override
  String get openSettings => 'Mở cài đặt';

  @override
  String get openProfile => 'Mở hồ sơ';

  @override
  String get switchLanguage => 'Đổi ngôn ngữ';

  @override
  String get fieldCode => 'Mã trong email';

  @override
  String get codeInvalid => 'Nhập mã số trong email nhé';

  @override
  String get fieldNewPassword => 'Mật khẩu mới';

  @override
  String get resetButton => 'Lưu mật khẩu mới';

  @override
  String get resendCode => 'Gửi lại mã';

  @override
  String get codeResent => 'Đã gửi mã mới';

  @override
  String get verifyTitle => 'Xác nhận email';

  @override
  String verifyBody(String email) {
    return 'Uni đã gửi mã tới $email. Nhập mã để hoàn tất đăng ký nhé';
  }

  @override
  String get verifyBodyNoEmail => 'Nhập email và mã Uni đã gửi cho bạn';

  @override
  String get verifyButton => 'Xác nhận';

  @override
  String get photoAdd => 'Thêm ảnh';

  @override
  String get photoChange => 'Đổi ảnh';

  @override
  String get photoRemove => 'Gỡ ảnh';

  @override
  String get photoUpdated => 'Đã cập nhật ảnh';

  @override
  String get photoRemoved => 'Đã gỡ ảnh';

  @override
  String get errEmailNotConfirmed => 'Bạn cần xác nhận email trước nhé';

  @override
  String get errInvalidCode => 'Mã chưa đúng hoặc đã hết hạn';

  @override
  String get errCloudRequired =>
      'Tính năng này cần máy chủ online, hiện chưa kết nối';

  @override
  String get errPhotoTooLarge => 'Ảnh lớn quá, chọn ảnh khác nhé';

  @override
  String get errPhotoUnsupported => 'Chỉ dùng ảnh JPG, PNG hoặc WebP nhé';

  @override
  String helloBack(String name) {
    return 'Chào mừng trở lại, $name!';
  }

  @override
  String get helloBackNoName => 'Chào mừng trở lại!';

  @override
  String helloNew(String name) {
    return 'Chào $name, mình là Uni!';
  }

  @override
  String get helloNewNoName => 'Chào bạn, mình là Uni!';

  @override
  String get helloContinue => 'Vào trang chủ';

  @override
  String get errAiQuota => 'Uni hơi mệt, thử lại sau ít giây nhé';

  @override
  String get errAiDailyLimit =>
      'Hôm nay bạn đã dùng hết lượt nói với Uni, mai nói tiếp nhé';

  @override
  String get errAiUnauthorized => 'Bạn đăng nhập lại để nói chuyện với Uni nhé';

  @override
  String get errAiBadResponse => 'Uni bị rối một chút, thử lại nhé';

  @override
  String get errMicDenied => 'Mic đang bị chặn, bạn gõ chữ nhé';

  @override
  String get errSpeechUnsupported => 'Ở đây chưa nói được, bạn gõ chữ nhé';

  @override
  String get errSpeechModel => 'Chưa chuẩn bị được mic, bạn gõ chữ nhé';

  @override
  String get errSpeechNotHeard => 'Uni chưa nghe rõ, bạn bấm mic nói lại nhé';

  @override
  String get convEnd => 'Kết thúc';

  @override
  String get convOnline => 'Online';

  @override
  String get convInfo => 'Cách dùng khung chat';

  @override
  String get convInfoSpeak =>
      'Bấm mic rồi nói, bấm lần nữa để dừng. Không tiện nói thì bấm bàn phím để gõ.';

  @override
  String get convInfoFix => 'Từ tô đỏ là chỗ cần sửa. Bấm vào để xem vì sao.';

  @override
  String get convInfoEnd => 'Bấm X để kết thúc và xem tổng kết.';

  @override
  String get convStatusNoAi => 'Chế độ luyện: chưa nối AI';

  @override
  String get convStatusThinking => 'Đang nghĩ…';

  @override
  String get convMicStart => 'Bấm để nói';

  @override
  String get convMicStop => 'Bấm để dừng';

  @override
  String get convMicLocked => 'Chờ Uni nói xong';

  @override
  String get convPreparingMic => 'Đang chuẩn bị mic…';

  @override
  String get convTypeHint => 'Nhập tin nhắn…';

  @override
  String get convSend => 'Gửi';

  @override
  String get convUseKeyboard => 'Gõ chữ';

  @override
  String get convUseMic => 'Nói bằng mic';

  @override
  String get convRetry => 'Thử lại';

  @override
  String get reviewMistakes => 'Chỗ cần sửa';

  @override
  String get reviewNoMistakes => 'Không có lỗi nào, giỏi lắm';

  @override
  String get reviewPhrases => 'Cách nói tự nhiên hơn';

  @override
  String get reviewVocab => 'Từ vựng nên học';

  @override
  String get reviewLoading => 'Uni đang viết nhận xét…';

  @override
  String get reviewDone => 'Xong';

  @override
  String listenTo(String text) {
    return 'Nghe: $text';
  }

  @override
  String get wordSave => 'Thêm vào flashcard';

  @override
  String get wordSaved => 'Đã thêm';

  @override
  String reviewSummary(int ok, int total) {
    return 'Đúng $ok trong $total câu';
  }

  @override
  String reviewFixes(int fixes) {
    return 'Có $fixes chỗ cần sửa';
  }

  @override
  String get reviewUnchecked => 'Uni chưa kịp chấm câu cuối';

  @override
  String convMistake(String word) {
    return '$word: có lỗi, bấm để xem cách sửa';
  }

  @override
  String wordsSaved(int saved, int total) {
    return '$saved/$total từ đã lưu';
  }

  @override
  String get grammarIntro =>
      'Mỗi lượt 10 câu trắc nghiệm. Sai câu nào, Uni giải thích câu đó bằng tiếng Việt.';

  @override
  String progressToday(int done, int goal) {
    return 'Hôm nay $done/$goal';
  }

  @override
  String progressDays(int studied, int total, int met) {
    return 'Có học $studied trong $total ngày, đạt mục tiêu $met ngày';
  }

  @override
  String get progressStudied => 'Có học';

  @override
  String get progressGoalMet => 'Đạt mục tiêu';

  @override
  String get progressWords => 'Từ đã lưu';

  @override
  String get flashEmpty =>
      'Chưa có thẻ nào. Lưu từ ở phần Từ vựng hoặc sau mỗi buổi nói.';

  @override
  String get flashOpenVocabulary => 'Mở Từ vựng';

  @override
  String get flashLearning => 'chưa nhớ';

  @override
  String get flashKnown => 'đã nhớ';

  @override
  String flashReviewLearning(int count) {
    return 'Ôn $count từ chưa nhớ';
  }

  @override
  String flashReviewAll(int count) {
    return 'Ôn cả $count từ';
  }

  @override
  String get flashFlip => 'Chạm để xem nghĩa';

  @override
  String get flashNotYet => 'Chưa nhớ';

  @override
  String get flashGotIt => 'Đã nhớ';

  @override
  String flashResult(int known, int total) {
    return 'Nhớ $known trong $total từ';
  }

  @override
  String flashAgain(int count) {
    return 'Ôn lại $count từ chưa nhớ';
  }

  @override
  String quizLast(int score, int total) {
    return 'Lần trước $score/$total';
  }

  @override
  String quizStart(int count) {
    return 'Bắt đầu $count câu';
  }

  @override
  String quizProgress(int n, int total) {
    return 'Câu $n/$total';
  }

  @override
  String get quizRight => 'Đúng rồi';

  @override
  String quizWrong(String answer) {
    return 'Chưa đúng, đáp án là $answer';
  }

  @override
  String get quizNext => 'Câu tiếp';

  @override
  String get quizResults => 'Xem kết quả';

  @override
  String quizScore(int score, int total) {
    return '$score/$total câu đúng';
  }

  @override
  String get quizAgain => 'Làm lượt mới';

  @override
  String get answerRight => 'đáp án đúng';

  @override
  String get answerWrong => 'chưa đúng';
}
