// Activities for local mode: a count per Vietnam day for each user, kept in shared_preferences.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/activity.dart';
import '../domain/repositories/activity_repository.dart';

class LocalActivityRepository implements ActivityRepository {
  LocalActivityRepository(this._prefs, String uid) : _key = 'localActivity.$uid';

  final SharedPreferences _prefs;
  final String _key;

  Map<DateTime, int> _read() {
    try {
      final raw = _prefs.getString(_key);
      if (raw == null) return {};
      return {
        for (final MapEntry(:key, :value) in (jsonDecode(raw) as Map<String, dynamic>).entries)
          DateTime.parse(key): value as int,
      };
    } catch (e) {
      // Unreadable data starts over, so the next log writes a clean copy and the streak counts again.
      debugPrint('localActivity: $e');
      return {};
    }
  }

  @override
  Future<Result<void>> log(ActivityKind kind, {String? ref}) => guard(() async {
        final counts = _read();
        counts.update(vnDay(DateTime.now()), (n) => n + 1, ifAbsent: () => 1);
        await _prefs.setString(_key, jsonEncode({for (final e in counts.entries) e.key.toIso8601String(): e.value}));
      }, (e) => DataFailure(e.toString()));

  @override
  Future<Result<Map<DateTime, int>>> dailyCounts(int days) async {
    final from = vnDay(DateTime.now()).subtract(Duration(days: days));
    return Ok({for (final e in _read().entries) if (e.key.isAfter(from)) e.key: e.value});
  }
}
