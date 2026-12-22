import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ai_language/core/theme/app_colors.dart';
import 'package:ai_language/core/widgets/uni.dart';
import 'package:ai_language/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:ai_language/features/auth/presentation/widgets/reactive_uni.dart';
import 'package:ai_language/l10n/l10n.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('each feeling gives Uni a different face', (tester) async {
    const faces = {
      'calm': UniFace.neutral,
      'thrilled': UniFace(joy: 1),
      'sad': UniFace(sorrow: 0.65),
      'crushed': UniFace(sorrow: 1, tear: 1),
      'sulky': UniFace(pout: 1),
      'eyes_shut': UniFace(shutLeft: 1, shutRight: 1),
      'peeking': UniFace(shutLeft: 1),
    };
    final keys = {for (final name in faces.keys) name: GlobalKey()};
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: Wrap(children: [
          for (final MapEntry(key: name, value: face) in faces.entries)
            RepaintBoundary(
              key: keys[name],
              child: ColoredBox(
                color: const Color(0xFFFAF7FF),
                // Without the orbit, so only the face differs between them.
                child: Uni(size: 160, orbit: false, face: face),
              ),
            ),
        ]),
      ),
    ));

    final shots = <String, (ui.Image, ByteData)>{};
    for (final MapEntry(key: name, value: key) in keys.entries) {
      final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = (await tester.runAsync(() => box.toImage()))!;
      final bytes = await tester.runAsync<ByteData?>(() => image.toByteData());
      shots[name] = (image, bytes!);
    }

    int diff(ByteData a, ByteData b) {
      var n = 0;
      for (var i = 0; i < a.lengthInBytes; i += 4) {
        if (a.getUint32(i) != b.getUint32(i)) n++;
      }
      return n;
    }

    final calm = shots['calm']!.$2;
    for (final name in faces.keys.skip(1)) {
      expect(diff(calm, shots[name]!.$2), greaterThan(60), reason: '$name looks different from calm');
    }
    expect(diff(shots['eyes_shut']!.$2, shots['peeking']!.$2), greaterThan(30), reason: 'one eye opens to peek');

    final dumpDir = Platform.environment['UNI_FRAMES'];
    if (dumpDir != null) {
      for (final MapEntry(key: name, value: (image, _)) in shots.entries) {
        final png = await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.png));
        File('$dumpDir/face_$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      }
    }
  });

  test('typing thrills Uni, deleting saddens, clearing crushes, mistakes make Uni sulk', () async {
    final uni = UniReactions();
    final field = TextEditingController();
    final secret = FocusNode();
    uni
      ..watch(field)
      ..watchSecret(secret);

    field.text = 'a';
    expect(uni.feeling, UniFeeling.thrilled);
    expect(uni.hops, 1);
    field.text = 'ab';
    expect(uni.hops, 2);
    field.selection = const TextSelection.collapsed(offset: 1);
    expect(uni.hops, 2, reason: 'moving the cursor is not typing');
    field.text = 'a';
    expect(uni.feeling, UniFeeling.sad);
    field.text = '';
    expect(uni.feeling, UniFeeling.crushed);
    uni.wrong();
    expect(uni.feeling, UniFeeling.sulky);
    expect(uni.shakes, 1);

    expect(ReactiveUni.faceFor(uni).pout, 1);
    uni.revealed(true);
    expect(uni.peeking, isFalse, reason: 'only peeks while a password field has focus');

    uni.dispose();
    field.dispose();
    secret.dispose();
  });

  testWidgets('on the sign-in form Uni reacts to typing, the password, and a mistake', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: ThemeData(extensions: const [AppColors.light]),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: const SignInScreen(),
      ),
    ));
    UniFace face() => tester.widget<Uni>(find.byType(Uni)).face;
    final fields = find.byType(TextFormField);
    // One frame to start Uni's animation, then let it play out.
    Future<void> watchUni() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await tester.enterText(fields.at(0), 'minh@');
    await watchUni();
    expect(face().joy, closeTo(1, 0.01), reason: 'typing makes Uni thrilled');

    await tester.enterText(fields.at(0), 'minh');
    await watchUni();
    expect(face().sorrow, greaterThan(0.5), reason: 'deleting makes Uni sad');

    await tester.tap(fields.at(1));
    await watchUni();
    expect(face().shutLeft, closeTo(1, 0.01));
    expect(face().shutRight, closeTo(1, 0.01), reason: 'eyes shut for the password');

    await tester.tap(find.byType(IconButton).last);
    await watchUni();
    expect(face().shutRight, closeTo(0, 0.01), reason: 'peeks when the password is shown');

    await tester.tap(find.text('Đăng nhập').last);
    await watchUni();
    expect(face().pout, closeTo(1, 0.01), reason: 'a bad email makes Uni sulk');
    expect(face().shutLeft, closeTo(0, 0.01), reason: 'and Uni opens its eyes to glare');

    await tester.pump(const Duration(seconds: 3));
    await watchUni();
    expect(face().pout, closeTo(0, 0.01), reason: 'Uni calms down again');

    expect(find.text('Nhập mật khẩu của bạn'), findsOneWidget);
    await tester.enterText(fields.at(1), 'abc123');
    await tester.tap(find.text('Đăng nhập').last);
    await watchUni();
    expect(find.text('Email chưa đúng định dạng'), findsOneWidget);
    expect(find.text('Nhập mật khẩu của bạn'), findsNothing, reason: 'a password from before the 8-character rule');
    expect(find.textContaining('8 ký tự'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });
}
