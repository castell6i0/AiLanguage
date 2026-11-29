import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/motion/droplet_page.dart';
import '../features/auth/presentation/auth_providers.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/sign_in_screen.dart';
import '../features/auth/presentation/screens/sign_up_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/verify_email_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/home/presentation/coming_soon_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home/presentation/learning_feature.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import 'routes.dart';

final splashDelayProvider = FutureProvider<void>(
  (ref) => Future<void>.delayed(const Duration(milliseconds: 1200)),
);

GoRoute _droplet(String path, Widget Function(GoRouterState state) build, {List<RouteBase> routes = const []}) {
  return GoRoute(
    path: path,
    routes: routes,
    pageBuilder: (context, state) => DropletPage(key: state.pageKey, name: state.name, child: build(state)),
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(splashDelayProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final ready = ref.read(splashDelayProvider).hasValue && (auth.hasValue || auth.hasError);
      final location = state.matchedLocation;
      if (!ready) return location == AppRoutes.splash ? null : AppRoutes.splash;

      final signedIn = auth.value != null;
      final isPublic = location.startsWith(AppRoutes.welcome);
      if (!signedIn) return isPublic ? null : AppRoutes.welcome;
      if (isPublic || location == AppRoutes.splash || location == '/') return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.home),
      _droplet(AppRoutes.splash, (_) => const SplashScreen()),
      _droplet(AppRoutes.welcome, (_) => const WelcomeScreen(), routes: [
        _droplet('sign-in', (_) => const SignInScreen(), routes: [
          _droplet('forgot', (_) => const ForgotPasswordScreen()),
        ]),
        _droplet('sign-up', (_) => const SignUpScreen()),
        _droplet('verify', (state) => VerifyEmailScreen(email: state.extra is String ? state.extra! as String : null)),
      ]),
      _droplet(AppRoutes.home, (_) => const HomeScreen(), routes: [
        _droplet('profile', (_) => const ProfileScreen()),
        _droplet('settings', (_) => const SettingsScreen()),
        _droplet(
          'soon/:feature',
          (state) => ComingSoonScreen(feature: LearningFeature.fromId(state.pathParameters['feature'])),
        ),
      ]),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
