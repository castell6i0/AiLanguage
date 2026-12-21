// Changing the daily goal and the English level on the profile screen: saving, bad data, screen reader and wording.
import 'package:ai_language/core/di/core_providers.dart';
import 'package:ai_language/core/theme/app_colors.dart';
import 'package:ai_language/features/profile/data/local_profile_repository.dart';
import 'package:ai_language/features/profile/data/profile_mapper.dart';
import 'package:ai_language/features/profile/domain/entities/user_profile.dart';
import 'package:ai_language/features/profile/presentation/profile_providers.dart';
import 'package:ai_language/features/profile/presentation/profile_screen.dart';
import 'package:ai_language/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profile = UserProfile(uid: 'u1', email: 'minh@example.com', displayName: 'Minh');

Future<LocalProfileRepository> _pump(WidgetTester tester, UserProfile profile) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = LocalProfileRepository(prefs);
  await repo.update(profile);

  final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const ProfileScreen())]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      profileRepositoryProvider.overrideWithValue(repo),
      currentProfileProvider.overrideWith((ref) => repo.watch(profile.uid)),
    ],
    child: MaterialApp.router(
      theme: ThemeData(extensions: const [AppColors.light]),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: router,
    ),
  ));
  await tester.pump(const Duration(milliseconds: 500));
  return repo;
}

void main() {
  testWidgets('dragging the goal slider and saving stores the new goal', (tester) async {
    final repo = await _pump(tester, _profile);
    expect(find.text('10 hoạt động'), findsOneWidget);

    await tester.drag(find.byKey(ProfileScreen.goalSliderKey), const Offset(-1000, 0));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('1 hoạt động'), findsOneWidget);
    expect((await repo.watch('u1').first)?.dailyGoal, 10, reason: 'nothing saved before Save');

    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pump(const Duration(milliseconds: 500));
    expect((await repo.watch('u1').first)?.dailyGoal, 1);
  });

  testWidgets('a stored goal outside 1-50 still opens the profile, held at the nearest end', (tester) async {
    await _pump(tester, _profile.copyWith(dailyGoal: 100));
    expect(tester.takeException(), isNull);
    expect(find.text('50 hoạt động'), findsOneWidget);
  });

  testWidgets('screen readers hear the slider by name with its value, once', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _profile);
    expect(
      tester.getSemantics(find.byKey(ProfileScreen.goalSliderKey)),
      isSemantics(label: 'Mục tiêu mỗi ngày', value: '10 hoạt động', isSlider: true),
    );
    expect(find.bySemanticsLabel('Mục tiêu mỗi ngày'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('picking a level and saving stores it', (tester) async {
    final repo = await _pump(tester, _profile);
    await tester.tap(find.text('Trung cấp'));
    await tester.pump(const Duration(milliseconds: 500));
    expect((await repo.watch('u1').first)?.level, LearnerLevel.beginner, reason: 'nothing saved before Save');

    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pump(const Duration(milliseconds: 500));
    expect((await repo.watch('u1').first)?.level, LearnerLevel.intermediate);
  });

  test('a profile saved before levels existed, or with an unknown one, is a beginner', () {
    expect(ProfileMapper.fromRow(const {'id': 'u1'}).level, LearnerLevel.beginner);
    expect(ProfileMapper.fromRow(const {'id': 'u1', 'level': 'expert'}).level, LearnerLevel.beginner);
    expect(ProfileMapper.fromRow(const {'id': 'u1', 'level': 'advanced'}).level, LearnerLevel.advanced);
  });

  test('English counts one activity in the singular', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.profileGoalValue(1), '1 activity');
    expect(en.profileGoalValue(2), '2 activities');
    expect(en.dailyGoalProgress(0, 1), '0 of 1 activity');
    expect(en.dailyGoalProgress(3, 10), '3 of 10 activities');
  });
}
