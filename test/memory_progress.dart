import 'package:hive/hive.dart';
import 'package:flutter_2048/route_guide.dart';
import 'package:flutter_2048/routes_model.dart';

class MemoryProgress implements Box<dynamic> {
  final Map<dynamic, dynamic> data;
  MemoryProgress(
      {bool seen = true, int level = 0, int moves = 0, Map<int, int>? board})
      : data = {
          'onboardingRevision': seen ? routeGuideRevision : 0,
          'level': level,
          'unlocked': 35,
          'campaignRevision': campaignRevision,
          'moves': moves,
          'board': board ?? Map.of(routeLevels[level].tiles),
        };
  @override
  dynamic get(dynamic key, {dynamic defaultValue}) => data[key] ?? defaultValue;
  @override
  Future<void> put(dynamic key, dynamic value) async {
    data[key] = value;
  }

  @override
  Future<void> putAll(Map<dynamic, dynamic> entries) async {
    data.addAll(entries);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
