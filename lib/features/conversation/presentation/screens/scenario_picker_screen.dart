import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/learn_row.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/speech_bubble.dart';
import '../../../../core/widgets/uni.dart';
import '../../domain/entities/scenario.dart';
import '../conversation_providers.dart';

extension ScenarioIcon on Scenario {
  CuteIconData get icon => switch (this) {
    Scenario.selfIntro => CuteIcons.handWaving,
    Scenario.orderingCoffee => CuteIcons.coffee,
    Scenario.schoolDay => CuteIcons.student,
    Scenario.hobbies => CuteIcons.gameController,
    Scenario.freeTalk => CuteIcons.chatsCircle,
  };
}

/// The Talk tab: pick a situation, then the chat opens full screen.
class ScenarioPickerScreen extends ConsumerStatefulWidget {
  const ScenarioPickerScreen({super.key});

  @override
  ConsumerState<ScenarioPickerScreen> createState() => _ScenarioPickerScreenState();
}

class _ScenarioPickerScreenState extends ConsumerState<ScenarioPickerScreen> {
  @override
  void initState() {
    super.initState();
    // Load the speech model while the learner picks, so the mic is ready when Uni finishes speaking.
    ref.read(speechToTextProvider).warmUp().ignore();
  }

  @override
  Widget build(BuildContext context) {
    final sky = UniPalette.of(UniTone.sky);
    final back = Theme.of(context).brightness == Brightness.dark
        ? sky.ocean.withValues(alpha: 0.34)
        : sky.oceanDeep.withValues(alpha: 0.5);
    void open(Scenario s) => context.push(AppRoutes.conversationChat(s.id));
    return PageShell(
      fill: true,
      inset: Space.xl - LearnRow.inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in Scenario.values)
            if (s != Scenario.freeTalk)
              LearnRow(
                leading: CuteIcon(s.icon, size: 32, color: context.colors.textPrimary, backColor: back),
                title: s.title,
                body: s.opening,
                onTap: () => open(s),
              ),
          const SizedBox(height: Space.xl),
          const Spacer(),
          UniSays(
            size: MediaQuery.sizeOf(context).width < 360 ? 88 : 120,
            joy: 1,
            orbit: true,
            fill: sky.ocean,
            onTap: () => open(Scenario.freeTalk),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: AppColors.light.textPrimary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Scenario.freeTalk.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  Text(Scenario.freeTalk.opening),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
