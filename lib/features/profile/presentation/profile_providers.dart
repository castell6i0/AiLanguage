import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/backend_mode.dart';
import '../../../core/di/core_providers.dart';
import '../../../core/result/result.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/local_avatar_storage.dart';
import '../data/local_profile_repository.dart';
import '../data/supabase_avatar_storage.dart';
import '../data/supabase_profile_repository.dart';
import '../domain/entities/user_profile.dart';
import '../domain/repositories/avatar_storage.dart';
import '../domain/repositories/profile_repository.dart';
import '../domain/usecases/profile_photo.dart';
import '../domain/usecases/update_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
    BackendMode.local => LocalProfileRepository(ref.watch(sharedPreferencesProvider)),
  },
);

final avatarStorageProvider = Provider<AvatarStorage>(
  (ref) => switch (ref.watch(backendModeProvider)) {
    BackendMode.supabase => SupabaseAvatarStorage(ref.watch(supabaseClientProvider)),
    BackendMode.local => LocalAvatarStorage(ref.watch(sharedPreferencesProvider)),
  },
);

final currentProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(profileRepositoryProvider).watch(user.uid);
});

final profilePhotoProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, path) async {
  return switch (await ref.watch(avatarStorageProvider).download(path)) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
});

final imagePickerProvider = Provider((ref) => ImagePicker());

final updateProfileProvider = Provider((ref) => UpdateProfile(ref.watch(profileRepositoryProvider)));

final changeProfilePhotoProvider = Provider(
  (ref) => ChangeProfilePhoto(ref.watch(profileRepositoryProvider), ref.watch(avatarStorageProvider)),
);

final removeProfilePhotoProvider = Provider(
  (ref) => RemoveProfilePhoto(ref.watch(profileRepositoryProvider), ref.watch(avatarStorageProvider)),
);
