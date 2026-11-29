import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/result/result.dart';
import '../../auth/domain/entities/app_user.dart';
import '../domain/entities/user_profile.dart';
import '../domain/repositories/profile_repository.dart';
import 'profile_mapper.dart';

class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._prefs);

  final SharedPreferences _prefs;
  final _changes = StreamController<UserProfile>.broadcast();

  String _key(String uid) => 'localProfile.$uid';

  UserProfile? _read(String uid) {
    final raw = _prefs.getString(_key(uid));
    return raw == null ? null : ProfileMapper.fromRow(jsonDecode(raw) as Map<String, dynamic>, uid: uid);
  }

  Future<void> _write(UserProfile p) async {
    await _prefs.setString(_key(p.uid), jsonEncode({
      ...ProfileMapper.toRow(p),
      'created_at': (p.createdAt ?? DateTime.now()).toIso8601String(),
    }));
    _changes.add(p);
  }

  @override
  Stream<UserProfile?> watch(String uid) async* {
    yield _read(uid);
    yield* _changes.stream.where((p) => p.uid == uid);
  }

  @override
  Future<Result<UserProfile>> ensure(AppUser user) async {
    final existing = _read(user.uid);
    if (existing != null) return Ok(existing);
    final profile = UserProfile.initial(user);
    await _write(profile);
    return Ok(profile);
  }

  @override
  Future<Result<void>> update(UserProfile profile) async {
    await _write(profile);
    return okVoid;
  }
}
