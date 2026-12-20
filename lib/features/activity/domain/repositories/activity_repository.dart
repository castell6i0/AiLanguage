// Records learning activities and reads them back as counts per Vietnam day.
import '../../../../core/result/result.dart';
import '../entities/activity.dart';

abstract interface class ActivityRepository {
  Future<Result<void>> log(ActivityKind kind, {String? ref});

  Future<Result<Map<DateTime, int>>> dailyCounts(int days);
}
