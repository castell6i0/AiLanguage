// The names of the three English levels, and a picker with the levels side by side.
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/feedback.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/user_profile.dart';

extension LevelLabel on LearnerLevel {
  String label(AppLocalizations l) => switch (this) {
    LearnerLevel.beginner => l.levelBeginner,
    LearnerLevel.intermediate => l.levelIntermediate,
    LearnerLevel.advanced => l.levelAdvanced,
  };
}

class LevelPicker extends StatelessWidget {
  const LevelPicker({super.key, required this.selected, required this.onChanged});

  final LearnerLevel selected;
  final ValueChanged<LearnerLevel> onChanged;

  @override
  Widget build(BuildContext context) => ChoiceGroup<LearnerLevel>(
    selected: selected,
    onChanged: onChanged,
    options: [for (final l in LearnerLevel.values) ChoiceOption(value: l, label: l.label(context.l10n))],
  );
}
