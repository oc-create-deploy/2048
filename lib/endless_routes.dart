import 'dart:math';
import 'routes_model.dart';
import 'route_solutions.dart';

/// Versioned constructive generator. Every puzzle carries a replayed solution.
class EndlessPuzzle {
  final RouteLevel level;
  final List<(int, int)> solution;
  const EndlessPuzzle(this.level, this.solution);
  Map<String, Object?> encode() => {
        'path': level.path,
        'tiles': [
          for (final e in level.tiles.entries) [e.key, e.value]
        ],
        'budget': level.budget,
        'gate': level.gate,
        'target': level.target,
        'ice': level.ice.toList(),
        'arrows': [
          for (final e in level.directions.entries) [e.key, e.value]
        ],
        'solution': [
          for (final s in solution) [s.$1, s.$2]
        ],
      };
  static EndlessPuzzle? restore(Object? raw) {
    try {
      if (raw is! Map) return null;
      final path = List<int>.from(raw['path'] as List);
      if (path.isEmpty ||
          path.length > 30 ||
          path.toSet().length != path.length ||
          path.any((p) => p < 0 || p >= 30)) {
        return null;
      }
      final tiles = {
        for (final p in raw['tiles'] as List) (p as List)[0] as int: p[1] as int
      };
      final level = RouteLevel(
          path,
          tiles,
          raw['budget'] as int,
          raw['gate'] as int?,
          raw['target'] as int,
          Set<int>.from(raw['ice'] as List), {
        for (final p in raw['arrows'] as List)
          (p as List)[0] as int: p[1] as int
      });
      final solution = [
        for (final p in raw['solution'] as List)
          ((p as List)[0] as int, p[1] as int)
      ];
      if (tiles.isEmpty ||
          !tiles.keys.every(path.contains) ||
          tiles.values.any((v) => v < 2 || (v & (v - 1)) != 0) ||
          tiles.values.fold<int>(0, (a, b) => a + b) != level.target ||
          solution.length > level.budget) {
        return null;
      }
      var state = RouteState(Map.of(tiles), 0);
      for (final step in solution) {
        final next = state.move(level, step.$1, step.$2);
        if (next == null) return null;
        state = next;
      }
      return state.won(level) ? EndlessPuzzle(level, solution) : null;
    } catch (_) {
      return null;
    }
  }

  List<(int, int)>? hint(RouteState current) {
    var replay = RouteState(Map.of(level.tiles), 0);
    for (var i = 0; i < solution.length; i++) {
      if (replay.key == current.key &&
          current.moves + solution.length - i <= level.budget) {
        return solution.sublist(i);
      }
      replay = replay.move(level, solution[i].$1, solution[i].$2)!;
    }
    return null;
  }
}

List<int> _neighbors(int p) => [
      for (final d in [-5, -1, 1, 5])
        if (p + d >= 0 &&
            p + d < 30 &&
            (d.abs() != 1 || p ~/ 5 == (p + d) ~/ 5))
          p + d
    ];
EndlessPuzzle generateEndless(int seed, int number) {
  final random = Random((seed ^ (number * 104729)) & 0x7fffffff);
  for (var attempt = 0; attempt < 80; attempt++) {
    final root = 6 + random.nextInt(18),
        exit = _neighbors(root)[random.nextInt(_neighbors(root).length)];
    final target = 1 << (6 + random.nextInt(min(5, 2 + number ~/ 3)));
    final tiles = <int, int>{root: target};
    final reverse = <(int, int)>[];
    final count = min(11, number < 3 ? 5 + number : 8 + number ~/ 8);
    for (var k = 1; k < count; k++) {
      final options = [
        for (final p in tiles.keys)
          if (tiles[p]! >= 4)
            for (final q in _neighbors(p))
              if (q != exit && !tiles.containsKey(q)) (p, q)
      ];
      if (options.isEmpty) break;
      final split = options[random.nextInt(options.length)];
      final half = tiles[split.$1]! ~/ 2;
      tiles[split.$1] = half;
      tiles[split.$2] = half;
      reverse.add((split.$2, split.$1));
    }
    if (tiles.length < count || tiles.values.toSet().length < 3) continue;
    final floor = tiles.keys.toSet()..add(exit);
    for (var k = 0; k < 2 + random.nextInt(3); k++) {
      final positions = tiles.keys.toList()..shuffle(random);
      for (final from in positions) {
        final d = const [-5, -1, 1, 5][random.nextInt(4)];
        var to = from;
        for (var distance = 0; distance < 1 + random.nextInt(3); distance++) {
          final next = to + d;
          if (!_neighbors(to).contains(next) ||
              next == exit ||
              tiles.containsKey(next)) {
            break;
          }
          to = next;
          floor.add(to);
        }
        if (to != from) {
          tiles[to] = tiles.remove(from)!;
          reverse.add((to, from));
          break;
        }
      }
    }
    // Add side pockets/loops and staging cells without replacing the merge tree.
    for (var k = 0; k < 3 + random.nextInt(6); k++) {
      final edges = [for (final p in floor) ..._neighbors(p)]..shuffle(random);
      if (edges.isNotEmpty) floor.add(edges.first);
    }
    final path = [...floor.where((p) => p != exit), exit];
    final witness = [...reverse.reversed, (root, exit)];
    final budget = witness.length + (number < 3 ? 1 : 0);
    final ice = <int>{};
    final arrows = <int, int>{};
    bool valid(RouteLevel l) {
      var s = RouteState(Map.of(tiles), 0);
      for (final step in witness) {
        final next = s.move(l, step.$1, step.$2);
        if (next == null) return false;
        s = next;
      }
      return s.won(l);
    }

    RouteLevel make() => RouteLevel(path, Map.of(tiles), budget,
        number >= 2 ? exit : null, target, Set.of(ice), Map.of(arrows));
    final candidates = floor.where((p) => p != exit).toList()..shuffle(random);
    if (number >= 2) {
      for (final p in candidates.take(2 + random.nextInt(3))) {
        ice.add(p);
        if (!valid(make())) ice.remove(p);
      }
    }
    if (number >= 3) {
      for (final p in candidates) {
        final departures =
            witness.where((s) => s.$1 == p).map((s) => s.$2 - s.$1).toSet();
        if (departures.length == 1 && !ice.contains(p)) {
          arrows[p] = departures.single;
          if (!valid(make())) arrows.remove(p);
          if (arrows.length >= 2) break;
        }
      }
    }
    final level = make();
    if (valid(level)) return EndlessPuzzle(level, witness);
  }
  // Exceptional fallback: an already validated authored puzzle, never an unchecked board.
  return EndlessPuzzle(routeLevels[2], routeSolutions[2]);
}

EndlessPuzzle generateEndlessPayload(List<int> input) =>
    generateEndless(input[0], input[1]);
