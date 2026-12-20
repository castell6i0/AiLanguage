// Activities in the Supabase `activities` table, counted per day by the `activity_daily_counts` RPC.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/activity.dart';
import '../domain/repositories/activity_repository.dart';

class SupabaseActivityRepository implements ActivityRepository {
  SupabaseActivityRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Result<void>> log(ActivityKind kind, {String? ref}) =>
      _guard(() => _client.from('activities').insert({'kind': kind.name, 'ref': ref}));

  @override
  Future<Result<Map<DateTime, int>>> dailyCounts(int days) => _guard(() async {
        final rows = await _client.rpc('activity_daily_counts', params: {'since_days': days}) as List;
        return {
          for (final r in rows.cast<Map<String, dynamic>>())
            DateTime.parse('${r['day']}T00:00:00Z'): r['n'] as int,
        };
      });

  Future<Result<T>> _guard<T>(Future<T> Function() run) => guard(
        run,
        (e) => e is PostgrestException ? DataFailure('${e.code}: ${e.message}') : UnexpectedFailure(e.toString()),
      );
}
