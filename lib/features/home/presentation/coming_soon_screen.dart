// A section that is not open yet: its constellation still dim, what it will do, and Uni asleep on the moon.
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/constellation.dart';
import '../../../core/widgets/page_shell.dart';
import '../../../core/widgets/uni.dart';
import '../../../l10n/l10n.dart';
import 'learning_feature.dart';
import 'widgets/space_backdrop.dart';

const _shapes = {
  LearningFeature.grammar: '44 94 91 e1 e4 j4 j7 m7 mb jb jf ef ec 9c 9f 4f 4b 7b 77 47*',
  LearningFeature.flashcards: '34 94 f4 f9 ff 9f 3f 39*/68 c8/6b ab/71 b1 g1 k1 k5 k9 kc hc',
  LearningFeature.progress: 'a9 69 36 22 63 95*/d6 e3 h1 m0 l4 i6*/ce cc ca c7/4f 8f/gf kf',
};

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.feature, this.inTab = false});

  final LearningFeature? feature;

  /// Shown as a tab of the bottom bar, which already names it and leads back Home.
  final bool inTab;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final shape = _shapes[feature];
    return PageShell(
      leading: inTab ? null : const AppBackButton(fallback: AppRoutes.home, plain: true),
      title: inTab ? null : feature?.title(l) ?? '',
      backdrop: const _SleepingUni(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shape != null) ...[
            Align(alignment: Alignment.centerLeft, child: Constellation(StarShape.parse(shape), width: 264)),
            const SizedBox(height: Space.lg),
          ],
          Text(l.comingSoonTitle, style: text.titleMedium),
          const SizedBox(height: Space.xs),
          if (feature != null) Text(feature!.soon(l), style: text.bodyMedium),
        ],
      ),
    );
  }
}

class _SleepingUni extends StatelessWidget {
  const _SleepingUni();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const HorizonMoon(),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 28, bottom: 64),
              child: Transform.rotate(angle: 0.24, child: const Uni(size: 124, orbit: false, mood: UniMood.sleepy)),
            ),
          ),
        ),
      ),
    ],
  );
}
