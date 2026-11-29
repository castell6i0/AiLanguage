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
  static const Duration droplet = Duration(milliseconds: 760);
  static const Duration dropletReverse = Duration(milliseconds: 540);
}

const double kContentMaxWidth = 480;
