import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/auth/data/local_auth_repository.dart';
import 'package:ai_language/features/auth/domain/entities/sign_up_outcome.dart';
import 'package:ai_language/features/auth/domain/usecases/auth_usecases.dart';
import 'package:ai_language/features/profile/data/local_profile_repository.dart';
import 'package:ai_language/features/profile/domain/usecases/update_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late LocalAuthRepository auth;
  late LocalProfileRepository profiles;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    auth = LocalAuthRepository(prefs);
    profiles = LocalProfileRepository(prefs);
  });

  test('sign up creates a profile with the default daily goal', () async {
    final result = await SignUpWithEmail(auth, profiles)(
      const SignUpParams(name: 'Minh', email: 'Minh@Example.com', password: 'secret-1'),
    );
    final user = ((result as Ok).value as SignedUp).user;
    final profile = await profiles.watch(user.uid).first;

    expect(profile?.displayName, 'Minh');
    expect(profile?.email, 'minh@example.com');
    expect(profile?.dailyGoal, 10);
  });

  test('passwords are never stored in plain text', () async {
    await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret-1');
    final stored = prefs.getKeys().map((k) => prefs.get(k).toString()).join();
    expect(stored.contains('secret-1'), isFalse);
  });

  test('sign in rejects a wrong password and accepts the right one', () async {
    await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret-1');
    await auth.signOut();

    final wrong = await auth.signIn(email: 'an@example.com', password: 'nope123');
    expect((wrong as Err).failure, isA<AuthFailure>());

    final right = await auth.signIn(email: ' AN@example.com ', password: 'secret-1');
    expect(right.isOk, isTrue);
  });

  test('the same email cannot register twice', () async {
    await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret-1');
    final again = await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret-2');
    final failure = (again as Err).failure as AuthFailure;
    expect(failure.code, AuthErrorCode.emailInUse);
  });

  test('session survives an app restart', () async {
    await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret-1');
    final restarted = LocalAuthRepository(prefs);
    expect((await restarted.authStateChanges().first)?.email, 'an@example.com');
  });

  test('update profile rejects an empty name', () async {
    final outcome = await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret-1');
    final user = ((outcome as Ok).value as SignedUp).user;
    final profile = (await profiles.ensure(user) as Ok).value;
    final result = await UpdateProfile(profiles)(profile.copyWith(displayName: '   '));
    expect(result.isOk, isFalse);
  });

  test('update profile keeps the daily goal between 1 and 50', () async {
    final outcome = await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret-1');
    final user = ((outcome as Ok).value as SignedUp).user;
    final profile = (await profiles.ensure(user) as Ok).value;
    final update = UpdateProfile(profiles);
    expect((await update(profile.copyWith(dailyGoal: 0))).isOk, isFalse);
    expect((await update(profile.copyWith(dailyGoal: 51))).isOk, isFalse);
    expect((await update(profile.copyWith(dailyGoal: 50))).isOk, isTrue);
    expect((await profiles.watch(user.uid).first)?.dailyGoal, 50);
  });

  test('a new password needs 8 characters', () async {
    final short = await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret1');
    expect(((short as Err).failure as AuthFailure).code, AuthErrorCode.weakPassword);
    expect((await auth.signUp(name: 'An', email: 'an@example.com', password: 'secret-1')).isOk, isTrue);
  });

  test('email codes and password reset need the online server in local mode', () async {
    final reset = await auth.sendPasswordReset('an@example.com');
    expect((reset as Err).failure, isA<CloudRequiredFailure>());
  });
}
