import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'routes_model.dart';
import 'route_guide.dart';
import 'route_hints.dart';
import 'route_board.dart';
import 'route_widgets.dart';
import 'route_ads.dart';
import 'route_rewards.dart';
import 'route_motion.dart';
import 'package:url_launcher/url_launcher.dart';

const aqua = Color(0xff63f9ed);
const ice = Color(0xffc9eff9);

class Game extends StatefulWidget {
  final Box<dynamic>? progress;
  final Future<bool> Function()? rewardGate;
  const Game({super.key, this.progress, this.rewardGate});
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
  bool menu = true, rewardBusy = false;
  RouteMotion? motion;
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
      motion = null;
      menu = false;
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
    if (rewardBusy ||
        hintBusy ||
        motion != null ||
        board.won(level) ||
        board.moves >= level.budget) {
      return;
    }
    // Hint already selects cell 1. Re-tapping it must not erase cell 2.
    if (hinted != null && selected == p) return;
    final next = selected == null ? null : board.move(level, selected!, p);
    setState(() {
      cancelHint();
      hinted = null;
      if (next != null) {
        final before = board;
        history.add(board);
        board = next;
        if (!MediaQuery.disableAnimationsOf(context)) {
          motion = RouteMotion(level, before, next, selected!, p);
        }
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
    if (motion == null) finishMotion();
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

  void notify(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 105),
          duration: const Duration(seconds: 2),
          content: Text(text)));
  }

  void finishMotion() {
    if (!mounted) return;
    setState(() => motion = null);
    if (!menu && (board.won(level) || board.moves >= level.budget)) {
      showResult();
    }
  }

  Future<void> rewarded(String action) async {
    if (rewardBusy ||
        motion != null ||
        hintBusy ||
        (action == 'Undo' && history.isEmpty) ||
        (action == 'Hint' &&
            (hinted != null ||
                board.won(level) ||
                board.moves >= level.budget))) {
      return;
    }
    final choice = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text('One $action'),
                content: Text(
                    'Watch a rewarded ad to use $action once. No reward is granted if the ad is skipped or unavailable.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Not now')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Watch ad'))
                ]));
    if (choice != true || !mounted) return;
    setState(() => rewardBusy = true);
    final snapshot = board;
    bool earned = false;
    try {
      earned =
          await (widget.rewardGate?.call() ?? RouteRewards.instance.watch());
    } catch (_) {}
    if (!mounted) return;
    setState(() => rewardBusy = false);
    if (!earned) {
      notify('No reward earned. If no ad was available, try again later.');
      return;
    }
    if (!identical(snapshot, board) || menu) return;
    if (action == 'Undo') {
      undo();
    } else {
      await hint();
      if (hinted == null) notify(message);
    }
  }

  void resume() {
    setState(() => menu = false);
    if (board.won(level) || board.moves >= level.budget) showResult();
  }

  void home() {
    if (rewardBusy || motion != null) return;
    cancelHint();
    setState(() => menu = true);
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: menu,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) home();
      },
      child: Scaffold(
          body: RouteBackground(
              chapter: index ~/ 6,
              child: SafeArea(
                  child: Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Column(children: [
                            Expanded(
                                child: menu
                                    ? Column(children: [
                                        Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                20, 12, 12, 4),
                                            child: Row(children: [
                                              const Expanded(
                                                  child: RouteBrand()),
                                              IconButton(
                                                  tooltip: 'How to play',
                                                  onPressed: help,
                                                  icon: const Icon(Icons
                                                      .help_outline_rounded))
                                            ])),
                                        Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 20, vertical: 8),
                                            child: SizedBox(
                                                width: double.infinity,
                                                child: FilledButton.icon(
                                                    onPressed: resume,
                                                    icon: const Icon(Icons
                                                        .play_arrow_rounded),
                                                    label: Text(
                                                        'Continue · Level ${index + 1}')))),
                                        Wrap(
                                            alignment: WrapAlignment.center,
                                            children: [
                                              TextButton(
                                                  onPressed: () => launchUrl(
                                                      Uri.parse(
                                                          'https://classic-2048-game.pages.dev/privacy/'),
                                                      mode: LaunchMode
                                                          .externalApplication),
                                                  child: const Text('Privacy')),
                                              if (RouteAds
                                                  .instance.privacyRequired)
                                                TextButton(
                                                    onPressed: RouteAds.instance
                                                        .privacyChoices,
                                                    child: const Text(
                                                        'Ad privacy')),
                                              TextButton(
                                                  onPressed: () =>
                                                      showLicensePage(
                                                          context: context,
                                                          applicationName:
                                                              'Merge Routes'),
                                                  child: const Text('Licenses'))
                                            ]),
                                        Expanded(
                                            child: RoutePicker(
                                                current: index,
                                                unlocked: unlocked,
                                                showClose: false,
                                                onPick: (n) {
                                                  if (n == index) {
                                                    resume();
                                                  } else {
                                                    load(n);
                                                  }
                                                })),
                                      ])
                                    : Column(children: [
                                        Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                8, 8, 16, 4),
                                            child: SizedBox(
                                                height: 52,
                                                child: Row(children: [
                                                  IconButton(
                                                      tooltip: 'Main menu',
                                                      onPressed: rewardBusy ||
                                                              motion != null
                                                          ? null
                                                          : home,
                                                      icon: const Icon(
                                                          Icons.home_rounded)),
                                                  RouteStat(
                                                      title: 'LEVEL',
                                                      value: '${index + 1}'),
                                                  const SizedBox(width: 8),
                                                  RouteStat(
                                                      title: 'GOAL',
                                                      value: '${level.target}',
                                                      accent: routeMint),
                                                  const SizedBox(width: 8),
                                                  RouteStat(
                                                      title: 'MOVES',
                                                      value:
                                                          '${level.budget - board.moves}')
                                                ]))),
                                        Expanded(
                                            child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 16),
                                                child: LayoutBuilder(
                                                    builder: (c, space) {
                                                  final w = math.min(
                                                      space.maxWidth,
                                                      math.max(
                                                          0.0,
                                                          (space.maxHeight -
                                                                  2) /
                                                              1.2));
                                                  return Center(
                                                      child: SizedBox(
                                                          key: const Key(
                                                              'play-area'),
                                                          width: w,
                                                          child: RouteBoard(
                                                              level: level,
                                                              state: board,
                                                              onTap: tap,
                                                              selected:
                                                                  selected,
                                                              hinted: hinted,
                                                              motion: motion,
                                                              onMotionEnd:
                                                                  finishMotion)));
                                                }))),
                                        Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                16, 4, 16, 8),
                                            child: Row(children: [
                                              RouteAction(
                                                  title: 'Undo',
                                                  icon: Icons
                                                      .video_library_rounded,
                                                  onTap: history.isEmpty ||
                                                          rewardBusy ||
                                                          motion != null
                                                      ? null
                                                      : () => rewarded('Undo')),
                                              const SizedBox(width: 8),
                                              RouteAction(
                                                  title: 'Restart',
                                                  icon:
                                                      Icons.restart_alt_rounded,
                                                  onTap: rewardBusy ||
                                                          motion != null
                                                      ? null
                                                      : () => load(index)),
                                              const SizedBox(width: 8),
                                              RouteAction(
                                                  title: rewardBusy
                                                      ? 'Ad…'
                                                      : hintBusy
                                                          ? 'Thinking…'
                                                          : 'Hint',
                                                  icon: Icons
                                                      .ondemand_video_rounded,
                                                  primary: true,
                                                  busy: rewardBusy || hintBusy,
                                                  onTap: hinted != null ||
                                                          board.won(level) ||
                                                          board.moves >=
                                                              level.budget ||
                                                          rewardBusy ||
                                                          hintBusy ||
                                                          motion != null
                                                      ? null
                                                      : () => rewarded('Hint'))
                                            ])),
                                      ])),
                            RouteBanner(visible: !guideShowing && !rewardBusy),
                          ])))))));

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
            backgroundColor: const Color(0xfffff7dd),
            insetPadding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
                child: RouteResult(
                    won: board.won(level),
                    moves: board.moves,
                    budget: level.budget,
                    route: 'Level ${index + 1}',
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
                      home();
                    }))));
    resultShowing = false;
  }

  void chooseLevel() => home();

  void help() => showGuide();
}
