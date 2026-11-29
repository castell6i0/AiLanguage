import 'package:flutter/foundation.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../entities/app_user.dart';
import '../entities/sign_up_outcome.dart';
import '../repositories/auth_repository.dart';

final class SignInParams {
  const SignInParams({required this.email, required this.password});

  final String email;
  final String password;
}

final class SignUpParams {
  const SignUpParams({required this.name, required this.email, required this.password});

  final String name;
  final String email;
  final String password;
}

final class EmailCodeParams {
  const EmailCodeParams({required this.email, required this.code});

  final String email;
  final String code;
}

final class ResetPasswordParams {
  const ResetPasswordParams({required this.email, required this.code, required this.newPassword});

  final String email;
  final String code;
  final String newPassword;
}

class SignInWithEmail extends UseCase<AppUser, SignInParams> {
  const SignInWithEmail(this._auth, this._profiles);

  final AuthRepository _auth;
  final ProfileRepository _profiles;

  @override
  Future<Result<AppUser>> call(SignInParams params) async {
    final result = await _auth.signIn(email: params.email.trim(), password: params.password);
    if (result case Ok(:final value)) await _ensureProfile(_profiles, value);
    return result;
  }
}

class SignUpWithEmail extends UseCase<SignUpOutcome, SignUpParams> {
  const SignUpWithEmail(this._auth, this._profiles);

  final AuthRepository _auth;
  final ProfileRepository _profiles;

  @override
  Future<Result<SignUpOutcome>> call(SignUpParams params) async {
    final result = await _auth.signUp(
      name: params.name.trim(),
      email: params.email.trim(),
      password: params.password,
    );
    if (result case Ok(value: SignedUp(:final user))) await _ensureProfile(_profiles, user);
    return result;
  }
}

class VerifyEmail extends UseCase<AppUser, EmailCodeParams> {
  const VerifyEmail(this._auth, this._profiles);

  final AuthRepository _auth;
  final ProfileRepository _profiles;

  @override
  Future<Result<AppUser>> call(EmailCodeParams params) async {
    final result = await _auth.verifyEmail(email: params.email.trim(), code: params.code.trim());
    if (result case Ok(:final value)) await _ensureProfile(_profiles, value);
    return result;
  }
}

class ResendEmailCode extends UseCase<void, String> {
  const ResendEmailCode(this._auth);

  final AuthRepository _auth;

  @override
  Future<Result<void>> call(String email) => _auth.resendEmailCode(email.trim());
}

class SendPasswordReset extends UseCase<void, String> {
  const SendPasswordReset(this._auth);

  final AuthRepository _auth;

  @override
  Future<Result<void>> call(String email) => _auth.sendPasswordReset(email.trim());
}

class ResetPassword extends UseCase<void, ResetPasswordParams> {
  const ResetPassword(this._auth);

  final AuthRepository _auth;

  @override
  Future<Result<void>> call(ResetPasswordParams params) => _auth.resetPassword(
        email: params.email.trim(),
        code: params.code.trim(),
        newPassword: params.newPassword,
      );
}

class SignOut extends UseCase<void, NoParams> {
  const SignOut(this._auth);

  final AuthRepository _auth;

  @override
  Future<Result<void>> call(NoParams params) => _auth.signOut();
}

Future<void> _ensureProfile(ProfileRepository profiles, AppUser user) async {
  final ensured = await profiles.ensure(user);
  if (ensured case Err(:final failure)) debugPrint('Profile not ready: $failure');
}
