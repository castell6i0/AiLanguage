// Streak and today's count across day boundaries in Vietnam time.
import 'package:ai_language/features/activity/domain/entities/activity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime d(int day) => DateTime.utc(2026, 12, day);
  final noonVn = DateTime.utc(2026, 12, 20, 5);

  test('days in a row up to today', () {
    final s = ActivitySummary.from({d(18): 2, d(19): 1, d(20): 3}, noonVn);
    expect((s.streak, s.doneToday), (3, 3));
  });

  test('nothing yet today keeps the streak that ended yesterday', () {
    final s = ActivitySummary.from({d(18): 2, d(19): 1}, noonVn);
    expect((s.streak, s.doneToday), (2, 0));
  });

  test('a missed day breaks the streak', () {
    expect(ActivitySummary.from({d(17): 5, d(20): 1}, noonVn).streak, 1);
    expect(ActivitySummary.from({d(17): 5, d(18): 1}, noonVn).streak, 0);
    expect(ActivitySummary.from({}, noonVn).streak, 0);
  });

  test('the last 35 days, today last, older ones left out', () {
    final days = ActivitySummary.from({d(20): 3, d(18): 2, DateTime.utc(2026, 11, 16): 7, DateTime.utc(2026, 11, 15): 9}, noonVn).lastDays;
    expect(days, hasLength(35));
    expect(days.sublist(32), [2, 0, 3]);
    expect(days.first, 7);
    expect(days.where((n) => n > 0), hasLength(3));
  });

  test('the day turns at midnight in Vietnam, not UTC', () {
    expect(vnDay(DateTime.utc(2026, 12, 19, 16, 59)), d(19));
    expect(vnDay(DateTime.utc(2026, 12, 19, 17)), d(20));
    final justAfterMidnightVn = DateTime.utc(2026, 12, 19, 17, 5);
    expect(ActivitySummary.from({d(19): 4}, justAfterMidnightVn).doneToday, 0);
  });

  test('the next day starts at the coming midnight in Vietnam', () {
    expect(untilNextVnDay(DateTime.utc(2026, 12, 19, 16, 59)), const Duration(minutes: 1));
    expect(untilNextVnDay(DateTime.utc(2026, 12, 19, 17)), const Duration(days: 1));
    expect(untilNextVnDay(noonVn), const Duration(hours: 12));
  });

  test('month and year boundaries', () {
    final s = ActivitySummary.from({DateTime.utc(2026, 12, 31): 1, DateTime.utc(2027, 1, 1): 1}, DateTime.utc(2027, 1, 1, 3));
    expect(s.streak, 2);
  });
}
