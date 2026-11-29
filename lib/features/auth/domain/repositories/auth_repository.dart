import '../../../../core/result/result.dart';
import '../entities/app_user.dart';
import '../entities/sign_up_outcome.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<Result<AppUser>> signIn({required String email, required String password});

  Future<Result<SignUpOutcome>> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Result<AppUser>> verifyEmail({required String email, required String code});

  Future<Result<void>> resendEmailCode(String email);

  Future<Result<void>> sendPasswordReset(String email);

  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<Result<void>> signOut();
}
