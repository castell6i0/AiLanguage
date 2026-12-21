// One word of a topic: its star in the constellation, what it means, and Uni reading an example.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/constellation.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/page_shell.dart';
import '../../../../core/widgets/speech_bubble.dart';
import '../../../../l10n/l10n.dart';
import '../../../conversation/presentation/conversation_providers.dart';
import '../../../conversation/presentation/widgets/recast_text.dart';
import '../../../conversation/presentation/widgets/speak_button.dart';
import '../../../words/domain/entities/word_card.dart';
import '../../../words/presentation/saved_words_providers.dart';
import '../../../words/presentation/widgets/save_word_button.dart';
import '../topic_shapes.dart';
import '../vocabulary_providers.dart';

class WordScreen extends ConsumerWidget {
  const WordScreen({super.key, required this.topicId, required this.word});

  final String topicId;
  final String word;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final topic = ref.watch(vocabularyProvider).value?.where((t) => t.id == topicId).firstOrNull;
    final saved = ref.watch(savedWordKeysProvider).value ?? const {};
    final at = topic?.words.indexWhere((w) => w.word == word) ?? -1;
    final back = AppBackButton(fallback: AppRoutes.vocabularyTopic(topicId), plain: true);
    if (topic == null || at < 0) return PageShell(leading: back, title: '', child: const SizedBox.shrink());

    final card = topic.words[at];
    return PageShell(
      leading: back,
      title: topic.title,
      fill: true,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, 40),
        child: SaveWordButton(card: card, source: WordSource.vocab),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Constellation(
              StarShape.parse(topicShapes[topicId]!),
              width: math.min(300, MediaQuery.sizeOf(context).width - 2 * Space.xl),
              here: at,
              lit: {
                for (final (i, w) in topic.words.indexed)
                  if (saved.contains(w.key)) i,
              },
            ),
          ),
          const SizedBox(height: Space.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A long word gets smaller; it is never split.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(card.word, style: text.displaySmall?.copyWith(fontSize: 34)),
                    ),
                    Text(
                      '${card.ipa} · ${card.partOfSpeech}',
                      style: text.bodyMedium?.copyWith(color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              SpeakButton(card.word),
            ],
          ),
          const SizedBox(height: Space.md),
          Text(card.definition, style: text.bodyLarge?.copyWith(fontSize: 20, height: 1.4)),
          const SizedBox(height: Space.xl),
          const Spacer(),
          _Example(key: ValueKey(card.key), card: card),
          const Spacer(),
        ],
      ),
    );
  }
}

/// Uni says the example; tap the bubble to hear it.
class _Example extends ConsumerStatefulWidget {
  const _Example({super.key, required this.card});

  final WordCard card;

  @override
  ConsumerState<_Example> createState() => _ExampleState();
}

class _ExampleState extends ConsumerState<_Example> {
  late final _voice = ref.read(textToSpeechProvider);
  var _reading = false;

  Future<void> _read() async {
    setState(() => _reading = true);
    await _voice.speak(widget.card.example);
    if (mounted) setState(() => _reading = false);
  }

  @override
  void dispose() {
    if (_reading) _voice.stop();
    super.dispose();
  }

  /// The word as the example writes it: "commutes" for "commute".
  String? get _used =>
      RegExp('\\b${RegExp.escape(widget.card.word)}\\w*', caseSensitive: false).stringMatch(widget.card.example);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: _reading ? 0.6 : 0),
    duration: Motion.quick,
    builder: (context, joy, _) => UniSays(
      size: 88,
      joy: joy,
      tooltip: context.l10n.listenTo(widget.card.example),
      onTap: _read,
      child: Row(
        children: [
          Expanded(
            child: RecastText(
              recast: widget.card.example,
              fixedWords: [?_used],
              mark: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: Space.md),
          const CuteIcon(CuteIcons.speakerHigh, size: 22),
        ],
      ),
    ),
  );
}
