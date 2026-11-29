import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/utils/validators.dart';
import '../domain/entities/app_user.dart';
import '../domain/entities/sign_up_outcome.dart';
import '../domain/repositories/auth_repository.dart';

/// Offline stand-in used until Supabase is configured. Stores only salted hashes.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._prefs) {
    _current = _restoreSession();
  }

  static const _usersKey = 'localAuth.users';
  static const _sessionKey = 'localAuth.session';

  final SharedPreferences _prefs;
  final _changes = StreamController<AppUser?>.broadcast();
  final _random = Random.secure();
  AppUser? _current;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<Result<AppUser>> signIn({required String email, required String password}) async {
    final key = email.trim().toLowerCase();
    final record = _users()[key];
    if (record == null || _hash(password, record['salt'] as String) != record['hash']) {
      return const Err(AuthFailure(AuthErrorCode.invalidCredentials));
    }
    return Ok(await _startSession(_userFrom(key, record)));
  }

  @override
  Future<Result<SignUpOutcome>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    if (!Validators.isEmail(key)) return const Err(AuthFailure(AuthErrorCode.invalidEmail));
    if (!Validators.isPassword(password)) return const Err(AuthFailure(AuthErrorCode.weakPassword));
    final users = _users();
    if (users.containsKey(key)) return const Err(AuthFailure(AuthErrorCode.emailInUse));

    final salt = base64Url.encode(List.generate(16, (_) => _random.nextInt(256)));
    final record = <String, Object>{
      'uid': 'local-${List.generate(12, (_) => _random.nextInt(16).toRadixString(16)).join()}',
      'name': name.trim(),
      'salt': salt,
      'hash': _hash(password, salt),
    };
    users[key] = record;
    await _prefs.setString(_usersKey, jsonEncode(users));
    return Ok(SignedUp(await _startSession(_userFrom(key, record))));
  }

  @override
  Future<Result<AppUser>> verifyEmail({required String email, required String code}) async =>
      const Err(CloudRequiredFailure());

  @override
  Future<Result<void>> resendEmailCode(String email) async => const Err(CloudRequiredFailure());

  @override
  Future<Result<void>> sendPasswordReset(String email) async => const Err(CloudRequiredFailure());

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async =>
      const Err(CloudRequiredFailure());

  @override
  Future<Result<void>> signOut() async {
    await _prefs.remove(_sessionKey);
    _emit(null);
    return okVoid;
  }

  Future<AppUser> _startSession(AppUser user) async {
    await _prefs.setString(_sessionKey, user.uid);
    _emit(user);
    return user;
  }

  void _emit(AppUser? user) {
    _current = user;
    _changes.add(user);
  }

  AppUser? _restoreSession() {
    final uid = _prefs.getString(_sessionKey);
    if (uid == null) return null;
    for (final MapEntry(:key, :value) in _users().entries) {
      if (value['uid'] == uid) return _userFrom(key, value);
    }
    return null;
  }

  Map<String, Map<String, Object?>> _users() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, Map<String, Object?>.from(v as Map)));
  }

  AppUser _userFrom(String email, Map<String, Object?> r) =>
      AppUser(uid: r['uid'] as String, email: email, displayName: r['name'] as String?);

  static String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
}
