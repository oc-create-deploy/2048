import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_2048/main.dart';
import 'package:flutter_2048/routes_model.dart';
import 'route_solutions.dart';
import 'memory_progress.dart';
import 'package:flutter_2048/route_guide.dart';

void main() {
  testWidgets('route interface and legal tile movement at phone size',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(GameApp(progress: MemoryProgress()));
    expect(find.text('Merge Routes'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    await tester.tap(find.text('16').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('16').last);
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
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
    await tester.pumpWidget(GameApp(progress: MemoryProgress()));
    for (var n = 0; n < 3; n++) {
      expect(find.text('${routeLevels[n].target}').first, findsOneWidget);
      for (final step in routeSolutions[n]) {
        await tester.ensureVisible(find.byKey(Key('route-cell-${step.$1}')));
        await tester.tap(find.byKey(Key('route-cell-${step.$1}')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(Key('route-cell-${step.$2}')));
        await tester.tap(find.byKey(Key('route-cell-${step.$2}')));
        await tester.pumpAndSettle();
      }
      final next = find.text('Next route');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.ensureVisible(find.byTooltip('How to play'));
    await tester.tap(find.byTooltip('How to play'));
    await tester.pumpAndSettle();
    expect(find.byType(RouteGuide), findsOneWidget);
    expect(find.byKey(const Key('guide-image-0')), findsOneWidget);
  });

  testWidgets(
      'illustrated first launch is saved and Help reopens the same guide',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final progress = MemoryProgress(seen: false);
    await tester.pumpWidget(GameApp(progress: progress));
    await tester.pumpAndSettle();
    expect(find.byType(RouteGuide), findsOneWidget);
    for (var n = 0; n < 4; n++) {
      expect(find.byKey(Key('guide-image-$n')), findsOneWidget);
      // Practice uses live rules without changing the player's saved campaign.
      final steps = n == 2
          ? [(12, 7), (7, 9), (9, 14)]
          : n == 1
              ? [(5, 9), (9, 14)]
              : [(5, 8), (8, 9), (9, 14)];
      for (final step in steps) {
        final from = find.byKey(Key('lesson-$n-${step.$1}'));
        final to = find.byKey(Key('lesson-$n-${step.$2}'));
        await tester.ensureVisible(from);
        await tester.tap(from);
        await tester.pumpAndSettle();
        await tester.ensureVisible(to);
        await tester.tap(to);
        await tester.pumpAndSettle();
      }
      expect(find.text('Route clear. That’s the idea!'), findsOneWidget);
      expect(progress.get('moves'), 0);
      await tester.tap(find.text(n == 3 ? 'Start playing' : 'Next lesson'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(progress.get('onboardingRevision'), routeGuideRevision);
    expect(find.byType(RouteGuide), findsNothing);
    await tester.pumpWidget(GameApp(key: UniqueKey(), progress: progress));
    await tester.pumpAndSettle();
    expect(find.byType(RouteGuide), findsNothing);
    await tester.ensureVisible(find.byTooltip('How to play'));
    await tester.tap(find.byTooltip('How to play'));
    await tester.pumpAndSettle();
    expect(find.byType(RouteGuide), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('6'), findsOneWidget);
  });

  testWidgets(
      'Hint marks both cells, makes no move, and refreshes after a move',
      (tester) async {
    await tester.pumpWidget(GameApp(progress: MemoryProgress()));
    await tester.ensureVisible(find.text('Hint'));
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint-source')), findsOneWidget);
    expect(find.byKey(const Key('hint-destination')), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    await tester.tap(find.byKey(const Key('route-cell-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint-destination')), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    await tester.tap(find.byKey(const Key('route-cell-3')));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint-destination')), findsOneWidget);
    expect(find.text('Thinking…'), findsNothing);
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
      await tester.pumpWidget(GameApp(progress: MemoryProgress()));
      await tester.pumpAndSettle();
      final area = tester.getSize(find.byKey(const Key('play-area')));
      expect(area.width, greaterThan(150));
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(tester.getBottomRight(find.byKey(const Key('play-area'))).dy,
          lessThan(tester.getTopLeft(find.text('Hint')).dy));
      expect(area.width, lessThanOrEqualTo(size.width - 32));
      await tester.ensureVisible(find.text('Hint'));
      await tester.tap(find.text('Hint'));
      await tester.pumpAndSettle();
      expect(find.textContaining('moves to the exit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
