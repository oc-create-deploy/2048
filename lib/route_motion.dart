import 'routes_model.dart';

class RouteMotion {
  final RouteLevel level;
  final RouteState before, after;
  final int from, to;
  RouteMotion(this.level, this.before, this.after, this.from, this.to);
  int get value => before.tiles[from]!;
  bool get merged => before.tiles.containsKey(to);
  bool get unlocked => !before.gateOpen(level) && after.gateOpen(level);
  bool get icy {
    final step =
        from ~/ 5 == to ~/ 5 ? (to > from ? 1 : -1) : (to > from ? 5 : -5);
    for (var p = from;; p += step) {
      if (level.ice.contains(p)) return true;
      if (p == to) break;
    }
    return false;
  }
}
