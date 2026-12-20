// Local-mode activities: counted per day, kept apart per user, survive a restart.
import 'package:ai_language/features/activity/data/local_activity_repository.dart';
import 'package:ai_language/features/activity/domain/entities/activity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('logs add up for today and stay with their user', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final minh = LocalActivityRepository(prefs, 'minh');
    await minh.log(ActivityKind.turn, ref: 'free_talk');
    await minh.log(ActivityKind.word);

    final today = vnDay(DateTime.now());
    final reopened = await LocalActivityRepository(prefs, 'minh').dailyCounts(30);
    expect(reopened.fold((_) => null, (c) => c), {today: 2});
    final other = await LocalActivityRepository(prefs, 'lan').dailyCounts(30);
    expect(other.fold((_) => null, (c) => c), isEmpty);
  });

  for (final (name, bad) in [('not json', '{oops'), ('wrong shape', '[1, 2]'), ('bad date', '{"x": 1}')]) {
    test('unreadable data ($name) reads as empty and the next log starts over', () async {
      SharedPreferences.setMockInitialValues({'localActivity.minh': bad});
      final repo = LocalActivityRepository(await SharedPreferences.getInstance(), 'minh');
      expect((await repo.dailyCounts(30)).fold((_) => null, (c) => c), isEmpty);
      expect((await repo.log(ActivityKind.turn)).isOk, isTrue);
      expect((await repo.dailyCounts(30)).fold((_) => null, (c) => c), {vnDay(DateTime.now()): 1});
    });
  }
}
