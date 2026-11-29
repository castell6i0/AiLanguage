import 'dart:typed_data';

import 'package:ai_language/core/error/failure.dart';
import 'package:ai_language/core/result/result.dart';
import 'package:ai_language/features/auth/domain/entities/app_user.dart';
import 'package:ai_language/features/profile/data/local_avatar_storage.dart';
import 'package:ai_language/features/profile/data/local_profile_repository.dart';
import 'package:ai_language/features/profile/domain/entities/photo_format.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:ai_language/features/profile/domain/usecases/profile_photo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);
final _png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
final _webp = Uint8List.fromList([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50]);

void main() {
  late LocalProfileRepository profiles;
  late LocalAvatarStorage storage;
  late UserProfile profile;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    profiles = LocalProfileRepository(prefs);
    storage = LocalAvatarStorage(prefs);
    profile = (await profiles.ensure(const AppUser(uid: 'u1', email: 'na@example.test', displayName: 'Na')) as Ok<UserProfile>).value;
  });

  test('detects jpeg, png and webp by their bytes', () {
    expect(PhotoFormat.detect(_jpeg), PhotoFormat.jpeg);
    expect(PhotoFormat.detect(_png), PhotoFormat.png);
    expect(PhotoFormat.detect(_webp), PhotoFormat.webp);
    expect(PhotoFormat.detect(Uint8List.fromList('GIF89a'.codeUnits)), isNull);
  });

  test('a new photo is stored in the user folder and replaces the old one', () async {
    final change = ChangeProfilePhoto(profiles, storage);
    final first = (await change(ChangePhotoParams(profile: profile, bytes: _jpeg)) as Ok<UserProfile>).value;
    expect(first.photoPath, startsWith('u1/'));
    expect(first.photoPath, endsWith('.jpg'));

    await Future<void>.delayed(const Duration(milliseconds: 2));
    final second = (await change(ChangePhotoParams(profile: first, bytes: _png)) as Ok<UserProfile>).value;
    expect(second.photoPath, endsWith('.png'));
    expect((await storage.download(second.photoPath!)) as Ok<Uint8List>, isA<Ok<Uint8List>>());
    expect(await storage.download(first.photoPath!), isA<Err<Uint8List>>(), reason: 'old photo is cleaned up');
    expect((await profiles.watch('u1').first)?.photoPath, second.photoPath);
  });

  test('unsupported or oversized photos are rejected before upload', () async {
    final change = ChangeProfilePhoto(profiles, storage);
    final gif = await change(ChangePhotoParams(profile: profile, bytes: Uint8List.fromList('GIF89a'.codeUnits)));
    expect(((gif as Err).failure as PhotoFailure).error, PhotoError.unsupported);

    final huge = Uint8List(PhotoFormat.maxBytes + 1)..setAll(0, _jpeg);
    final big = await change(ChangePhotoParams(profile: profile, bytes: huge));
    expect(((big as Err).failure as PhotoFailure).error, PhotoError.tooLarge);
  });

  test('removing the photo clears the profile and deletes the file', () async {
    final withPhoto =
        (await ChangeProfilePhoto(profiles, storage)(ChangePhotoParams(profile: profile, bytes: _jpeg)) as Ok<UserProfile>)
            .value;
    final removed = (await RemoveProfilePhoto(profiles, storage)(withPhoto) as Ok<UserProfile>).value;
    expect(removed.photoPath, isNull);
    expect(await storage.download(withPhoto.photoPath!), isA<Err<Uint8List>>());
  });
}
