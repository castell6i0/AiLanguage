// A vocabulary topic as a star with its icon: gold rises from the bottom as its words are saved.
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/icon_star.dart';
import '../../../../core/widgets/uni.dart';

/// A new topic takes one line here; without one it shows the open book.
const topicIcons = {
  'daily_life': CuteIcons.sunHorizon,
  'school': CuteIcons.student,
  'food_drinks': CuteIcons.bowlFood,
  'hobbies': CuteIcons.gameController,
  'feelings': CuteIcons.smiley,
  'family_friends': CuteIcons.usersThree,
  'home': CuteIcons.house,
  'weather_nature': CuteIcons.cloudSun,
  'getting_around': CuteIcons.bus,
  'phone_internet': CuteIcons.deviceMobile,
  'travel': CuteIcons.airplaneTilt,
  'work': CuteIcons.briefcase,
  'health': CuteIcons.heartbeat,
  'technology': CuteIcons.laptop,
  'environment': CuteIcons.leaf,
  'education': CuteIcons.graduationCap,
  'arts_media': CuteIcons.palette,
  'communication': CuteIcons.chatsCircle,
  'mind_emotions': CuteIcons.brain,
  'society': CuteIcons.buildings,
};

class TopicStar extends StatelessWidget {
  const TopicStar({
    super.key,
    required this.topicId,
    required this.saved,
    required this.total,
    required this.radius,
    this.uniSize,
  });

  final String topicId;
  final int saved;
  final int total;
  final double radius;

  /// Shows Uni peeking from the star's left side.
  final double? uniSize;

  static const _fill = Color(0xFFFFF0BF);

  @override
  Widget build(BuildContext context) {
    final star = TweenAnimationBuilder<double>(
      tween: Tween(end: total == 0 ? 0 : saved / total),
      duration: MotionScope.of(context) ? Motion.medium : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, rise, _) =>
          IconStar(radius: radius, fill: _fill, icon: topicIcons[topicId] ?? CuteIcons.bookOpenText, rise: rise),
    );
    return ExcludeSemantics(
      child: switch (uniSize) {
        null => star,
        final uni => Stack(
          clipBehavior: Clip.none,
          children: [
            star,
            Positioned(
              left: -uni * 0.6,
              top: radius * 1.1 - uni / 2,
              child: Uni(
                size: uni,
                orbit: false,
                face: UniFace(joy: saved == total ? 1 : 0),
              ),
            ),
          ],
        ),
      },
    );
  }
}
