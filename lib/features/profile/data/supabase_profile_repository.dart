import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../../auth/domain/entities/app_user.dart';
import '../domain/entities/user_profile.dart';
import '../domain/repositories/profile_repository.dart';
import 'profile_mapper.dart';

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  static const _table = 'profiles';
  static const _columns = 'id, email, display_name, avatar, daily_goal, level, photo_path, created_at';

  final SupabaseClient _client;
  final _changes = StreamController<UserProfile>.broadcast();

  Future<UserProfile?> _fetch(String uid) async {
    final row = await _client.from(_table).select(_columns).eq('id', uid).maybeSingle();
    return row == null ? null : ProfileMapper.fromRow(row);
  }

  @override
  Stream<UserProfile?> watch(String uid) async* {
    yield await _fetch(uid);
    yield* _changes.stream.where((p) => p.uid == uid);
  }

  @override
  Future<Result<UserProfile>> ensure(AppUser user) => _guard(() async {
        final existing = await _fetch(user.uid);
        if (existing != null) return existing;
        final row = await _client
            .from(_table)
            .insert({'id': user.uid, ...ProfileMapper.toRow(UserProfile.initial(user))})
            .select(_columns)
            .single();
        final profile = ProfileMapper.fromRow(row);
        _changes.add(profile);
        return profile;
      });

  @override
  Future<Result<void>> update(UserProfile p) => _guard(() async {
        final row = await _client
            .from(_table)
            .update({
              'display_name': p.displayName,
              'avatar': p.avatar,
              'daily_goal': p.dailyGoal,
              'level': p.level.name,
              'photo_path': p.photoPath,
            })
            .eq('id', p.uid)
            .select(_columns)
            .single();
        _changes.add(ProfileMapper.fromRow(row));
      });

  Future<Result<T>> _guard<T>(Future<T> Function() run) => guard(
        run,
        (e) => e is PostgrestException ? DataFailure('${e.code}: ${e.message}') : UnexpectedFailure(e.toString()),
      );
}
