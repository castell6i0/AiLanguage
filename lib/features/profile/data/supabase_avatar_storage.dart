import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/photo_format.dart';
import '../domain/repositories/avatar_storage.dart';

/// Private bucket. Storage policies only allow a user to touch files inside their own `{uid}/` folder.
class SupabaseAvatarStorage implements AvatarStorage {
  SupabaseAvatarStorage(this._client);

  static const bucket = 'avatars';

  final SupabaseClient _client;

  StorageFileApi get _files => _client.storage.from(bucket);

  @override
  Future<Result<String>> upload(String uid, Uint8List bytes, PhotoFormat format) => _guard(() async {
        final path = '$uid/${DateTime.now().millisecondsSinceEpoch}.${format.extension}';
        await _files.uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: format.mimeType, cacheControl: '31536000'),
        );
        return path;
      });

  @override
  Future<Result<Uint8List>> download(String path) => _guard(() => _files.download(path));

  @override
  Future<Result<void>> remove(String path) => _guard(() => _files.remove([path]));

  Future<Result<T>> _guard<T>(Future<T> Function() run) => guard(run, (e) {
        if (e is! StorageException) return UnexpectedFailure(e.toString());
        return switch (e.statusCode) {
          '413' => PhotoFailure(PhotoError.tooLarge, e.message),
          '415' => PhotoFailure(PhotoError.unsupported, e.message),
          _ => DataFailure('${e.statusCode}: ${e.message}'),
        };
      });
}
