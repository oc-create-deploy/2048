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
    expect(find.text('ROUTES'), findsOneWidget);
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
}
