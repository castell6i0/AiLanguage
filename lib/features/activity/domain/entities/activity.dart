// Learning activity kinds, the Vietnam calendar day, and streak + today's count from daily counts.
enum ActivityKind { turn, word, card, quiz }

DateTime vnDay(DateTime t) {
  final v = t.toUtc().add(const Duration(hours: 7));
  return DateTime.utc(v.year, v.month, v.day);
}

Duration untilNextVnDay(DateTime now) =>
    vnDay(now).add(const Duration(days: 1, hours: -7)).difference(now);

class ActivitySummary {
  const ActivitySummary({required this.streak, required this.doneToday, this.lastDays = const []});

  factory ActivitySummary.from(Map<DateTime, int> dailyCounts, DateTime now) {
    int count(DateTime day) => dailyCounts[day] ?? 0;
    final today = vnDay(now);
    var day = count(today) > 0 ? today : today.subtract(const Duration(days: 1));
    var streak = 0;
    while (count(day) > 0) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return ActivitySummary(
      streak: streak,
      doneToday: count(today),
      lastDays: [for (var ago = 34; ago >= 0; ago--) count(today.subtract(Duration(days: ago)))],
    );
  }

  static const none = ActivitySummary(streak: 0, doneToday: 0);

  final int streak;
  final int doneToday;

  /// Activities on each of the last 35 days, today last.
  final List<int> lastDays;
}
