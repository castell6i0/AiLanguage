abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const signIn = '/welcome/sign-in';
  static const forgotPassword = '/welcome/sign-in/forgot';
  static const signUp = '/welcome/sign-up';
  static const verifyEmail = '/welcome/verify';
  static const home = '/home';
  static const profile = '/home/profile';
  static const settings = '/home/settings';

  static String comingSoon(String feature) => '/home/soon/$feature';
}
