import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/widgets/appearance_buttons.dart';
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
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return PageShell(
      dreamy: true,
      actions: const [ThemeToggleButton()],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkyCenter(
            child: Center(child: Uni(size: 120, mood: UniMood.wink)),
          ),
          const SizedBox(height: Space.lg),
          Text(l.convPickTitle, style: text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: Space.xs),
          Text(l.convPickSubtitle, style: text.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: Space.xl),
          for (final s in Scenario.values) ...[_ScenarioCard(scenario: s), const SizedBox(height: Space.md)],
        ],
      ),
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({required this.scenario});

  final Scenario scenario;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.card),
      side: BorderSide(color: c.line, width: 1.5),
    );
    return Material(
      color: c.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.conversationChat(scenario.id)),
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
                child: Center(child: CuteIcon(scenario.icon, color: c.onPrimarySoft)),
              ),
              const SizedBox(width: Space.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scenario.title, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      scenario.opening,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              CuteIcon(CuteIcons.caretRight, size: 18, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
