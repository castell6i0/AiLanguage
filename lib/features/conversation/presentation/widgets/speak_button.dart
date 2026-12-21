// A round button that reads some English aloud in Uni's voice.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../l10n/l10n.dart';
import '../conversation_providers.dart';

class SpeakButton extends ConsumerWidget {
  const SpeakButton(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoundIconButton(
    plain: true,
    icon: CuteIcons.speakerHigh,
    tooltip: context.l10n.listenTo(text),
    onPressed: () => ref.read(textToSpeechProvider).speak(text),
  );
}
