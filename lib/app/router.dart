import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/motion/fade_through_stack.dart';
import '../core/motion/star_page.dart';
import '../core/theme/app_tokens.dart';
import '../features/auth/presentation/auth_providers.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/hello_screen.dart';
import '../features/auth/presentation/screens/sign_in_screen.dart';
import '../features/auth/presentation/screens/sign_up_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/verify_email_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/conversation/domain/entities/scenario.dart';
import '../features/conversation/presentation/conversation_providers.dart';
import '../features/conversation/presentation/screens/chat_screen.dart';
import '../features/conversation/presentation/screens/review_screen.dart';
import '../features/conversation/presentation/screens/scenario_picker_screen.dart';
import '../features/flashcards/presentation/screens/flashcard_review_screen.dart';
import '../features/flashcards/presentation/screens/flashcards_screen.dart';
import '../features/grammar/presentation/screens/grammar_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/home/presentation/home_tab.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/progress/presentation/screens/progress_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/vocabulary/presentation/screens/topic_screen.dart';
import '../features/vocabulary/presentation/screens/topics_screen.dart';
import '../features/vocabulary/presentation/screens/word_screen.dart';
import 'routes.dart';

final splashDelayProvider = FutureProvider<void>(
  (ref) => Future<void>.delayed(const Duration(milliseconds: 1200)),
);

GoRoute _star(
  String path,
  Widget Function(GoRouterState state) build, {
  List<RouteBase> routes = const [],
  GlobalKey<NavigatorState>? parent,
  GoRouterRedirect? redirect,
}) {
  return GoRoute(
    path: path,
    redirect: redirect,
    parentNavigatorKey: parent,
    routes: routes,
    pageBuilder: (context, state) => StarPage(key: state.pageKey, name: state.name, child: build(state)),
  );
}

/// A quick fade, for pages opened many times in a row, where the star would be a wait.
GoRoute _fade(
  String path,
  Widget Function(GoRouterState state) build, {
  List<RouteBase> routes = const [],
  GlobalKey<NavigatorState>? parent,
  Duration duration = Motion.medium,
}) {
  return GoRoute(
    path: path,
    parentNavigatorKey: parent,
    routes: routes,
    pageBuilder: (context, state) => CustomTransitionPage(
      key: state.pageKey,
      name: state.name,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
      child: build(state),
    ),
  );
}

/// A tab's first page: the bar's own animation is the transition.
GoRoute _tab(String path, Widget Function(GoRouterState state) build, {List<RouteBase> routes = const []}) {
  return GoRoute(
    path: path,
    routes: routes,
    pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, name: state.name, child: build(state)),
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(splashDelayProvider, (_, _) => refresh.value++);

  // Pages opened from a tab (profile, settings, sections without a tab) cover
  // the whole screen, bottom bar included.
  final root = GlobalKey<NavigatorState>();

  final router = GoRouter(
    navigatorKey: root,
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
      if (isPublic) {
        // Just signed in or up: Uni says hello before Home opens.
        final firstTime = location.startsWith(AppRoutes.signUp) || location.startsWith(AppRoutes.verifyEmail);
        return AppRoutes.helloFor(firstTime: firstTime);
      }
      if (location == AppRoutes.splash || location == '/') return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.home),
      _star(AppRoutes.splash, (_) => const SplashScreen()),
      _star(AppRoutes.welcome, (_) => const WelcomeScreen(), routes: [
        _star('sign-in', (_) => const SignInScreen(), routes: [
          _star('forgot', (_) => const ForgotPasswordScreen()),
        ]),
        _star('sign-up', (_) => const SignUpScreen()),
        _star('verify', (state) => VerifyEmailScreen(email: state.extra is String ? state.extra! as String : null)),
      ]),
      // A soft fade in, so the star transition is saved for opening Home.
      _fade(
        AppRoutes.hello,
        (state) => HelloScreen(firstTime: state.uri.queryParameters['first'] == '1'),
        duration: const Duration(milliseconds: 500),
      ),
      StatefulShellRoute(
        pageBuilder: (context, state, shell) => StarPage(
          key: state.pageKey,
          name: state.name,
          child: HomeShell(shell: shell),
        ),
        navigatorContainerBuilder: (context, shell, children) =>
            FadeThroughStack(index: shell.currentIndex, children: children),
        branches: [
          for (final tab in HomeTab.values)
            StatefulShellBranch(
              routes: [
                if (tab == HomeTab.home)
                  _tab(AppRoutes.home, (_) => const HomeScreen(), routes: [
                    _star('profile', (_) => const ProfileScreen(), parent: root),
                    _star('settings', (_) => const SettingsScreen(), parent: root),
                    _star(
                      'flashcards',
                      (_) => const FlashcardsScreen(),
                      parent: root,
                      routes: [
                        _fade(
                          'review',
                          (state) => FlashcardReviewScreen(all: state.uri.queryParameters['all'] == '1'),
                          parent: root,
                        ),
                      ],
                    ),
                  ])
                else if (tab == HomeTab.conversation)
                  _tab(tab.location, (_) => const ScenarioPickerScreen(), routes: [
                    _star(
                      'chat/:scenario',
                      (state) => ChatScreen(
                        scenario: Scenario.fromId(state.pathParameters['scenario']) ?? Scenario.freeTalk,
                      ),
                      parent: root,
                    ),
                    _star(
                      'review',
                      (_) => switch (ref.read(finishedTalkProvider)) {
                        final talk? => ReviewScreen(talk: talk),
                        null => const SizedBox.shrink(),
                      },
                      parent: root,
                      // Reloading the page loses the talk.
                      redirect: (_, _) => ref.read(finishedTalkProvider) == null ? tab.location : null,
                    ),
                  ])
                else if (tab == HomeTab.vocabulary)
                  _tab(tab.location, (_) => const TopicsScreen(), routes: [
                    _fade(
                      ':topic',
                      (state) => TopicScreen(topicId: state.pathParameters['topic']!),
                      routes: [
                        _fade(
                          ':word',
                          (state) => WordScreen(
                            topicId: state.pathParameters['topic']!,
                            word: state.pathParameters['word']!,
                          ),
                        ),
                      ],
                    ),
                  ])
                else if (tab == HomeTab.grammar)
                  _tab(tab.location, (_) => const GrammarScreen())
                else
                  _tab(tab.location, (_) => const ProgressScreen()),
              ],
            ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
