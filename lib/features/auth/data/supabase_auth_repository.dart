import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/app_user.dart';
import '../domain/entities/sign_up_outcome.dart';
import '../domain/repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  static AppUser? _toUser(User? u) => u == null
      ? null
      : AppUser(uid: u.id, email: u.email ?? '', displayName: u.userMetadata?['display_name'] as String?);

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _toUser(_auth.currentUser);
    yield* _auth.onAuthStateChange.map((s) => _toUser(s.session?.user));
  }

  @override
  Future<Result<AppUser>> signIn({required String email, required String password}) => _guard(() async {
        final res = await _auth.signInWithPassword(email: email, password: password);
        return _toUser(res.user)!;
      });

  @override
  Future<Result<SignUpOutcome>> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _guard(() async {
        final res = await _auth.signUp(email: email, password: password, data: {'display_name': name});
        final user = res.user;
        if (user == null) throw const UnexpectedFailure('signUp returned no user');
        // With email confirmation on, an existing address comes back as a user without identities.
        if (user.identities?.isEmpty ?? false) throw const AuthFailure(AuthErrorCode.emailInUse);
        if (res.session == null) return NeedsEmailCode(email);
        return SignedUp(_toUser(user)!);
      });

  @override
  Future<Result<AppUser>> verifyEmail({required String email, required String code}) => _guard(() async {
        final res = await _auth.verifyOTP(email: email, token: code, type: OtpType.signup);
        return _toUser(res.user)!;
      });

  @override
  Future<Result<void>> resendEmailCode(String email) =>
      _guard(() => _auth.resend(email: email, type: OtpType.signup));

  @override
  Future<Result<void>> sendPasswordReset(String email) => _guard(() => _auth.resetPasswordForEmail(email));

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      _guard(() async {
        await _auth.verifyOTP(email: email, token: code, type: OtpType.recovery);
        await _auth.updateUser(UserAttributes(password: newPassword));
      });

  @override
  Future<Result<void>> signOut() => _guard(_auth.signOut);

  Future<Result<T>> _guard<T>(Future<T> Function() run) => guard(run, _failureFor);

  static Failure _failureFor(Object e) {
    if (e is! AuthException) return UnexpectedFailure(e.toString());
    if (e is AuthRetryableFetchException) return NetworkFailure(e.message);
    if (e is AuthWeakPasswordException) return AuthFailure(AuthErrorCode.weakPassword, e.message);
    return switch (e.code) {
      'invalid_credentials' => AuthFailure(AuthErrorCode.invalidCredentials, e.message),
      'email_not_confirmed' => AuthFailure(AuthErrorCode.emailNotConfirmed, e.message),
      'user_already_exists' || 'email_exists' => AuthFailure(AuthErrorCode.emailInUse, e.message),
      'weak_password' => AuthFailure(AuthErrorCode.weakPassword, e.message),
      'email_address_invalid' => AuthFailure(AuthErrorCode.invalidEmail, e.message),
      'user_banned' => AuthFailure(AuthErrorCode.userDisabled, e.message),
      'over_request_rate_limit' ||
      'over_email_send_rate_limit' =>
        AuthFailure(AuthErrorCode.tooManyRequests, e.message),
      'otp_expired' || 'otp_disabled' => AuthFailure(AuthErrorCode.invalidCode, e.message),
      _ => UnexpectedFailure('${e.code}: ${e.message}'),
    };
  }
}
