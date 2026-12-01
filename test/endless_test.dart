import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_2048/endless_routes.dart';
import 'package:flutter_2048/routes_model.dart';
import 'package:flutter_2048/route_hints.dart';

void main() {
  test('seeded puzzles replay, vary and retain their witness hints', () {
    final signatures = <String>{};
    final targets = <int>{};
    var icy = 0, arrows = 0;
    for (var seed = 1; seed <= 48; seed++) {
      for (final n in [1, 2, 3, 12, 50, 1000]) {
        final p = generateEndless(seed, n), again = generateEndless(seed, n);
        final l = p.level;
        expect(again.level.tiles, l.tiles);
        expect(again.level.path, l.path);
        expect(again.solution, p.solution);
        signatures.add('${l.path}|${l.tiles}|${l.ice}|${l.directions}');
        targets.add(l.target);
        icy += l.ice.length;
        arrows += l.directions.length;
        expect(l.tiles.values.toSet().length, greaterThanOrEqualTo(3));
        expect(l.tiles.length, greaterThanOrEqualTo(6));
        var s = RouteState(Map.of(l.tiles), 0);
        for (var i = 0; i < p.solution.length; i++) {
          expect(p.hint(s)!.first, p.solution[i]);
          s = s.move(l, p.solution[i].$1, p.solution[i].$2)!;
        }
        expect(s.won(l), isTrue);
        expect(s.moves, lessThanOrEqualTo(l.budget));
      }
    }
    expect(signatures.length, 288);
    expect(targets.length, greaterThanOrEqualTo(4));
    expect(icy, greaterThan(100));
    expect(arrows, greaterThan(50));
  });
  test(
      'saved puzzle definition survives regeneration changes and rejects corruption',
      () async {
    final p = generateEndless(123, 3),
        restored = EndlessPuzzle.restore(p.encode())!;
    expect(restored.level.tiles, p.level.tiles);
    expect(restored.solution, p.solution);
    final prefetched = await compute(generateEndlessPayload, [123, 3]);
    expect(prefetched.level.tiles, p.level.tiles);
    final broken = p.encode()..['target'] = 3;
    expect(EndlessPuzzle.restore(broken), isNull);
  });
  test('custom Endless level crosses hint payload without campaign lookup', () {
    const l = RouteLevel([0, 1, 2, 3, 4], {0: 8, 2: 8}, 5, null, 16);
    final result = solveHintPayload(routeHintPayload(
        999, const RouteState({0: 8, 2: 8}, 0),
        customLevel: l));
    expect(result['status'], 'found');
    var s = const RouteState({0: 8, 2: 8}, 0);
    for (final step in result['path'] as List) {
      s = s.move(l, step[0], step[1])!;
    }
    expect(s.won(l), true);
  });
}
