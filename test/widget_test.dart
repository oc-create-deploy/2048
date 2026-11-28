import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_2048/main.dart';

void main() {
  testWidgets('route interface and legal tile movement at phone size',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const GameApp());
    expect(find.text('MERGE ROUTES'), findsOneWidget);
    expect(find.text('Moves  6'), findsOneWidget);
    await tester.tap(find.text('16').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('16').last);
    await tester.pumpAndSettle();
    expect(find.text('Moves  5'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('16'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(430, 932)
  ]) {
    testWidgets('board and controls fit phone $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const GameApp());
      await tester.pumpAndSettle();
      final area = tester.getSize(find.byKey(const Key('play-area')));
      expect(area.width,
          greaterThanOrEqualTo(size.width == 320 ? 260 : size.width - 40));
      await tester.ensureVisible(find.text('Hint'));
      await tester.tap(find.text('Hint'));
      await tester.pumpAndSettle();
      expect(find.textContaining('moves to the exit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
