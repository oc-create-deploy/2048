import 'dart:collection';

class RouteLevel {
  final List<int> path;
  final Map<int, int> tiles;
  final int budget;
  final int? gate;
  const RouteLevel(this.path, this.tiles, this.budget, [this.gate]);
  int get exit => path.last;
  Set<int> get walls => {
        for (var i = 0; i < 30; i++)
          if (!path.contains(i)) i
      };
}

// Authored corridors: no random spawns, all puzzle state is deterministic.
final routeLevels = <RouteLevel>[
  const RouteLevel([0, 1, 2, 3, 4, 9, 14, 19, 24, 29], {0: 16, 3: 16}, 6),
  const RouteLevel([0, 5, 10, 15, 20, 25, 26, 27, 28, 29], {0: 16, 15: 16}, 6),
  const RouteLevel(
      [0, 1, 2, 7, 12, 17, 22, 27, 28, 29], {0: 16, 7: 8, 17: 8}, 8),
  const RouteLevel(
      [4, 3, 2, 7, 12, 11, 10, 15, 20, 25], {4: 16, 12: 8, 10: 8}, 9),
  const RouteLevel([0, 5, 10, 11, 12, 7, 2, 3, 4, 9, 14, 19, 24, 29],
      {0: 16, 11: 16}, 10, 24),
  const RouteLevel([4, 9, 14, 13, 12, 17, 22, 21, 20, 25, 26, 27, 28, 29],
      {4: 16, 13: 8, 17: 8}, 12, 28),
  const RouteLevel([0, 1, 2, 3, 4, 9, 14, 13, 12, 11, 10, 15, 20, 25],
      {0: 8, 2: 8, 9: 16}, 12, 20),
  const RouteLevel([0, 5, 10, 15, 20, 21, 22, 17, 12, 7, 2, 3, 4],
      {0: 16, 15: 8, 22: 8}, 12, 3),
  const RouteLevel([0, 1, 2, 7, 12, 13, 14, 19, 24, 23, 22, 27, 28, 29],
      {0: 8, 7: 8, 14: 16}, 13, 28),
  const RouteLevel([4, 3, 2, 1, 0, 5, 10, 11, 12, 17, 22, 27, 28, 29],
      {4: 16, 1: 8, 11: 8}, 13, 28),
  const RouteLevel([0, 5, 10, 11, 12, 7, 2, 3, 4, 9, 14, 19, 24, 29],
      {0: 8, 10: 8, 12: 16}, 14, 24),
  const RouteLevel([0, 1, 2, 7, 12, 11, 16, 21, 22, 23, 18, 13, 14, 19, 24, 29],
      {0: 8, 7: 8, 16: 16}, 16, 24),
  const RouteLevel(
      [0, 1, 2, 7, 12, 17, 18, 19, 24, 29], {0: 8, 2: 8, 17: 16}, 6, 24),
  const RouteLevel([4, 9, 14, 19, 18, 17, 16, 21, 26, 27, 28, 29],
      {4: 8, 14: 8, 17: 16}, 8, 28),
  const RouteLevel(
      [0, 5, 10, 11, 12, 13, 14, 9, 4, 3, 2], {0: 8, 11: 8, 9: 16}, 8, 3),
  const RouteLevel(
      [0, 1, 2, 3, 8, 13, 18, 23, 22, 21, 20, 25], {0: 8, 8: 8, 18: 16}, 8, 20),
  const RouteLevel([4, 3, 2, 7, 12, 17, 16, 15, 20, 25, 26, 27, 28, 29],
      {4: 8, 7: 8, 16: 16}, 9, 28),
  const RouteLevel([0, 5, 10, 15, 16, 17, 12, 7, 8, 9, 14, 19, 24, 29],
      {0: 8, 15: 8, 7: 16}, 7, 24),
  const RouteLevel([0, 1, 2, 7, 12, 13, 14, 19, 24, 29, 28, 27, 26, 25],
      {0: 8, 7: 8, 19: 16}, 9, 26),
  const RouteLevel([4, 9, 14, 13, 12, 11, 10, 15, 20, 21, 22, 27, 28, 29],
      {4: 8, 13: 8, 15: 16}, 10, 28),
  const RouteLevel([0, 1, 6, 11, 16, 21, 22, 23, 18, 13, 8, 9, 4],
      {0: 8, 11: 8, 23: 16}, 9, 9),
  const RouteLevel([4, 3, 8, 13, 18, 23, 22, 21, 16, 11, 6, 5, 0],
      {4: 8, 13: 8, 21: 16}, 9, 5),
  const RouteLevel([0, 5, 6, 7, 8, 9, 14, 19, 18, 17, 22, 27, 28, 29],
      {0: 8, 7: 8, 19: 16}, 9, 28),
  const RouteLevel([4, 9, 8, 7, 6, 5, 10, 15, 16, 17, 22, 27, 26, 25],
      {4: 8, 7: 8, 15: 16}, 9, 26),
  const RouteLevel([0, 1, 2, 3, 4, 9, 14, 19, 18, 17, 16, 15, 20, 25],
      {0: 8, 3: 8, 19: 16}, 7, 20),
  const RouteLevel([4, 3, 2, 1, 0, 5, 10, 15, 16, 17, 18, 19, 24, 29],
      {4: 8, 1: 8, 15: 16}, 7, 24),
  const RouteLevel([0, 5, 10, 15, 20, 25, 26, 27, 22, 17, 12, 7, 8, 9, 4],
      {0: 8, 15: 8, 22: 16}, 9, 9),
  const RouteLevel([4, 9, 14, 19, 24, 29, 28, 27, 22, 17, 12, 7, 6, 5, 0],
      {4: 8, 19: 8, 22: 16}, 9, 5),
  const RouteLevel([0, 1, 2, 7, 12, 17, 22, 27, 28, 29, 24, 19, 14, 9, 4],
      {0: 8, 12: 8, 28: 16}, 8, 9),
  const RouteLevel([4, 3, 2, 7, 12, 17, 22, 27, 26, 25, 20, 15, 10, 5, 0],
      {4: 8, 12: 8, 26: 16}, 8, 5),
  const RouteLevel([0, 5, 10, 11, 12, 13, 14, 19, 24, 23, 22, 21, 20, 25],
      {0: 8, 11: 8, 19: 16}, 9, 20),
  const RouteLevel([4, 9, 14, 13, 12, 11, 10, 15, 20, 21, 22, 23, 24, 29],
      {4: 8, 13: 8, 15: 16}, 9, 24),
  const RouteLevel(
      [0, 1, 6, 11, 10, 15, 20, 21, 22, 17, 12, 13, 14, 19, 24, 29],
      {0: 8, 11: 16, 21: 8},
      10,
      24),
  const RouteLevel(
      [4, 3, 8, 13, 14, 19, 24, 23, 22, 17, 12, 11, 10, 15, 20, 25],
      {4: 16, 13: 8, 23: 8},
      9,
      20),
  const RouteLevel(
      [0, 5, 10, 11, 12, 7, 2, 3, 4, 9, 14, 19, 18, 17, 22, 27, 28, 29],
      {0: 8, 11: 8, 9: 16},
      10,
      28),
  const RouteLevel(
      [4, 9, 14, 13, 12, 7, 2, 1, 0, 5, 10, 15, 16, 17, 22, 27, 26, 25],
      {4: 8, 13: 16, 5: 8},
      11,
      26),
];

class RouteState {
  final Map<int, int> tiles;
  final int moves;
  const RouteState(this.tiles, this.moves);
  bool won(RouteLevel level) => tiles[level.exit] == 32;
  bool get gateOpen => tiles.values.contains(32);
  RouteState? move(RouteLevel level, int from, int to) {
    if (moves >= level.budget ||
        won(level) ||
        from == to ||
        !tiles.containsKey(from) ||
        level.walls.contains(to)) {
      return null;
    }
    if (from ~/ 5 != to ~/ 5 && from % 5 != to % 5) return null;
    final step =
        from ~/ 5 == to ~/ 5 ? (to > from ? 1 : -1) : (to > from ? 5 : -5);
    for (var p = from + step;; p += step) {
      if (level.walls.contains(p) || (p == level.gate && !gateOpen)) {
        return null;
      }
      if (tiles.containsKey(p) && (p != to || tiles[p] != tiles[from])) {
        return null;
      }
      if (p == to) break;
    }
    if (to == level.exit && tiles[from] != 32) return null;
    final next = Map<int, int>.from(tiles);
    final value = next.remove(from)!;
    next[to] = value + (next[to] ?? 0);
    return RouteState(next, moves + 1);
  }

  String get key {
    final keys = tiles.keys.toList()..sort();
    return keys.map((p) => '$p:${tiles[p]}').join(',');
  }
}

// Breadth-first search returns a shortest legal route, also used for content validation.
List<(int, int)>? solveRoute(RouteLevel level, RouteState start) {
  final queue = Queue<(RouteState, List<(int, int)>)>()..add((start, []));
  final seen = <String>{start.key};
  while (queue.isNotEmpty) {
    final (state, path) = queue.removeFirst();
    if (state.won(level)) return path;
    for (final from in state.tiles.keys) {
      for (final to in level.path) {
        final next = state.move(level, from, to);
        if (next != null && seen.add(next.key)) {
          queue.add((next, [...path, (from, to)]));
        }
      }
    }
  }
  return null;
}
