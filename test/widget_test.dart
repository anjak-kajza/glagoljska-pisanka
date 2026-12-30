import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:glagoljska_pisanka/letters.dart';
import 'package:glagoljska_pisanka/main.dart';

void main() {
  testWidgets('učitavajući ekran prikazuje autoricu, zatim početni ekran',
      (tester) async {
    await tester.pumpWidget(const GlagoljicaApp());
    expect(find.text('Glagoljska pisanka'), findsOneWidget);
    expect(find.text('Autorica: Anja Kajza'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(kLetters.first.glagolitic), findsOneWidget);
  });

  testWidgets('ekran O aplikaciji prikazuje README i licence', (tester) async {
    await tester.pumpWidget(const GlagoljicaApp());
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('O aplikaciji'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.text('Licence'), findsOneWidget);
    await tester.tap(find.text('Licence'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Apache License 2.0'), findsOneWidget);
    expect(
      find.text('Font Glagolica Missal DB — CC BY-SA 4.0'),
      findsOneWidget,
    );
    expect(find.text('Obavijesti (NOTICE)'), findsOneWidget);
    await tester.tap(find.text('Obavijesti (NOTICE)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Obavijesti (NOTICE)'), findsOneWidget);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
  });

  for (final size in const [Size(1280, 768), Size(1280, 720), Size(960, 540)]) {
    testWidgets('svih 26 kartica stane na ${size.width.toInt()}×${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const GlagoljicaApp());
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final letter in kLetters) {
        final finder = find.text(letter.glagolitic);
        expect(finder, findsOneWidget);
        final rect = tester.getRect(finder);
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(size.width));
        expect(rect.bottom, lessThanOrEqualTo(size.height));
      }
    });
  }
}
