import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_2048/main.dart';
import 'package:flutter_2048/endless_routes.dart';
import 'package:flutter_2048/route_board.dart';
import 'package:flutter_2048/route_guide.dart';
import 'memory_progress.dart';
import 'package:flutter_2048/route_widgets.dart';

void main() {
  setUp(() => TestWidgetsFlutterBinding.ensureInitialized()
          .platformDispatcher
          .accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true));
  tearDown(() => TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .clearAccessibilityFeaturesTestValue());
  testWidgets('Endless resume, restart, progression and campaign isolation',
      (t) async {
    final p = MemoryProgress();
    await p.put('endlessSeedV1', 123);
    await t.pumpWidget(GameApp(progress: p, rewardGate: () async => true));
    await t.pumpAndSettle();
    await t.tap(find.text('Endless · Level 1'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hint'));
    await t.pumpAndSettle();
    await t.tap(find.text('Watch ad'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('hint-destination')), findsOneWidget);
    final puzzle = generateEndless(123, 1), first = puzzle.solution.first;
    final initial = Map<int, int>.of(puzzle.level.tiles);
    await t.tap(find.byKey(Key('route-cell-${first.$1}')));
    await t.pumpAndSettle();
    final stone = puzzle.level.walls.first;
    await t.tap(find.byKey(Key('route-cell-$stone')));
    await t.pumpAndSettle();
    expect(t.widget<RouteBoard>(find.byType(RouteBoard)).selected, isNull);
    await t.tap(find.byKey(Key('route-cell-${first.$1}')));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(2, 2));
    await t.pumpAndSettle();
    expect(t.widget<RouteBoard>(find.byType(RouteBoard)).selected, isNull);
    for (final move in puzzle.solution) {
      await t.tap(find.byKey(Key('route-cell-${move.$1}')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(Key('route-cell-${move.$2}')));
      await t.pumpAndSettle();
    }
    expect(find.text('Next route'), findsOneWidget);
    expect(p.get('unlocked'), 35);
    await t.tap(find.text('Next route'));
    await t.pumpAndSettle();
    expect(p.get('endlessNumberV1'), 2);
    final second = generateEndless(123, 2);
    final step = second.solution.first;
    await t.tap(find.byKey(Key('route-cell-${step.$1}')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(Key('route-cell-${step.$2}')));
    await t.pumpAndSettle();
    final saved = Map.of(p.get('endlessBoardV1') as Map);
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
    await t.pumpWidget(GameApp(progress: p, rewardGate: () async => true));
    await t.pumpAndSettle();
    await t.tap(find.text('Endless · Level 2'));
    await t.pumpAndSettle();
    expect(t.widget<RouteBoard>(find.byType(RouteBoard)).state.tiles, saved);
    await t.tap(find.byTooltip('Main menu'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Continue ·'));
    await t.pumpAndSettle();
    expect(t.widget<RouteBoard>(find.byType(RouteBoard)).level.target, 32);
    expect(p.get('moves'), 0);
    await t.tap(find.byTooltip('Main menu'));
    await t.pumpAndSettle();
    await t.tap(find.text('Endless · Level 2'));
    await t.pumpAndSettle();
    expect(t.widget<RouteBoard>(find.byType(RouteBoard)).state.tiles, saved);
    await t.tap(find.text('Restart'));
    await t.pumpAndSettle();
    expect(t.widget<RouteBoard>(find.byType(RouteBoard)).state.tiles,
        second.level.tiles);
    expect(p.get('endlessMovesV1'), 0);
    expect(initial, generateEndless(123, 1).level.tiles);
    expect(t.takeException(), isNull);
  });
  testWidgets('Help fits small screen without vertical scrolling or titles',
      (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(GameApp(progress: MemoryProgress()));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('How to play'));
    await t.pumpAndSettle();
    for (var n = 0; n < 4; n++) {
      expect(
          find.descendant(
              of: find.byType(RouteGuide),
              matching: find.byType(SingleChildScrollView)),
          findsNothing);
      expect(find.textContaining('LEARN BY DOING'), findsNothing);
      expect(t.takeException(), isNull);
      if (n < 3) {
        await t.tap(find.text('Next lesson'));
        await t.pumpAndSettle();
      }
    }
    expect(find.text('Privacy'), findsOneWidget);
    await t.tap(find.text('Back to game'));
    await t.pumpAndSettle();
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
  });
  testWidgets('loss has one retry action, not duplicate Replay', (t) async {
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: RouteResult(
                won: false,
                moves: 8,
                budget: 8,
                route: 'Endless',
                onNext: () {},
                onRestart: () {},
                onRoutes: () {}))));
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Replay'), findsNothing);
  });
}
