enum AuthErrorCode {
  invalidEmail,
  invalidCredentials,
  emailInUse,
  weakPassword,
  userDisabled,
  tooManyRequests,
  emailNotConfirmed,
  invalidCode,
}

enum PhotoError { tooLarge, unsupported }

sealed class Failure implements Exception {
  const Failure([this.debugMessage]);

  final String? debugMessage;

  @override
  String toString() => '$runtimeType(${debugMessage ?? ''})';
}

final class AuthFailure extends Failure {
  const AuthFailure(this.code, [super.debugMessage]);

  final AuthErrorCode code;
}

final class PhotoFailure extends Failure {
  const PhotoFailure(this.error, [super.debugMessage]);

  final PhotoError error;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.debugMessage]);
}

final class CloudRequiredFailure extends Failure {
  const CloudRequiredFailure([super.debugMessage]);
}

final class DataFailure extends Failure {
  const DataFailure([super.debugMessage]);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.debugMessage]);
}

enum AiErrorCode { quota, dailyLimit, unauthorized, badResponse }

final class AiFailure extends Failure {
  const AiFailure(this.code, [super.debugMessage]);

  final AiErrorCode code;
}

enum SpeechError { micDenied, unsupported, modelLoad, notHeard }

final class SpeechFailure extends Failure {
  const SpeechFailure(this.error, [super.debugMessage]);

  final SpeechError error;
}
