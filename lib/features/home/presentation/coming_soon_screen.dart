// The Progress tab until it opens: its constellation still dim, what it will do, and Uni asleep on the moon.
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/constellation.dart';
import '../../../core/widgets/page_shell.dart';
import '../../../core/widgets/uni.dart';
import '../../../l10n/l10n.dart';
import 'widgets/space_backdrop.dart';

const _shape = 'a9 69 36 22 63 95*/d6 e3 h1 m0 l4 i6*/ce cc ca c7/4f 8f/gf kf';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return PageShell(
      backdrop: const _SleepingUni(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: Alignment.centerLeft, child: Constellation(StarShape.parse(_shape), width: 264)),
          const SizedBox(height: Space.lg),
          Text(l.comingSoonTitle, style: text.titleMedium),
          const SizedBox(height: Space.xs),
          Text(l.soonProgress, style: text.bodyMedium),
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
