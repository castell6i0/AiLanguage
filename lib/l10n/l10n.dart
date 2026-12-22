import 'package:flutter/widgets.dart';

import '../core/error/failure.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension FailureMessage on AppLocalizations {
  String failure(Failure f) => switch (f) {
        AuthFailure(code: AuthErrorCode.invalidEmail) => errInvalidEmail,
        AuthFailure(code: AuthErrorCode.invalidCredentials) => errInvalidCredentials,
        AuthFailure(code: AuthErrorCode.emailInUse) => errEmailInUse,
        AuthFailure(code: AuthErrorCode.weakPassword) => errWeakPassword,
        AuthFailure(code: AuthErrorCode.userDisabled) => errUserDisabled,
        AuthFailure(code: AuthErrorCode.tooManyRequests) => errTooManyRequests,
        AuthFailure(code: AuthErrorCode.emailNotConfirmed) => errEmailNotConfirmed,
        AuthFailure(code: AuthErrorCode.invalidCode) => errInvalidCode,
        PhotoFailure(error: PhotoError.tooLarge) => errPhotoTooLarge,
        PhotoFailure(error: PhotoError.unsupported) => errPhotoUnsupported,
        NetworkFailure() => errNetwork,
        CloudRequiredFailure() => errCloudRequired,
        DataFailure() => errData,
        UnexpectedFailure() => errUnknown,
        AiFailure(code: AiErrorCode.quota) => errAiQuota,
        AiFailure(code: AiErrorCode.dailyLimit) => errAiDailyLimit,
        AiFailure(code: AiErrorCode.unauthorized) => errAiUnauthorized,
        AiFailure(code: AiErrorCode.badResponse) => errAiBadResponse,
        SpeechFailure(error: SpeechError.micDenied) => errMicDenied,
        SpeechFailure(error: SpeechError.unsupported) => errSpeechUnsupported,
        SpeechFailure(error: SpeechError.modelLoad) => errSpeechModel,
        SpeechFailure(error: SpeechError.notHeard) => errSpeechNotHeard,
      };
}
