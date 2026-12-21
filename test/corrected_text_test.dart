import 'package:ai_language/core/theme/app_colors.dart';
import 'package:ai_language/features/conversation/domain/entities/correction.dart';
import 'package:ai_language/features/conversation/presentation/widgets/corrected_text.dart';
import 'package:ai_language/features/conversation/presentation/widgets/recast_text.dart';
import 'package:ai_language/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: ThemeData(extensions: const [AppColors.light]),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: Center(child: child)),
);

const _wants = Correction(wrong: 'wants', fix: 'want', noteVi: 'Chủ ngữ I đi với động từ nguyên mẫu: I want.');

void main() {
  group('findPhrases', () {
    test('ignores case and matches whole words only', () {
      expect(findPhrases('Want? I WANTS it', ['wants']), [(8, 13, 0)]);
      expect(findPhrases('it is', ['i']), isEmpty);
    });

    test('each search starts after the previous match', () {
      expect(findPhrases('a cat and a dog', ['a', 'a']), [(0, 1, 0), (10, 11, 1)]);
    });

    test('a phrase that is not there is skipped, the rest still found', () {
      expect(findPhrases('I wants tea', ['coffee', 'wants', '']), [(2, 7, 1)]);
    });
  });

  testWidgets('a mistake is marked, and tapping it opens and closes the fix with its Vietnamese note', (tester) async {
    await tester.pumpWidget(
      _wrap(const CorrectedText(text: 'I wants a hot chocolate', corrections: [_wants], explains: true)),
    );

    final word = find.text('wants');
    final style = tester.widget<Text>(word).style!;
    expect(style.decorationStyle, TextDecorationStyle.wavy);
    expect(style.color, AppColors.light.onDangerSoft);
    expect(find.text('want'), findsNothing);

    await tester.tap(word);
    await tester.pumpAndSettle();
    expect(find.text('want'), findsOneWidget);
    expect(find.textContaining('Chủ ngữ I'), findsOneWidget);

    await tester.tap(word);
    await tester.pumpAndSettle();
    expect(find.text('want'), findsNothing);
  });

  testWidgets('large text makes a marked word as big as the words around it, not bigger', (tester) async {
    Future<double> height(double scale, List<Correction> corrections) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _wrap(CorrectedText(text: 'wants', corrections: corrections)),
        ),
      );
      return tester.getRect(find.text('wants', findRichText: true).last).height;
    }

    expect(await height(2, const [_wants]), moreOrLessEquals(await height(2, const []), epsilon: 1));
  });

  testWidgets('a mistake the AI got wrong (not in the sentence) does not crash or mark anything', (tester) async {
    const ghost = Correction(wrong: 'goed', fix: 'went', noteVi: 'x');
    await tester.pumpWidget(_wrap(const CorrectedText(text: 'I went home', corrections: [ghost], explains: true)));
    expect(tester.takeException(), isNull);
    expect(find.text('I went home', findRichText: true), findsOneWidget);
  });

  testWidgets('the recast shows the fixed words in green', (tester) async {
    await tester.pumpWidget(
      _wrap(const RecastText(recast: 'So you mean: "I want a hot chocolate"?', fixedWords: ['want'])),
    );
    final rich = tester.widget<RichText>(find.byType(RichText));
    final green = <String>[];
    rich.text.visitChildren((span) {
      if (span is TextSpan && span.style?.color == AppColors.light.success) green.add(span.text!);
      return true;
    });
    expect(green, ['want']);
  });
}
