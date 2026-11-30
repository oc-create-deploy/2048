import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_2048/main.dart';
import 'package:flutter_2048/routes_model.dart';
import 'route_solutions.dart';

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

  testWidgets('hard ramp plays through levels 2 and 3 with changing targets',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const GameApp());
    for (var n = 0; n < 3; n++) {
      expect(find.text('Merge ${routeLevels[n].target}. Reach the exit.'),
          findsOneWidget);
      for (final step in routeSolutions[n]) {
        await tester.tap(find.byKey(Key('route-cell-${step.$1}')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key('route-cell-${step.$2}')));
        await tester.pumpAndSettle();
      }
      final next = find.text('Next route');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.byTooltip('How to play'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Snowflakes mark ice'), findsOneWidget);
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
