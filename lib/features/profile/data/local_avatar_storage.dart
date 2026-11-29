import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../domain/entities/photo_format.dart';
import '../domain/repositories/avatar_storage.dart';

class LocalAvatarStorage implements AvatarStorage {
  LocalAvatarStorage(this._prefs);

  final SharedPreferences _prefs;

  String _key(String path) => 'localAvatar.$path';

  @override
  Future<Result<String>> upload(String uid, Uint8List bytes, PhotoFormat format) async {
    final path = '$uid/${DateTime.now().millisecondsSinceEpoch}.${format.extension}';
    await _prefs.setString(_key(path), base64Encode(bytes));
    return Ok(path);
  }

  @override
  Future<Result<Uint8List>> download(String path) async {
    final raw = _prefs.getString(_key(path));
    return raw == null ? const Err(DataFailure('photo not found')) : Ok(base64Decode(raw));
  }

  @override
  Future<Result<void>> remove(String path) async {
    await _prefs.remove(_key(path));
    return okVoid;
  }
}
