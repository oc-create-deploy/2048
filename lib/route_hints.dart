import 'routes_model.dart';
import 'route_solutions.dart';

// Instant, validated hints for authored starts and states along their known route.
List<(int, int)>? cachedRouteHint(int index, RouteState current) {
  final level = routeLevels[index];
  var replay = RouteState(Map.of(level.tiles), 0);
  final witness = routeSolutions[index];
  for (var i = 0; i < witness.length; i++) {
    if (replay.key == current.key &&
        current.moves + witness.length - i <= level.budget) {
      var check = current;
      for (final step in witness.skip(i)) {
        final next = check.move(level, step.$1, step.$2);
        if (next == null) return null;
        check = next;
      }
      if (check.won(level)) return witness.sublist(i);
    }
    final step = witness[i];
    final next = replay.move(level, step.$1, step.$2);
    if (next == null) return null;
    replay = next;
  }
  return null;
}

// Only primitive state crosses the native isolate boundary; no UI/cache objects.
Map<String, Object?> routeHintPayload(int index, RouteState state,
        {RouteLevel? customLevel}) =>
    {
      if (customLevel != null)
        'level': {
          'path': customLevel.path,
          'budget': customLevel.budget,
          'gate': customLevel.gate,
          'target': customLevel.target,
          'ice': customLevel.ice.toList(),
          'directions': [
            for (final e in customLevel.directions.entries) [e.key, e.value]
          ]
        },
      'index': index,
      'moves': state.moves,
      'tiles': [
        for (final entry in state.tiles.entries) [entry.key, entry.value]
      ],
    };
Map<String, Object?> solveHintPayload(Map<String, Object?> input) {
  try {
    final index = input['index'] as int;
    final tiles = {
      for (final pair in input['tiles'] as List)
        (pair as List)[0] as int: pair[1] as int
    };
    final state = RouteState(tiles, input['moves'] as int);
    final raw = input['level'];
    final custom = raw is Map
        ? RouteLevel(
            List<int>.from(raw['path'] as List),
            {},
            raw['budget'] as int,
            raw['gate'] as int?,
            raw['target'] as int,
            Set<int>.from(raw['ice'] as List),
            {
              for (final pair in raw['directions'] as List)
                (pair as List)[0] as int: pair[1] as int
            })
        : null;
    final path = (custom == null ? cachedRouteHint(index, state) : null) ??
        solveRoute(custom ?? routeLevels[index], state,
            maxVisited: 80000, timeLimitMillis: 2500);
    return {
      'status': path == null ? 'noRoute' : 'found',
      'path': path == null
          ? null
          : [
              for (final step in path) [step.$1, step.$2]
            ]
    };
  } on RouteSearchLimit {
    return {'status': 'limited'};
  } catch (_) {
    return {'status': 'error'};
  }
}
