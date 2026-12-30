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
