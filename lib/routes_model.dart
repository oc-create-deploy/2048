import 'dart:collection';

class RouteLevel {
  final List<int> path;
  final Map<int, int> tiles;
  final int budget;
  final int? gate;
  // Ice stops at a solid boundary or a merge; otherwise it must be crossed.
  // Arrows constrain departure, not entry. Crossing one still obeys its arrow.
  final int target;
  final Set<int> ice;
  final Map<int, int> directions;
  const RouteLevel(this.path, this.tiles, this.budget,
      [this.gate,
      this.target = 32,
      this.ice = const {},
      this.directions = const {}]);
  int get exit => path.last;
  bool canStep(int from, int step) {
    final to = from + step;
    return const {-5, -1, 1, 5}.contains(step) &&
        to >= 0 &&
        to < 30 &&
        path.contains(to) &&
        (step.abs() != 1 || from ~/ 5 == to ~/ 5);
  }

  static final _wallCache = Expando<Set<int>>();
  Set<int> get walls => _wallCache[this] ??= {
        for (var i = 0; i < 30; i++)
          if (!path.contains(i)) i
      };
}

// Authored branching routes. Level 1 teaches merging; level 2 starts the challenge.
final routeLevels = <RouteLevel>[
  const RouteLevel([0, 1, 2, 3, 4, 9, 14, 19, 24, 29], {0: 16, 3: 16}, 6),
  // 2: two-lane loops, staging pockets and deliberate merge ordering.
  const RouteLevel(
      [0, 1, 2, 5, 7, 10, 11, 12, 13, 14, 16, 19, 21, 22, 23, 24, 26, 29],
      {2: 4, 13: 4, 0: 8, 7: 16, 1: 32},
      12,
      null,
      64,
      {},
      {}),
  // 3: shortest 12, target 64; ordered chain and constrained routing.
  const RouteLevel([3, 4, 9, 13, 14, 16, 17, 18, 19, 21, 23, 26, 27, 28, 29],
      {16: 2, 19: 2, 17: 4, 21: 8, 13: 16, 4: 32}, 14, 28, 64, {23}, {}),
  // 4: shortest 12, target 64; ordered chain and constrained routing.
  const RouteLevel([0, 1, 6, 7, 8, 9, 11, 12, 13, 16, 18, 21, 22, 23, 28, 4],
      {0: 4, 7: 4, 28: 8, 18: 16, 1: 32}, 13, 9, 64, {23}, {22: -1}),
  // 5: shortest 9, target 64; ordered chain and constrained routing.
  const RouteLevel(
      [2, 3, 4, 7, 8, 11, 12, 15, 16, 17, 20, 22, 25, 26, 27, 28, 29],
      {8: 4, 17: 4, 20: 8, 26: 16, 3: 32},
      10,
      null,
      64,
      {22},
      {12: 5}),
  // 6: shortest 11, target 64; ordered chain and constrained routing.
  const RouteLevel([0, 1, 2, 3, 4, 5, 6, 9, 10, 11, 15, 16, 17, 18, 19, 24, 29],
      {18: 4, 10: 4, 15: 8, 4: 16, 17: 32}, 13, 24, 64, {0}, {5: 5}),
  // 7: shortest 12, target 64; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 6, 7, 10, 11, 12, 13, 14, 15, 17, 19, 20, 21, 22, 24, 25, 29],
      {20: 4, 6: 4, 1: 8, 17: 16, 13: 32},
      13,
      24,
      64,
      {10},
      {11: -1}),
  // 8: shortest 9, target 128; ordered chain and constrained routing.
  const RouteLevel([0, 1, 2, 3, 7, 8, 12, 13, 18, 19, 20, 21, 22, 23, 25],
      {18: 8, 22: 8, 21: 16, 3: 32, 13: 64}, 10, null, 128, {12}, {}),
  // 9: shortest 10, target 128; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 2, 3, 4, 5, 6, 10, 11, 15, 16, 17, 18, 19, 20, 24, 29],
      {18: 8, 19: 8, 0: 16, 4: 32, 2: 64},
      11,
      24,
      128,
      {15},
      {3: -1}),
  // 10: shortest 10, target 128; ordered chain and constrained routing.
  const RouteLevel([0, 1, 6, 7, 8, 9, 11, 12, 13, 16, 18, 21, 22, 23, 26, 4],
      {22: 8, 26: 8, 21: 16, 0: 32, 6: 64}, 10, 9, 128, {11, 13}, {16: -5}),
  // 11: shortest 10, target 128; ordered chain and constrained routing.
  const RouteLevel([0, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 14, 19, 2],
      {14: 8, 11: 8, 7: 16, 3: 32, 10: 64}, 10, null, 128, {5, 19}, {12: -1}),
  // 12: shortest 10, target 128; ordered chain and constrained routing.
  const RouteLevel([0, 1, 6, 7, 8, 9, 11, 12, 13, 16, 18, 21, 22, 23, 24, 4],
      {8: 8, 16: 8, 11: 16, 7: 32, 12: 64}, 10, 9, 128, {0, 1}, {6: -5}),
  // 13: shortest 10, target 128; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 2, 6, 7, 9, 11, 12, 14, 17, 18, 19, 22, 24, 27, 28, 29, 4],
      {6: 8, 14: 8, 27: 16, 7: 32, 19: 64},
      10,
      9,
      128,
      {1, 12},
      {18: -1}),
  // 14: shortest 10, target 256; ordered chain and constrained routing.
  const RouteLevel([0, 1, 2, 6, 7, 8, 11, 12, 17, 18, 19, 24, 29],
      {0: 16, 6: 16, 18: 32, 17: 64, 19: 128}, 10, null, 256, {1, 24}, {}),
  // 15: shortest 13, target 256; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 5, 6, 7, 10, 11, 12, 13, 14, 19, 20, 21, 22, 23, 24, 25],
      {1: 16, 24: 16, 14: 32, 22: 64, 12: 128},
      13,
      20,
      256,
      {19, 23},
      {}),
  // 16: shortest 12, target 256; ordered chain and constrained routing.
  const RouteLevel([3, 4, 5, 6, 7, 8, 11, 12, 13, 16, 18, 19, 21, 22, 23, 0],
      {4: 16, 21: 16, 12: 32, 3: 64, 11: 128}, 12, 5, 256, {6, 18}, {}),
  // 17: shortest 8, target 256; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 2, 6, 7, 8, 9, 11, 12, 14, 17, 19, 22, 24, 27, 28, 29, 4],
      {0: 16, 1: 16, 22: 32, 19: 64, 14: 128},
      12,
      null,
      256,
      {24, 27},
      {6: 5}),
  // 18: shortest 10, target 256; ordered chain and constrained routing.
  const RouteLevel([4, 9, 12, 13, 14, 16, 17, 18, 19, 21, 23, 26, 27, 28, 29],
      {9: 16, 26: 16, 4: 32, 23: 64, 14: 128}, 12, 28, 256, {19, 27}, {}),
  // 19: shortest 10, target 256; ordered chain and constrained routing.
  const RouteLevel(
      [4, 5, 6, 7, 9, 12, 13, 14, 17, 18, 19, 22, 24, 26, 27, 28, 29, 0],
      {7: 16, 29: 16, 17: 32, 26: 64, 4: 128},
      11,
      5,
      256,
      {9, 12, 24},
      {19: 5}),
  // 20: two-lane loops, staging pockets and deliberate merge ordering.
  const RouteLevel(
      [4, 3, 2, 9, 7, 14, 13, 12, 11, 10, 18, 15, 23, 22, 21, 20, 28, 25],
      {2: 32, 15: 32, 14: 64, 9: 128, 10: 256},
      14,
      20,
      512,
      {13, 12},
      {7: 5}),
  // 21: shortest 10, target 512; ordered chain and constrained routing.
  const RouteLevel(
      [0, 3, 5, 7, 8, 9, 10, 11, 12, 15, 16, 17, 20, 22, 25, 26, 27, 4],
      {10: 32, 26: 32, 25: 64, 11: 128, 8: 256},
      12,
      9,
      512,
      {5, 17, 27},
      {16: 1}),
  // 22: shortest 12, target 512; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 2, 7, 8, 12, 13, 14, 17, 18, 19, 24, 26, 27, 28, 29, 25],
      {29: 32, 12: 32, 1: 64, 18: 128, 7: 128, 2: 128},
      13,
      26,
      512,
      {13, 17, 27},
      {}),
  // 23: shortest 10, target 512; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 2, 3, 4, 8, 9, 13, 14, 15, 16, 17, 18, 19, 20, 24, 25],
      {13: 32, 9: 32, 20: 64, 8: 128, 15: 256},
      10,
      null,
      512,
      {2, 16, 24},
      {}),
  // 24: shortest 12, target 512; ordered chain and constrained routing.
  const RouteLevel(
      [4, 9, 11, 13, 14, 16, 17, 18, 19, 21, 23, 26, 27, 28, 29],
      {11: 32, 4: 32, 19: 64, 16: 128, 13: 256},
      12,
      28,
      512,
      {14, 23, 27},
      {9: 5}),
  // 25: shortest 10, target 512; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 2, 3, 4, 8, 9, 13, 14, 15, 16, 17, 18, 19, 20, 21, 25],
      {13: 32, 16: 32, 9: 64, 4: 128, 3: 128, 2: 128},
      10,
      20,
      512,
      {1, 14, 19},
      {}),
  // 26: two-lane loops, staging pockets and deliberate merge ordering.
  const RouteLevel(
      [25, 26, 27, 20, 22, 15, 16, 17, 18, 19, 11, 14, 6, 7, 8, 9, 1, 4],
      {14: 64, 27: 64, 18: 128, 25: 256, 19: 512},
      14,
      9,
      1024,
      {16, 17},
      {22: -5}),
  // 27: shortest 12, target 1024; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 2, 6, 7, 9, 11, 12, 14, 16, 17, 19, 22, 24, 27, 28, 29, 4],
      {24: 64, 11: 64, 2: 128, 22: 256, 14: 512},
      12,
      9,
      1024,
      {6, 7, 19},
      {}),
  // 28: shortest 10, target 1024; ordered chain and constrained routing.
  const RouteLevel(
      [0, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 17, 18, 19, 24, 29],
      {7: 64, 19: 64, 11: 128, 16: 256, 10: 256, 0: 256},
      12,
      24,
      1024,
      {6, 8, 9, 17},
      {12: -5}),
  // 29: shortest 10, target 1024; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 2, 3, 7, 8, 12, 13, 14, 18, 19, 24, 26, 27, 28, 29, 25],
      {2: 64, 14: 64, 3: 128, 24: 256, 13: 512},
      12,
      null,
      1024,
      {1, 12, 27, 28},
      {}),
  // 30: shortest 11, target 1024; ordered chain and constrained routing.
  const RouteLevel(
      [0, 1, 5, 7, 8, 9, 10, 11, 12, 15, 16, 17, 20, 22, 25, 26, 27, 4],
      {7: 64, 5: 64, 0: 128, 11: 256, 8: 512},
      11,
      9,
      1024,
      {15, 16, 17, 26},
      {}),
  // 31: shortest 9, target 1024; ordered chain and constrained routing.
  const RouteLevel(
      [3, 4, 6, 8, 9, 10, 11, 12, 13, 14, 15, 17, 19, 20, 22, 23, 24, 25],
      {24: 64, 23: 64, 17: 128, 4: 256, 9: 256, 19: 256},
      10,
      20,
      1024,
      {11, 13, 15, 22},
      {}),
  // 32: two-lane loops, staging pockets and deliberate merge ordering.
  const RouteLevel(
      [29, 28, 27, 24, 22, 19, 18, 17, 16, 15, 13, 10, 8, 7, 6, 5, 3, 0],
      {8: 128, 28: 128, 19: 256, 15: 512, 16: 1024},
      11,
      5,
      2048,
      {18, 17},
      {22: -5}),
  // 33: shortest 10, target 2048; ordered chain and constrained routing.
  const RouteLevel(
      [1, 4, 5, 6, 7, 8, 9, 10, 11, 12, 15, 16, 17, 22, 26, 27, 25],
      {11: 128, 27: 128, 9: 256, 15: 512, 1: 1024},
      10,
      26,
      2048,
      {6, 8, 10, 22},
      {16: 1}),
  // 34: shortest 10, target 2048; ordered chain and constrained routing.
  const RouteLevel(
      [0, 5, 6, 7, 10, 11, 12, 13, 14, 17, 19, 20, 21, 22, 23, 24, 25],
      {22: 128, 11: 128, 23: 256, 10: 512, 12: 512, 13: 512},
      10,
      20,
      2048,
      {6, 14, 19, 24},
      {}),
  // 35: shortest 10, target 2048; ordered chain and constrained routing.
  const RouteLevel(
      [0, 5, 6, 7, 8, 9, 12, 13, 14, 17, 18, 19, 22, 26, 27, 28, 29],
      {27: 128, 8: 128, 5: 256, 7: 512, 28: 1024},
      10,
      null,
      2048,
      {12, 13, 19, 22},
      {17: 5}),
  // 36: shortest 10, target 2048; ordered chain and constrained routing.
  const RouteLevel(
      [0, 5, 7, 8, 9, 10, 11, 12, 15, 16, 17, 18, 20, 22, 25, 26, 27, 4],
      {7: 128, 16: 128, 10: 256, 25: 512, 5: 1024},
      13,
      9,
      2048,
      {8, 11, 20, 27},
      {17: -1}),
];

class RouteState {
  final Map<int, int> tiles;
  final int moves;
  const RouteState(this.tiles, this.moves);
  bool won(RouteLevel level) => tiles[level.exit] == level.target;
  bool gateOpen(RouteLevel level) => tiles.values.contains(level.target);
  RouteState? move(RouteLevel level, int from, int to) {
    if (moves >= level.budget ||
        won(level) ||
        from == to ||
        !tiles.containsKey(from) ||
        !level.path.contains(from) ||
        !level.path.contains(to)) {
      return null;
    }
    if (from ~/ 5 != to ~/ 5 && from % 5 != to % 5) return null;
    final step =
        from ~/ 5 == to ~/ 5 ? (to > from ? 1 : -1) : (to > from ? 5 : -5);
    if (level.directions.containsKey(from) && level.directions[from] != step) {
      return null;
    }
    final solidAhead = !level.canStep(to, step) ||
        (to + step == level.gate && !gateOpen(level));
    if (level.ice.contains(to) && tiles[to] != tiles[from] && !solidAhead) {
      return null;
    }
    for (var p = from + step;; p += step) {
      if (level.walls.contains(p) ||
          (p == level.gate && !gateOpen(level)) ||
          (p != to &&
              level.directions.containsKey(p) &&
              level.directions[p] != step)) {
        return null;
      }
      if (tiles.containsKey(p) && (p != to || tiles[p] != tiles[from])) {
        return null;
      }
      if (p == to) break;
    }
    if (to == level.exit && tiles[from] != level.target) return null;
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

class RouteSearchLimit implements Exception {
  const RouteSearchLimit();
}

class _SearchNode {
  final RouteState state;
  final int parent, from, to;
  const _SearchNode(this.state, this.parent, this.from, this.to);
}

// A* prioritizes merges instead of expanding every arbitrary slide first.
// Each remaining tile needs a merge or the final exit move: an admissible bound.
List<(int, int)>? solveRoute(RouteLevel level, RouteState start,
    {int? maxVisited, int? timeLimitMillis}) {
  final clock = Stopwatch()..start();
  final nodes = <_SearchNode>[_SearchNode(start, -1, -1, -1)];
  final pending = SplayTreeMap<int, Queue<int>>();
  final best = <String, int>{start.key: start.moves};
  void enqueue(int id) {
    final state = nodes[id].state;
    final priority = state.moves + (state.won(level) ? 0 : state.tiles.length);
    (pending[priority] ??= Queue<int>()).add(id);
  }

  enqueue(0);
  var expanded = 0;
  while (pending.isNotEmpty) {
    if ((expanded++ & 127) == 0 &&
        ((maxVisited != null && best.length > maxVisited) ||
            (timeLimitMillis != null &&
                clock.elapsedMilliseconds > timeLimitMillis))) {
      throw const RouteSearchLimit();
    }
    final priority = pending.firstKey()!;
    final bucket = pending[priority]!;
    final id = bucket.removeFirst();
    if (bucket.isEmpty) pending.remove(priority);
    final state = nodes[id].state;
    if (best[state.key] != state.moves) continue;
    if (state.won(level)) {
      final result = <(int, int)>[];
      for (var p = id; nodes[p].parent != -1; p = nodes[p].parent) {
        result.add((nodes[p].from, nodes[p].to));
      }
      return result.reversed.toList();
    }
    if (state.moves + state.tiles.length > level.budget) continue;
    for (final from in state.tiles.keys) {
      for (final to in level.path) {
        final next = state.move(level, from, to);
        if (next == null) continue;
        final key = next.key;
        if (best.containsKey(key) && best[key]! <= next.moves) continue;
        best[key] = next.moves;
        nodes.add(_SearchNode(next, id, from, to));
        enqueue(nodes.length - 1);
      }
    }
  }
  return null;
}

const campaignRevision = 4;
const revisedRoutes4 = {1, 19, 25, 31};
bool needsRouteReset(int index, int revision) =>
    (index >= 1 && revision < 3) ||
    (revision < 4 && revisedRoutes4.contains(index));
RouteState restoreRouteState(
    int index, Map<int, int>? savedTiles, int moves, int savedRevision) {
  final level = routeLevels[index];
  if (savedTiles == null || needsRouteReset(index, savedRevision)) {
    return RouteState(Map.of(level.tiles), 0);
  }
  return RouteState(Map.of(savedTiles), moves);
}
