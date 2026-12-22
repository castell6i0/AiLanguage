abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class Radii {
  static const double control = 18;
  static const double card = 24;
  static const double sheet = 32;
}

abstract final class Motion {
  static const Duration quick = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 280);
  /// A star just earned: grows, turns once, then settles into its place.
  static const Duration starEarned = Duration(milliseconds: 900);
  /// The moe star page transition: pop, a short rest, then an unhurried zoom.
  static const Duration star = Duration(milliseconds: 2000);
  static const Duration starReverse = Duration(milliseconds: 1200);
  /// A star from Home's orbit opening its section: lift, twinkle, then bloom.
  static const Duration starLaunch = Duration(milliseconds: 2400);
}

const double kContentMaxWidth = 480;
