import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/photo_format.dart';
import '../entities/user_profile.dart';
import '../repositories/avatar_storage.dart';
import '../repositories/profile_repository.dart';

final class ChangePhotoParams {
  const ChangePhotoParams({required this.profile, required this.bytes});

  final UserProfile profile;
  final Uint8List bytes;
}

class ChangeProfilePhoto extends UseCase<UserProfile, ChangePhotoParams> {
  const ChangeProfilePhoto(this._profiles, this._storage);

  final ProfileRepository _profiles;
  final AvatarStorage _storage;

  @override
  Future<Result<UserProfile>> call(ChangePhotoParams params) async {
    final format = PhotoFormat.detect(params.bytes);
    if (format == null) return const Err(PhotoFailure(PhotoError.unsupported));
    if (params.bytes.length > PhotoFormat.maxBytes) return const Err(PhotoFailure(PhotoError.tooLarge));

    final previous = params.profile.photoPath;
    final String path;
    switch (await _storage.upload(params.profile.uid, params.bytes, format)) {
      case Ok(:final value):
        path = value;
      case Err(:final failure):
        return Err(failure);
    }

    final updated = params.profile.withPhoto(path);
    final saved = await _profiles.update(updated);
    if (saved case Err(:final failure)) {
      await _storage.remove(path);
      return Err(failure);
    }
    if (previous != null) await _cleanup(_storage, previous);
    return Ok(updated);
  }
}

class RemoveProfilePhoto extends UseCase<UserProfile, UserProfile> {
  const RemoveProfilePhoto(this._profiles, this._storage);

  final ProfileRepository _profiles;
  final AvatarStorage _storage;

  @override
  Future<Result<UserProfile>> call(UserProfile params) async {
    final previous = params.photoPath;
    if (previous == null) return Ok(params);
    final updated = params.withPhoto(null);
    final saved = await _profiles.update(updated);
    if (saved case Err(:final failure)) return Err(failure);
    await _cleanup(_storage, previous);
    return Ok(updated);
  }
}

Future<void> _cleanup(AvatarStorage storage, String path) async {
  final removed = await storage.remove(path);
  if (removed case Err(:final failure)) debugPrint('Old photo not removed: $failure');
}
