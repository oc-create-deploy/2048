import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_2048/routes_model.dart';
import 'route_solutions.dart';

void main() {
  test('all authored puzzles have a legal solution within budget', () {
    for (var n = 0; n < routeLevels.length; n++) {
      final level = routeLevels[n];
      if (n >= 1) {
        expect(level.tiles.length, greaterThanOrEqualTo(4));
        expect(level.tiles.values.reduce((a, b) => a + b), level.target);
        expect(level.tiles.keys.any(level.walls.contains), isFalse);
      }
      var state = RouteState(Map.of(level.tiles), 0);
      final solution = routeSolutions[n];
      expect(solution, isNotNull, reason: 'Level ${n + 1}');
      for (final step in solution) {
        state = state.move(level, step.$1, step.$2)!;
      }
      expect(state.won(level), isTrue);
      if (n >= 1) expect(level.budget - state.moves, n < 7 ? 1 : 0);
      expect(state.moves, lessThanOrEqualTo(level.budget));
    }
  });
  test('ice and one-way cells change legal routes; targets are level-specific',
      () {
    const iceLevel = RouteLevel([0, 1, 2, 3, 4], {0: 64}, 4, null, 64, {1});
    const state = RouteState({0: 64}, 0);
    expect(state.move(iceLevel, 0, 1), isNull);
    expect(state.move(iceLevel, 0, 2), isNotNull);
    expect(
        const RouteState({0: 32, 1: 32}, 0).move(iceLevel, 0, 1)!.tiles[1], 64);
    expect(state.move(iceLevel, 0, 4)!.won(iceLevel), isTrue);
    const arrow = RouteLevel([0, 1, 2, 3, 4], {0: 64}, 4, null, 64, {}, {2: 1});
    expect(state.move(arrow, 0, 3), isNotNull);
    expect(const RouteState({3: 64}, 0).move(arrow, 3, 0), isNull);
    expect(const RouteState({2: 64}, 0).move(arrow, 2, 1), isNull);
    expect(state.move(arrow, 0, 30), isNull);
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
    expect(merged.gateOpen(level), isTrue);
    expect(merged.move(level, 1, 4)!.won(level), isTrue);
    expect(RouteState({1: 32}, 3).move(level, 1, 4), isNull);
  });

  test('redesigned levels reset old boards from level 2, preserving level 1',
      () {
    final old = <int, int>{0: 32};
    final reset = restoreRouteState(1, old, 4, 2);
    expect(reset.tiles, routeLevels[1].tiles);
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
