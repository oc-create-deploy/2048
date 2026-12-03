import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hive/hive.dart';
import 'package:flutter_2048/main.dart' as app;
import 'package:flutter_2048/route_solutions.dart';
import 'package:flutter_2048/endless_routes.dart';

// Navigate the real app and earn Campaign unlocks through real moves.
// No screenshot-only styles, fake inventory, reward grants or hidden UI.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('capture current real mobile screens', (t) async {
    Future<void> pause([int ms = 900]) async {
      for (var n = 0; n < ms; n += 100) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(Finder finder) async {
      expect(finder, findsOneWidget);
      await t.tap(finder);
      await pause();
    }

    Future<void> mark(String name) async {
      await pause();
      expect(t.takeException(), isNull);
      if (Platform.isAndroid) {
        await binding.takeScreenshot(name);
        return;
      }
      // The host captures the simulator display during this stable interval.
      final acknowledgement =
          File('${Directory.systemTemp.path}/store-$name.ack');
      if (acknowledgement.existsSync()) acknowledgement.deleteSync();
      debugPrint('STORE_SCREENSHOT_READY:$name:${acknowledgement.path}');
      await t.runAsync(() async {
        final deadline = DateTime.now().add(const Duration(seconds: 60));
        while (!acknowledgement.existsSync()) {
          if (DateTime.now().isAfter(deadline)) {
            throw StateError('Host did not capture $name');
          }
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        acknowledgement.deleteSync();
      });
    }

    Future<void> play(List<(int, int)> witness) async {
      for (final step in witness) {
        await t.tap(find.byKey(Key('route-cell-${step.$1}')));
        await pause(100);
        await t.tap(find.byKey(Key('route-cell-${step.$2}')));
        await pause();
      }
    }

    await app.main();
    if (Platform.isAndroid) {
      await binding.convertFlutterSurfaceToImage();
      await t.pump();
    }
    await pause(1800);
    if (find.text('Skip').evaluate().isNotEmpty) await tap(find.text('Skip'));
    expect(find.textContaining('Continue ·'), findsOneWidget);
    await mark('01-main-menu');
    await tap(find.textContaining('Continue ·'));
    await play(routeSolutions[0]);
    await tap(find.text('Next route'));
    await mark('02-campaign-branches');
    await play(routeSolutions[1]);
    await tap(find.text('Next route'));
    await play(routeSolutions[2]);
    await tap(find.text('Next route'));
    await mark('03-ice-and-arrows');
    await tap(find.byTooltip('Main menu'));
    await tap(find.text('Endless · Level 1'));
    final seed = Hive.box<dynamic>('merge_routes').get('endlessSeedV1') as int;
    // Leave a real generated puzzle on screen; verify its playable witness.
    expect(generateEndless(seed, 1).solution, isNotEmpty);
    await mark('04-endless');
    await tap(find.byTooltip('Main menu'));
    await tap(find.byTooltip('How to play'));
    await tap(find.text('ICE'));
    await mark('05-playable-help');
    expect(t.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
