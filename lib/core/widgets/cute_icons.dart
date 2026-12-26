import 'package:flutter/widgets.dart';

/// Phosphor Icons (MIT, see assets/fonts/PHOSPHOR_LICENSE.txt), duotone and bold styles.
@immutable
class CuteIconData {
  const CuteIconData(this.front, [this.back]);

  final IconData front;
  final IconData? back;
}

abstract final class CuteIcons {
  static const _duo = 'PhosphorDuotone';
  static const _bold = 'PhosphorBold';

  static const airplaneTilt = CuteIconData(IconData(0xe5d7, fontFamily: _duo), IconData(0xe5d6, fontFamily: _duo));
  static const arrowClockwise = CuteIconData(IconData(0xe037, fontFamily: _duo), IconData(0xe036, fontFamily: _duo));
  static const arrowLeft = CuteIconData(IconData(0xe059, fontFamily: _duo), IconData(0xe058, fontFamily: _duo));
  static const bookOpenText = CuteIconData(IconData(0xe8f3, fontFamily: _duo), IconData(0xe8f2, fontFamily: _duo));
  static const bowlFood = CuteIconData(IconData(0xeaa5, fontFamily: _duo), IconData(0xeaa4, fontFamily: _duo));
  static const brain = CuteIconData(IconData(0xe74f, fontFamily: _duo), IconData(0xe74e, fontFamily: _duo));
  static const briefcase = CuteIconData(IconData(0xe0ef, fontFamily: _duo), IconData(0xe0ee, fontFamily: _duo));
  static const buildings = CuteIconData(IconData(0xe105, fontFamily: _duo), IconData(0xe102, fontFamily: _duo));
  static const bus = CuteIconData(IconData(0xe107, fontFamily: _duo), IconData(0xe106, fontFamily: _duo));
  static const calendarHeart = CuteIconData(IconData(0xe8b1, fontFamily: _duo), IconData(0xe8b0, fontFamily: _duo));
  static const cameraPlus = CuteIconData(IconData(0xec59, fontFamily: _duo), IconData(0xec58, fontFamily: _duo));
  static const cards = CuteIconData(IconData(0xe0f9, fontFamily: _duo), IconData(0xe0f8, fontFamily: _duo));
  static const caretRight = CuteIconData(IconData(0xe13a, fontFamily: _bold));
  static const chatsCircle = CuteIconData(IconData(0xe17f, fontFamily: _duo), IconData(0xe17e, fontFamily: _duo));
  static const check = CuteIconData(IconData(0xe182, fontFamily: _bold));
  static const cloudCheck = CuteIconData(IconData(0xe1b1, fontFamily: _duo), IconData(0xe1b0, fontFamily: _duo));
  static const cloudSun = CuteIconData(IconData(0xe541, fontFamily: _duo), IconData(0xe540, fontFamily: _duo));
  static const coffee = CuteIconData(IconData(0xe1c3, fontFamily: _duo), IconData(0xe1c2, fontFamily: _duo));
  static const deviceMobile = CuteIconData(IconData(0xe1e1, fontFamily: _duo), IconData(0xe1e0, fontFamily: _duo));
  static const drop = CuteIconData(IconData(0xe211, fontFamily: _duo), IconData(0xe210, fontFamily: _duo));
  static const envelopeSimple = CuteIconData(IconData(0xe219, fontFamily: _duo), IconData(0xe218, fontFamily: _duo));
  static const eye = CuteIconData(IconData(0xe221, fontFamily: _duo), IconData(0xe220, fontFamily: _duo));
  static const eyeSlash = CuteIconData(IconData(0xe225, fontFamily: _duo), IconData(0xe224, fontFamily: _duo));
  static const flame = CuteIconData(IconData(0xe625, fontFamily: _duo), IconData(0xe624, fontFamily: _duo));
  static const gameController = CuteIconData(IconData(0xe26f, fontFamily: _duo), IconData(0xe26e, fontFamily: _duo));
  static const gearSix = CuteIconData(IconData(0xe273, fontFamily: _duo), IconData(0xe272, fontFamily: _duo));
  static const graduationCap = CuteIconData(IconData(0xe62d, fontFamily: _duo), IconData(0xe62c, fontFamily: _duo));
  static const handWaving = CuteIconData(IconData(0xe581, fontFamily: _duo), IconData(0xe580, fontFamily: _duo));
  static const hardDrives = CuteIconData(IconData(0xe2a1, fontFamily: _duo), IconData(0xe2a0, fontFamily: _duo));
  static const heart = CuteIconData(IconData(0xe2a9, fontFamily: _duo), IconData(0xe2a8, fontFamily: _duo));
  static const heartbeat = CuteIconData(IconData(0xe2ad, fontFamily: _duo), IconData(0xe2ac, fontFamily: _duo));
  static const house = CuteIconData(IconData(0xe2c3, fontFamily: _duo), IconData(0xe2c2, fontFamily: _duo));
  static const image = CuteIconData(IconData(0xe2cb, fontFamily: _duo), IconData(0xe2ca, fontFamily: _duo));
  static const info = CuteIconData(IconData(0xe2cf, fontFamily: _duo), IconData(0xe2ce, fontFamily: _duo));
  static const keyboard = CuteIconData(IconData(0xe2d9, fontFamily: _duo), IconData(0xe2d8, fontFamily: _duo));
  static const laptop = CuteIconData(IconData(0xe587, fontFamily: _duo), IconData(0xe586, fontFamily: _duo));
  static const leaf = CuteIconData(IconData(0xe2db, fontFamily: _duo), IconData(0xe2da, fontFamily: _duo));
  static const lockSimple = CuteIconData(IconData(0xe309, fontFamily: _duo), IconData(0xe308, fontFamily: _duo));
  static const microphone = CuteIconData(IconData(0xe327, fontFamily: _duo), IconData(0xe326, fontFamily: _duo));
  static const moon = CuteIconData(IconData(0xe331, fontFamily: _duo), IconData(0xe330, fontFamily: _duo));
  static const palette = CuteIconData(IconData(0xe6c9, fontFamily: _duo), IconData(0xe6c8, fontFamily: _duo));
  static const paperPlaneTilt = CuteIconData(IconData(0xe399, fontFamily: _duo), IconData(0xe398, fontFamily: _duo));
  static const password = CuteIconData(IconData(0xe753, fontFamily: _duo), IconData(0xe752, fontFamily: _duo));
  static const plant = CuteIconData(IconData(0xebaf, fontFamily: _duo), IconData(0xebae, fontFamily: _duo));
  static const puzzlePiece = CuteIconData(IconData(0xe597, fontFamily: _duo), IconData(0xe596, fontFamily: _duo));
  static const shieldCheck = CuteIconData(IconData(0xe40f, fontFamily: _duo), IconData(0xe40c, fontFamily: _duo));
  static const signIn = CuteIconData(IconData(0xe429, fontFamily: _duo), IconData(0xe428, fontFamily: _duo));
  static const signOut = CuteIconData(IconData(0xe42b, fontFamily: _duo), IconData(0xe42a, fontFamily: _duo));
  static const smiley = CuteIconData(IconData(0xe437, fontFamily: _duo), IconData(0xe436, fontFamily: _duo));
  static const speakerHigh = CuteIconData(IconData(0xe44b, fontFamily: _duo), IconData(0xe44a, fontFamily: _duo));
  static const stop = CuteIconData(IconData(0xe46d, fontFamily: _duo), IconData(0xe46c, fontFamily: _duo));
  static const student = CuteIconData(IconData(0xe73f, fontFamily: _duo), IconData(0xe73e, fontFamily: _duo));
  static const sun = CuteIconData(IconData(0xe473, fontFamily: _duo), IconData(0xe472, fontFamily: _duo));
  static const sunHorizon = CuteIconData(IconData(0xe5b7, fontFamily: _duo), IconData(0xe5b6, fontFamily: _duo));
  static const target = CuteIconData(IconData(0xe47d, fontFamily: _duo), IconData(0xe47c, fontFamily: _duo));
  static const translate = CuteIconData(IconData(0xe4a3, fontFamily: _duo), IconData(0xe4a2, fontFamily: _duo));
  static const trash = CuteIconData(IconData(0xe4a7, fontFamily: _duo), IconData(0xe4a6, fontFamily: _duo));
  static const user = CuteIconData(IconData(0xe4c3, fontFamily: _duo), IconData(0xe4c2, fontFamily: _duo));
  static const userPlus = CuteIconData(IconData(0xe4d1, fontFamily: _duo), IconData(0xe4d0, fontFamily: _duo));
  static const usersThree = CuteIconData(IconData(0xe68f, fontFamily: _duo), IconData(0xe68e, fontFamily: _duo));
  static const warningCircle = CuteIconData(IconData(0xe4e3, fontFamily: _duo), IconData(0xe4e2, fontFamily: _duo));
  static const x = CuteIconData(IconData(0xe4f6, fontFamily: _bold));
}

class CuteIcon extends StatelessWidget {
  const CuteIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.backOpacity = 0.25,
    this.backColor,
    this.semanticLabel,
  });

  final CuteIconData icon;
  final double size;
  final Color? color;
  final double backOpacity;

  /// Fills the icon's back layer with its own colour instead of a paler [color].
  final Color? backColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    final front = Icon(icon.front, size: size, color: ink, semanticLabel: semanticLabel);
    final back = icon.back;
    if (back == null) return front;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(back, size: size, color: backColor ?? ink.withValues(alpha: ink.a * backOpacity)),
          front,
        ],
      ),
    );
  }
}
