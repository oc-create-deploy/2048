import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_2048/routes_model.dart';

void main() {
  test('all authored puzzles have a legal solution within budget', () {
    for (var n = 0; n < routeLevels.length; n++) {
      final level = routeLevels[n];
      if (n >= 12) {
        expect(level.tiles.length, greaterThanOrEqualTo(4));
        expect(level.tiles.values.reduce((a, b) => a + b), 32);
        expect(level.tiles.keys.any(level.walls.contains), isFalse);
      }
      var state = RouteState(Map.of(level.tiles), 0);
      final solution = solveRoute(level, state);
      expect(solution, isNotNull, reason: 'Level ${n + 1}');
      for (final step in solution!) {
        state = state.move(level, step.$1, step.$2)!;
      }
      expect(state.won(level), isTrue);
      if (n >= 12) expect(level.budget - state.moves, n < 20 ? 2 : 1);
      expect(state.moves, lessThanOrEqualTo(level.budget));
    }
  });
  test('walls, gates, diagonal movement and unequal merges are blocked', () {
    const level =
        RouteLevel([0, 1, 2, 3, 4, 9, 14, 19, 24, 29], {0: 16, 3: 8}, 6, 4);
    final state = RouteState(Map.of(level.tiles), 0);
    expect(state.move(level, 0, 5), isNull);
    expect(state.move(level, 0, 9), isNull);
    expect(state.move(level, 0, 3), isNull);
    expect(state.move(level, 3, 4), isNull);
    expect(state.move(level, 0, 1), isNotNull);
  });
  test('32 unlocks gate and exit and budget cannot be exceeded', () {
    const level = RouteLevel([0, 1, 2, 3, 4], {0: 16, 1: 16}, 3, 3);
    final merged = RouteState(Map.of(level.tiles), 0).move(level, 0, 1)!;
    expect(merged.gateOpen, isTrue);
    expect(merged.move(level, 1, 4)!.won(level), isTrue);
    expect(RouteState({1: 32}, 3).move(level, 1, 4), isNull);
  });

  test('revised puzzles reset only old mid-level boards, not tutorial saves',
      () {
    final old = <int, int>{0: 32};
    final reset = restoreRouteState(12, old, 4, 1);
    expect(reset.tiles, routeLevels[12].tiles);
    expect(reset.moves, 0);
    final tutorial = restoreRouteState(0, old, 2, 1);
    expect(tutorial.tiles, old);
    expect(tutorial.moves, 2);
    final current = restoreRouteState(12, old, 3, campaignRevision);
    expect(current.tiles, old);
    expect(current.moves, 3);
  });

  test(
      'complex hint input crosses isolate boundary and returns a legal solution',
      () async {
    final level = routeLevels.last;
    var state = RouteState(Map.of(level.tiles), 0);
    final path = await compute(_backgroundSolution, (level, state));
    expect(path, isNotNull);
    for (final step in path!) {
      state = state.move(level, step.$1, step.$2)!;
    }
    expect(state.won(level), isTrue);
  });
}

List<(int, int)>? _backgroundSolution((RouteLevel, RouteState) input) =>
    solveRoute(input.$1, input.$2);
