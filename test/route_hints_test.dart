import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_2048/routes_model.dart';
import 'package:flutter_2048/route_hints.dart';

void main() {
  test('all authored starts have immediate legal hints through the exit', () {
    for (var n = 0; n < routeLevels.length; n++) {
      final level = routeLevels[n];
      var state = RouteState(Map.of(level.tiles), 0);
      final path = cachedRouteHint(n, state);
      expect(path, isNotNull, reason: 'level ${n + 1}');
      for (final step in path!) {
        state = state.move(level, step.$1, step.$2)!;
      }
      expect(state.won(level), isTrue);
    }
  });
  test('primitive isolate request solves a non-authored intermediate state',
      () async {
    for (final input in [(0, 0, 1), (2, 4, 3)]) {
      final level = routeLevels[input.$1];
      final state =
          RouteState(Map.of(level.tiles), 0).move(level, input.$2, input.$3)!;
      expect(cachedRouteHint(input.$1, state), isNull);
      final result =
          await compute(solveHintPayload, routeHintPayload(input.$1, state));
      expect(result['status'], 'found');
      var replay = state;
      for (final step in result['path'] as List) {
        replay = replay.move(level, step[0], step[1])!;
      }
      expect(replay.won(level), isTrue);
    }
    expect(solveHintPayload({'index': -1, 'moves': 0, 'tiles': []})['status'],
        'error');
  });
  test('search bounds and exhausted budgets return explicit outcomes', () {
    final level = routeLevels.last;
    expect(
        () => solveRoute(level, RouteState(Map.of(level.tiles), 0),
            maxVisited: 0),
        throwsA(isA<RouteSearchLimit>()));
    expect(
        solveHintPayload(routeHintPayload(
            0, RouteState(Map.of(routeLevels.first.tiles), 6)))['status'],
        'noRoute');
  });
}
