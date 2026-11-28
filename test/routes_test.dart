import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_2048/routes_model.dart';

void main() {
  test('all authored puzzles have a legal solution within budget', () {
    for (var n = 0; n < routeLevels.length; n++) {
      final level = routeLevels[n];
      var state = RouteState(Map.of(level.tiles), 0);
      final solution = solveRoute(level, state);
      expect(solution, isNotNull, reason: 'Level ${n + 1}');
      for (final step in solution!) {
        state = state.move(level, step.$1, step.$2)!;
      }
      expect(state.won(level), isTrue);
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
}
