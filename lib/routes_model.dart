import 'dart:collection';

class RouteLevel {
  final List<int> path;
  final Map<int, int> tiles;
  final int budget;
  final int? gate;
  const RouteLevel(this.path, this.tiles, this.budget, [this.gate]);
  int get exit => path.last;
  static final _wallCache = Expando<Set<int>>();
  Set<int> get walls => _wallCache[this] ??= {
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
  const RouteLevel([0, 1, 2, 6, 7, 11, 12, 17, 18, 19, 24, 29],
      {0: 8, 2: 8, 12: 8, 17: 8}, 7, 24),
  const RouteLevel([4, 9, 13, 14, 16, 17, 18, 19, 21, 23, 26, 27, 28, 29],
      {4: 8, 14: 8, 18: 8, 21: 8}, 9, 28),
  const RouteLevel([0, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 14, 2],
      {0: 8, 10: 8, 12: 8, 14: 8}, 6, 3),
  const RouteLevel([0, 1, 2, 3, 7, 8, 12, 13, 18, 20, 21, 22, 23, 25],
      {0: 8, 2: 8, 8: 8, 23: 8}, 8, 20),
  const RouteLevel([2, 3, 4, 7, 11, 12, 15, 16, 17, 20, 22, 25, 26, 27, 28, 29],
      {4: 8, 7: 8, 16: 8, 20: 8}, 10, 28),
  const RouteLevel([0, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 17, 19, 24, 29],
      {0: 8, 15: 8, 12: 8, 8: 8}, 9, 24),
  const RouteLevel([0, 1, 2, 7, 8, 12, 13, 14, 18, 19, 24, 26, 27, 28, 29, 25],
      {0: 8, 7: 8, 14: 8, 24: 8}, 9, 26),
  const RouteLevel([4, 6, 9, 10, 11, 12, 13, 14, 15, 20, 21, 22, 27, 28, 29],
      {4: 8, 13: 8, 10: 8, 20: 8}, 10, 28),
  const RouteLevel([0, 1, 6, 7, 8, 9, 11, 12, 13, 16, 18, 21, 22, 23, 4],
      {0: 8, 6: 8, 21: 8, 18: 8}, 8, 9),
  const RouteLevel([3, 4, 5, 6, 7, 8, 11, 12, 13, 16, 18, 21, 22, 23, 0],
      {4: 8, 8: 8, 23: 8, 16: 8}, 8, 5),
  const RouteLevel([0, 5, 6, 7, 8, 9, 12, 13, 14, 17, 18, 19, 22, 27, 28, 29],
      {0: 8, 7: 8, 14: 8, 18: 8}, 9, 28),
  const RouteLevel([4, 5, 6, 7, 8, 9, 10, 11, 12, 15, 16, 17, 22, 26, 27, 25],
      {4: 8, 7: 8, 10: 8, 16: 8}, 9, 26),
  const RouteLevel([0, 1, 2, 3, 4, 8, 9, 13, 14, 15, 16, 17, 18, 19, 20, 25],
      {0: 8, 3: 8, 14: 8, 18: 8}, 7, 20),
  const RouteLevel([0, 1, 2, 3, 4, 5, 6, 10, 11, 15, 16, 17, 18, 19, 24, 29],
      {4: 8, 1: 8, 10: 8, 16: 8}, 7, 24),
  const RouteLevel(
      [0, 5, 7, 8, 9, 10, 11, 12, 15, 16, 17, 20, 22, 25, 26, 27, 4],
      {0: 8, 15: 8, 26: 8, 17: 8},
      8,
      9),
  const RouteLevel(
      [4, 5, 6, 7, 9, 12, 13, 14, 17, 18, 19, 22, 24, 27, 28, 29, 0],
      {4: 8, 19: 8, 28: 8, 17: 8},
      8,
      5),
  const RouteLevel(
      [0, 1, 2, 6, 7, 9, 11, 12, 14, 17, 19, 22, 24, 27, 28, 29, 4],
      {0: 4, 7: 4, 22: 8, 29: 16},
      7,
      9),
  const RouteLevel(
      [2, 3, 4, 5, 7, 8, 10, 12, 13, 15, 17, 20, 22, 25, 26, 27, 0],
      {4: 4, 7: 4, 22: 8, 25: 16},
      7,
      5),
  const RouteLevel([0, 5, 6, 7, 10, 11, 12, 13, 14, 19, 20, 21, 22, 23, 24, 25],
      {0: 4, 11: 4, 14: 8, 24: 16}, 7, 20),
  const RouteLevel([4, 8, 9, 10, 11, 12, 13, 14, 15, 20, 21, 22, 23, 24, 29],
      {4: 4, 13: 4, 10: 8, 20: 16}, 7, 24),
  const RouteLevel(
      [0, 1, 6, 7, 10, 11, 12, 13, 14, 15, 17, 19, 20, 21, 22, 24, 29],
      {0: 4, 11: 4, 20: 8, 12: 8, 1: 8},
      11,
      24),
  const RouteLevel(
      [3, 4, 8, 9, 10, 11, 12, 13, 14, 15, 17, 19, 20, 22, 23, 24, 25],
      {4: 4, 13: 4, 24: 8, 12: 8, 3: 8},
      9,
      20),
  const RouteLevel(
      [0, 2, 3, 4, 5, 7, 9, 10, 11, 12, 14, 16, 17, 18, 19, 21, 22, 27, 28, 29],
      {0: 4, 12: 4, 4: 8, 19: 8, 2: 8},
      8,
      28),
  const RouteLevel(
      [0, 1, 2, 4, 5, 7, 9, 10, 12, 13, 14, 15, 16, 17, 18, 22, 23, 26, 27, 25],
      {4: 4, 12: 4, 0: 8, 15: 8, 1: 8},
      9,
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

const campaignRevision = 2;
RouteState restoreRouteState(
    int index, Map<int, int>? savedTiles, int moves, int savedRevision) {
  final level = routeLevels[index];
  if (savedTiles == null || (index >= 12 && savedRevision < campaignRevision)) {
    return RouteState(Map.of(level.tiles), 0);
  }
  return RouteState(Map.of(savedTiles), moves);
}
