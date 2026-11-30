import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'routes_model.dart';
import 'route_guide.dart';
import 'route_hints.dart';
import 'route_board.dart';
import 'route_widgets.dart';
import 'campaign.dart';
import 'route_ads.dart';
import 'package:url_launcher/url_launcher.dart';

const aqua = Color(0xff63f9ed);
const ice = Color(0xffc9eff9);

class Game extends StatefulWidget {
  final Box<dynamic>? progress;
  const Game({super.key, this.progress});
  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  int index = 0, unlocked = 0;
  late RouteState board;
  final history = <RouteState>[];
  int? selected, hinted;
  bool hintBusy = false, guideShowing = false;
  int hintRequest = 0;
  String message = 'Tap a tile, then a clear cell in its row or column.';
  RouteLevel get level => routeLevels[index];
  @override
  void initState() {
    super.initState();
    unlocked = (widget.progress?.get('unlocked', defaultValue: 0) as int? ?? 0)
        .clamp(0, routeLevels.length - 1);
    index = (widget.progress?.get('level', defaultValue: 0) as int? ?? 0)
        .clamp(0, unlocked);
    board = RouteState(Map.of(level.tiles), 0);
    final saved = widget.progress?.get('board');
    final revision =
        widget.progress?.get('campaignRevision', defaultValue: 1) as int? ?? 1;
    board = restoreRouteState(
        index,
        saved is Map ? saved.map((k, v) => MapEntry(k as int, v as int)) : null,
        widget.progress?.get('moves', defaultValue: 0) as int? ?? 0,
        revision);
    if (saved is Map && needsRouteReset(index, revision)) {
      message =
          'This route has been redesigned. Your unlocked levels are preserved.';
      save();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted &&
          (widget.progress?.get('onboardingRevision', defaultValue: 0)
                      as int? ??
                  0) <
              routeGuideRevision) {
        await showGuide(firstLaunch: true);
      }
      if (mounted) {
        RouteAds.instance.initialize();
        if (board.won(level) || board.moves >= level.budget) showResult();
      }
    });
    RouteAds.instance.addListener(adsChanged);
  }

  void adsChanged() {
    if (mounted) setState(() {});
  }

  void cancelHint() {
    hintRequest++;
    hintBusy = false;
  }

  Future<void> showGuide({bool firstLaunch = false}) async {
    if (guideShowing || !mounted) return;
    setState(() => guideShowing = true);
    try {
      final completed = await showDialog<bool>(
          context: context,
          barrierDismissible: !firstLaunch,
          builder: (_) => RouteGuide(firstLaunch: firstLaunch));
      if (firstLaunch && completed == true) {
        await widget.progress?.put('onboardingRevision', routeGuideRevision);
      }
    } catch (_) {
      // A storage failure may show the guide again; it must not block play.
    } finally {
      if (mounted) setState(() => guideShowing = false);
    }
  }

  void save() {
    widget.progress?.putAll({
      'unlocked': unlocked,
      'level': index,
      'board': board.tiles,
      'moves': board.moves,
      'campaignRevision': campaignRevision
    });
  }

  void load(int n) {
    setState(() {
      cancelHint();
      index = n;
      board = RouteState(Map.of(level.tiles), 0);
      history.clear();
      selected = null;
      hinted = null;
      message = 'Make ${level.target}, then guide it to the exit.';
    });
    save();
  }

  void tap(int p) {
    if (board.won(level) || board.moves >= level.budget) return;
    // Hint already selects cell 1. Re-tapping it must not erase cell 2.
    if (hinted != null && selected == p) return;
    final next = selected == null ? null : board.move(level, selected!, p);
    setState(() {
      cancelHint();
      hinted = null;
      if (next != null) {
        history.add(board);
        board = next;
        selected = null;
        message = board.gateOpen(level)
            ? 'Gate unlocked. Guide ${level.target} to the exit.'
            : 'Merge matching tiles. Every slide costs one move.';
        if (board.won(level)) {
          unlocked =
              math.max(unlocked, math.min(index + 1, routeLevels.length - 1));
          message = 'Route complete!';
        }
      } else if (board.tiles.containsKey(p)) {
        selected = p;
        message = 'Choose a clear destination, or an equal tile to merge.';
      } else {
        message = 'Path blocked. Use a straight, clear route.';
      }
    });
    save();
    if (board.won(level) || board.moves >= level.budget) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showResult();
      });
    }
  }

  Future<void> hint() async {
    if (hintBusy || board.won(level)) return;
    if (board.moves >= level.budget) {
      setState(() =>
          message = 'Out of moves. Undo or Restart, then ask for a hint.');
      return;
    }
    final snapshot = board, snapshotIndex = index;
    final request = ++hintRequest;
    setState(() {
      hintBusy = true;
      message = 'Finding a route…';
      hinted = null;
    });
    try {
      var path = cachedRouteHint(snapshotIndex, snapshot);
      String status = 'found';
      if (path == null) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || request != hintRequest) return;
        final result = await compute(
                solveHintPayload, routeHintPayload(snapshotIndex, snapshot))
            .timeout(const Duration(seconds: 6));
        status = result['status'] as String;
        final raw = result['path'] as List?;
        path = raw?.map((p) => ((p as List)[0] as int, p[1] as int)).toList();
      }
      if (!mounted ||
          request != hintRequest ||
          snapshotIndex != index ||
          !identical(snapshot, board)) {
        return;
      }
      setState(() {
        if (status == 'limited') {
          message = 'That route is complex. Undo a move or retry Hint.';
        } else if (status == 'error') {
          message = 'Hint could not load. Tap Hint to retry.';
        } else if (path == null || path.isEmpty) {
          message = 'No winning route remains. Undo your last move or Restart.';
        } else {
          final step = path.first;
          if (snapshot.move(level, step.$1, step.$2) == null) {
            message = 'The board changed. Tap Hint again.';
            return;
          }
          selected = step.$1;
          hinted = step.$2;
          message = 'Hint: move 1 to 2. ${path.length} moves to the exit.';
        }
      });
    } catch (_) {
      if (mounted && request == hintRequest) {
        setState(() => message = 'Hint could not load. Tap Hint to retry.');
      }
    } finally {
      if (mounted && request == hintRequest) setState(() => hintBusy = false);
    }
  }

  @override
  void dispose() {
    RouteAds.instance.removeListener(adsChanged);
    super.dispose();
  }

  Widget label(String text, double size, {Color color = routeInk}) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text,
          maxLines: 1,
          style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -.3)));

  @override
  Widget build(BuildContext context) => Scaffold(
      body: RouteBackground(
          chapter: index ~/ 6,
          child: SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(children: [
                        Expanded(child: LayoutBuilder(builder: (context, box) {
                          final compact = box.maxHeight < 620;
                          return Padding(
                              padding: EdgeInsets.fromLTRB(
                                  16, compact ? 2 : 10, 16, 4),
                              child: Column(children: [
                                SizedBox(
                                    height: compact ? 36 : 46,
                                    child: Row(children: [
                                      const Expanded(
                                          child: RouteBrand(compact: true)),
                                      IconButton(
                                          tooltip: 'How to play',
                                          onPressed: help,
                                          icon: const Icon(
                                              Icons.help_outline_rounded,
                                              color: routeMuted)),
                                      PopupMenuButton<String>(
                                          tooltip: 'Settings and privacy',
                                          onSelected: (v) async {
                                            if (v == 'choices') {
                                              await RouteAds.instance
                                                  .privacyChoices();
                                            } else {
                                              await launchUrl(
                                                  Uri.parse(
                                                      'https://classic-2048-game.pages.dev/privacy/'),
                                                  mode: LaunchMode
                                                      .externalApplication);
                                            }
                                          },
                                          itemBuilder: (_) => [
                                                const PopupMenuItem(
                                                    value: 'policy',
                                                    child:
                                                        Text('Privacy policy')),
                                                if (RouteAds
                                                    .instance.privacyRequired)
                                                  const PopupMenuItem(
                                                      value: 'choices',
                                                      child: Text(
                                                          'Ad privacy choices'))
                                              ])
                                    ])),
                                SizedBox(height: compact ? 4 : 10),
                                SizedBox(
                                    height: compact ? 48 : 66,
                                    child: Row(children: [
                                      RouteStat(
                                          title: 'ROUTE',
                                          value: '${index + 1}'.padLeft(2, '0'),
                                          icon: Icons.expand_more_rounded,
                                          onTap: chooseLevel),
                                      const SizedBox(width: 8),
                                      RouteStat(
                                          title: 'GOAL',
                                          value: '${level.target}',
                                          accent: routeMint),
                                      const SizedBox(width: 8),
                                      RouteStat(
                                          title: 'MOVES LEFT',
                                          value:
                                              '${level.budget - board.moves}',
                                          accent:
                                              level.budget - board.moves <= 3
                                                  ? const Color(0xffecc689)
                                                  : null)
                                    ])),
                                SizedBox(height: compact ? 5 : 12),
                                SizedBox(
                                    height: 22,
                                    child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(routeNames[index],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: routeInk)))),
                                Expanded(child:
                                    LayoutBuilder(builder: (context, space) {
                                  final w = math.min(
                                      space.maxWidth,
                                      math.max(
                                          0.0, (space.maxHeight - 2) / 1.2));
                                  return Center(
                                      child: SizedBox(
                                          key: const Key('play-area'),
                                          width: w,
                                          child: RouteBoard(
                                              level: level,
                                              state: board,
                                              onTap: tap,
                                              selected: selected,
                                              hinted: hinted)));
                                })),
                                SizedBox(
                                    height: compact ? 34 : 48,
                                    child: Row(children: [
                                      Icon(
                                          hinted != null
                                              ? Icons.lightbulb_outline_rounded
                                              : Icons.route_outlined,
                                          size: 17,
                                          color: routeMint),
                                      const SizedBox(width: 8),
                                      Expanded(
                                          child: Text(message,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontSize: compact ? 10 : 11,
                                                  height: 1.25,
                                                  color: routeInk)))
                                    ])),
                              ]));
                        })),
                        Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                            child: Row(children: [
                              RouteAction(
                                  title: 'Undo',
                                  icon: Icons.undo_rounded,
                                  onTap: history.isEmpty ? null : undo),
                              const SizedBox(width: 8),
                              RouteAction(
                                  title: 'Restart',
                                  icon: Icons.restart_alt_rounded,
                                  onTap: () => load(index)),
                              const SizedBox(width: 8),
                              RouteAction(
                                  title: hintBusy ? 'Thinking…' : 'Hint',
                                  icon: Icons.lightbulb_outline_rounded,
                                  primary: true,
                                  busy: hintBusy,
                                  onTap: board.won(level) || hintBusy
                                      ? null
                                      : hint)
                            ])),
                        RouteBanner(visible: !guideShowing),
                      ]))))));

  void undo() {
    if (history.isEmpty) return;
    setState(() {
      cancelHint();
      board = history.removeLast();
      selected = null;
      hinted = null;
      message = 'Move undone. Try another route.';
    });
    save();
  }

  bool resultShowing = false;
  Future<void> showResult() async {
    if (!mounted || resultShowing) return;
    resultShowing = true;
    await showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
            backgroundColor: const Color(0xff102935),
            insetPadding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
                child: RouteResult(
                    won: board.won(level),
                    moves: board.moves,
                    budget: level.budget,
                    route: routeNames[index],
                    onNext: () {
                      Navigator.pop(dialogContext);
                      if (index + 1 < routeLevels.length) {
                        load(index + 1);
                      } else {
                        chooseLevel();
                      }
                    },
                    onRestart: () {
                      Navigator.pop(dialogContext);
                      load(index);
                    },
                    onRoutes: () {
                      Navigator.pop(dialogContext);
                      chooseLevel();
                    }))));
    resultShowing = false;
  }

  void chooseLevel() {
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xff102935),
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (context) => SizedBox(
            height: MediaQuery.sizeOf(context).height * .88,
            child: RoutePicker(
                current: index,
                unlocked: unlocked,
                onPick: (n) {
                  Navigator.pop(context);
                  load(n);
                })));
  }

  void help() => showGuide();
}
