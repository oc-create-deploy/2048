import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_2048/main.dart';
import 'package:flutter_2048/route_guide.dart';
import 'package:flutter_2048/route_motion.dart';
import 'package:flutter_2048/route_board.dart';
import 'package:flutter_2048/routes_model.dart';
import 'memory_progress.dart';

void main() {
  setUp(() => TestWidgetsFlutterBinding.ensureInitialized()
          .platformDispatcher
          .accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true));
  tearDown(() => TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .clearAccessibilityFeaturesTestValue());
  Future<void> start(WidgetTester t, MemoryProgress p,
      {Future<bool> Function()? gate}) async {
    await t.pumpWidget(GameApp(progress: p, rewardGate: gate));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Continue ·'));
    await t.pumpAndSettle();
  }

  Future<void> merge(WidgetTester t) async {
    await t.tap(find.byKey(const Key('route-cell-0')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('route-cell-3')));
    await t.pumpAndSettle();
  }

  Future<void> accept(WidgetTester t, String action) async {
    await t.tap(find.text(action));
    await t.pumpAndSettle();
    await t.tap(find.text('Watch ad'));
    await t.pump();
  }

  testWidgets('menu owns selection/help; gameplay has no branding or coach',
      (t) async {
    final semantics = t.ensureSemantics();
    final p = MemoryProgress();
    await t.pumpWidget(GameApp(progress: p));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Merge Routes'), findsOneWidget);
    expect(find.text('Your routes'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byTooltip('How to play'), findsOneWidget);
    await t.tap(find.text('LEVEL 2'));
    await t.pumpAndSettle();
    expect(find.text('Merge Routes'), findsNothing);
    expect(find.byTooltip('How to play'), findsNothing);
    expect(find.byTooltip('Settings and privacy'), findsNothing);
    expect(find.textContaining('Path blocked'), findsNothing);
    expect(find.byType(SingleChildScrollView), findsNothing);
    await t.tap(find.byTooltip('Main menu'));
    await t.pumpAndSettle();
    expect(find.textContaining('Continue · Level 2'), findsOneWidget);
    await t.tap(find.byTooltip('How to play'));
    await t.pumpAndSettle();
    expect(find.byType(RouteGuide), findsOneWidget);
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    semantics.dispose();
  });
  testWidgets('Undo waits for earned reward; failed ad grants nothing',
      (t) async {
    final p = MemoryProgress();
    var done = Completer<bool>();
    await start(t, p, gate: () => done.future);
    await merge(t);
    expect(p.get('moves'), 1);
    await accept(t, 'Undo');
    expect(p.get('moves'), 1);
    done.complete(false);
    await t.pumpAndSettle();
    expect(p.get('moves'), 1);
    done = Completer<bool>();
    await accept(t, 'Undo');
    expect(p.get('moves'), 1);
    done.complete(true);
    await t.pumpAndSettle();
    expect(p.get('moves'), 0);
    expect(find.text('16'), findsNWidgets(2));
    expect(t.takeException(), isNull);
  });
  testWidgets('Hint is opt-in and only earned reward reveals markers',
      (t) async {
    final p = MemoryProgress();
    var done = Completer<bool>();
    await start(t, p, gate: () => done.future);
    await t.tap(find.text('Hint'));
    await t.pumpAndSettle();
    await t.tap(find.text('Not now'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('hint-destination')), findsNothing);
    await accept(t, 'Hint');
    expect(find.byKey(const Key('hint-destination')), findsNothing);
    done.complete(false);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('hint-destination')), findsNothing);
    done = Completer<bool>();
    await accept(t, 'Hint');
    done.complete(true);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('hint-source')), findsOneWidget);
    expect(find.byKey(const Key('hint-destination')), findsOneWidget);
    expect(p.get('moves'), 0);
    await t.tap(find.byKey(const Key('route-cell-0')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('hint-destination')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('first-run playable help persists completion and returns to menu',
      (t) async {
    final p = MemoryProgress(seen: false);
    await t.pumpWidget(GameApp(progress: p));
    await t.pumpAndSettle();
    expect(find.byType(RouteGuide), findsOneWidget);
    for (var n = 0; n < 4; n++) {
      expect(find.byKey(Key('guide-image-$n')), findsOneWidget);
      await t.tap(find.text(n == 3 ? 'Start playing' : 'Next lesson'));
      await t.pumpAndSettle();
    }
    expect(p.get('onboardingRevision'), routeGuideRevision);
    expect(find.text('Your routes'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(p.get('moves'), 0);
    expect(t.takeException(), isNull);
  });
  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(430, 932)
  ]) {
    testWidgets('fixed game viewport fits $size', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await start(t, MemoryProgress());
      final board = t.getRect(find.byKey(const Key('play-area')));
      expect(board.width, greaterThan(150));
      expect(board.bottom, lessThan(t.getTopLeft(find.text('Hint')).dy));
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('motion completes and animated scenery can be paused/disposed',
      (t) async {
    t.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: false);
    final p = MemoryProgress();
    await t.pumpWidget(GameApp(progress: p));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.textContaining('Continue ·'));
    await t.pump();
    await t.tap(find.byKey(const Key('route-cell-0')));
    await t.pump();
    await t.tap(find.byKey(const Key('route-cell-3')));
    await t.pump(const Duration(milliseconds: 180));
    expect(find.byType(RouteBoard), findsOneWidget);
    expect(find.byKey(const Key('moving-tile')), findsOneWidget);
    expect(p.get('moves'), 1);
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(find.byKey(const Key('moving-tile')), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    expect(t.takeException(), isNull);
  });
  test('ice motion distinguishes glide, merge and gate unlock', () {
    const l = RouteLevel([0, 1, 2, 3, 4], {0: 16, 2: 16}, 5, 3, 32, {1});
    final b = RouteState(Map.of(l.tiles), 0), a = b.move(l, 0, 2)!;
    final m = RouteMotion(l, b, a, 0, 2);
    expect(m.icy, isTrue);
    expect(m.merged, isTrue);
    expect(m.unlocked, isTrue);
  });
}
