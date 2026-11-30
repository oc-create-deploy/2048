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
      for (final arrow in level.directions.entries) {
        expect(level.canStep(arrow.key, arrow.value), isTrue,
            reason: 'Level ${n + 1}: arrow must not point into a wall or edge');
      }
      expect(level.ice.every(level.path.contains), isTrue);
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

  test(
      'edge ice stops safely and arrows accept entry before enforcing departure',
      () {
    const rim = RouteLevel([0, 1, 2, 3, 4, 9], {0: 32}, 8, null, 64, {4});
    const start = RouteState({0: 32}, 0);
    final onRim = start.move(rim, 0, 4)!;
    expect(onRim.tiles[4], 32); // Column 4 must not wrap to column 0.
    expect(onRim.move(rim, 4, 0), isNotNull);
    const corner = RouteLevel([0, 1, 2, 5, 10], {2: 32}, 8, null, 64, {0});
    final atCorner = const RouteState({2: 32}, 0).move(corner, 2, 0)!;
    expect(atCorner.move(corner, 0, 5), isNotNull);
    const wall = RouteLevel([0, 1, 2, 5], {0: 32}, 8, null, 64, {2});
    expect(start.move(wall, 0, 2), isNotNull);
    const gate = RouteLevel([0, 1, 2, 3, 4], {0: 32}, 8, 3, 64, {2});
    expect(start.move(gate, 0, 2), isNotNull);
    expect(const RouteState({0: 64}, 0).move(gate, 0, 2), isNull);
    expect(const RouteState({0: 64}, 0).move(gate, 0, 4)!.won(gate), isTrue);
    const bottom =
        RouteLevel([4, 9, 14, 19, 24, 29, 28], {9: 32}, 8, null, 64, {29});
    final atBottom = const RouteState({9: 32}, 0).move(bottom, 9, 29)!;
    expect(atBottom.move(bottom, 29, 24), isNotNull);
    const arrow =
        RouteLevel([1, 2, 3, 4, 0], {3: 32}, 8, null, 64, {}, {4: -1});
    final entered = const RouteState({3: 32}, 0).move(arrow, 3, 4)!;
    expect(entered.move(arrow, 4, 3), isNotNull);
    const turn = RouteLevel([0, 1, 2, 6, 7], {6: 32}, 8, null, 64, {}, {1: 1});
    final atArrow = const RouteState({6: 32}, 0).move(turn, 6, 1)!;
    expect(atArrow.move(turn, 1, 2), isNotNull);
    expect(atArrow.move(turn, 1, 0), isNull);
    expect(const RouteState({0: 32}, 0).move(turn, 0, 2), isNotNull);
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
    final unchanged = restoreRouteState(12, old, 3, 3);
    expect(unchanged.tiles, old);
    final revised = restoreRouteState(19, old, 3, 3);
    expect(revised.tiles, routeLevels[19].tiles);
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
