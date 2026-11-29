import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../entities/photo_format.dart';

abstract interface class AvatarStorage {
  /// Saves the photo under the user's own folder and returns its storage path.
  Future<Result<String>> upload(String uid, Uint8List bytes, PhotoFormat format);

  Future<Result<Uint8List>> download(String path);

  Future<Result<void>> remove(String path);
}
