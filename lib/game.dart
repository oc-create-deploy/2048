import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'routes_model.dart';
import 'route_art.dart';
import 'route_guide.dart';
import 'route_hints.dart';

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
    if (saved is Map && index >= 1 && revision < campaignRevision) {
      message =
          'This route has been redesigned. Your unlocked levels are preserved.';
      save();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          (widget.progress?.get('onboardingRevision', defaultValue: 0)
                      as int? ??
                  0) <
              routeGuideRevision) {
        showGuide(firstLaunch: true);
      }
    });
  }

  void cancelHint() {
    hintRequest++;
    hintBusy = false;
  }

  Future<void> showGuide({bool firstLaunch = false}) async {
    if (guideShowing || !mounted) return;
    guideShowing = true;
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
      guideShowing = false;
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
      message = 'Tap a tile, then a clear cell in its row or column.';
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

  Widget label(String s, double size, {Color color = ice}) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(s,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: TextStyle(
              height: 1.0,
              fontFamily: 'RouteSerif',
              fontFamilyFallback: const ['serif'],
              fontSize: size,
              fontWeight: FontWeight.bold,
              color: color)));
  BoxDecoration frame({bool glow = false}) => BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff064054), Color(0xff001620)]),
      border:
          Border.all(color: glow ? aqua : const Color(0xff398caa), width: 1.5),
      boxShadow: glow
          ? [const BoxShadow(color: Color(0x8845fff0), blurRadius: 14)]
          : []);
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: LayoutBuilder(builder: (context, viewport) {
          final width = math.min(480.0, viewport.maxWidth);
          final boardWidth = math.min(
              width - 24,
              math.max(
                  260.0,
                  (viewport.maxHeight -
                          (viewport.maxHeight < 650 ? 282 : 262)) /
                      1.2));
          final gridWidth = boardWidth - 18;
          final gridHeight = ((gridWidth - 32) / 5) * 6 + 40;
          return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                  width: width,
                  child: SingleChildScrollView(
                    child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                        child: Column(children: [
                          SizedBox(
                              height: 46,
                              child: Stack(fit: StackFit.expand, children: [
                                ClipRect(
                                    child:
                                        CustomPaint(painter: _ForestPainter())),
                                Center(
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 38),
                                        child: label('MERGE ROUTES', 27))),
                                Align(
                                    alignment: Alignment.centerRight,
                                    child: IconButton(
                                        tooltip: 'How to play',
                                        onPressed: help,
                                        icon: const Icon(Icons.help_outline,
                                            size: 21, color: ice))),
                              ])),
                          const SizedBox(height: 6),
                          Row(children: [
                            Expanded(
                                child: InkWell(
                                    onTap: chooseLevel,
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                        height: 40,
                                        decoration: frame(),
                                        child: Center(
                                            child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                              Flexible(
                                                  child: label(
                                                      'Level ${index + 1}',
                                                      22)),
                                              const SizedBox(width: 5),
                                              const Icon(
                                                  Icons.keyboard_arrow_down,
                                                  size: 22,
                                                  color: ice)
                                            ]))))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Container(
                                    height: 40,
                                    decoration: frame(),
                                    child: Center(
                                        child: label(
                                            'Moves  ${level.budget - board.moves}',
                                            22)))),
                          ]),
                          const SizedBox(height: 10),
                          Container(
                              key: const Key('play-area'),
                              width: boardWidth,
                              padding: const EdgeInsets.all(8),
                              decoration: frame(),
                              child: SizedBox(
                                  height: gridHeight,
                                  child: LayoutBuilder(
                                      builder: (context, box) =>
                                          Stack(children: [
                                            GridView.builder(
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                padding: EdgeInsets.zero,
                                                itemCount: 30,
                                                gridDelegate:
                                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                                        crossAxisCount: 5,
                                                        crossAxisSpacing: 8,
                                                        mainAxisSpacing: 8),
                                                itemBuilder: (context, p) =>
                                                    cell(p)),
                                            if (selected != null &&
                                                hinted != null)
                                              IgnorePointer(
                                                  child: CustomPaint(
                                                      size: Size(box.maxWidth,
                                                          box.maxHeight),
                                                      painter: _ArrowPainter(
                                                          selected!, hinted!))),
                                          ])))),
                          const SizedBox(height: 6),
                          const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.ac_unit,
                                    size: 15, color: Color(0xffa9efff)),
                                Text(' ICE   ',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xffa9efff),
                                        fontWeight: FontWeight.bold)),
                                Icon(Icons.arrow_forward_rounded,
                                    size: 17, color: Color(0xffffdc85)),
                                Text(' ONE-WAY',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xffffdc85),
                                        fontWeight: FontWeight.bold)),
                              ]),
                          const SizedBox(height: 5),
                          Container(
                              width: double.infinity,
                              height: 34,
                              decoration: frame(),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Center(
                                  child: label(
                                      board.won(level)
                                          ? 'Route complete!'
                                          : 'Merge ${level.target}. Reach the exit.',
                                      20))),
                          const SizedBox(height: 5),
                          SizedBox(
                              height: 32,
                              child: Center(
                                  child: Text(message,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: ice,
                                          fontSize: 12,
                                          height: 1.2)))),
                          const SizedBox(height: 5),
                          Row(children: [
                            control(
                                'Undo',
                                Icons.undo,
                                history.isEmpty
                                    ? null
                                    : () {
                                        setState(() {
                                          cancelHint();
                                          board = history.removeLast();
                                          selected = null;
                                          hinted = null;
                                          message = 'Move undone.';
                                        });
                                        save();
                                      }),
                            const SizedBox(width: 12),
                            control(
                                'Restart', Icons.refresh, () => load(index)),
                            const SizedBox(width: 12),
                            control(
                                hintBusy ? 'Thinking…' : 'Hint',
                                Icons.lightbulb_outline,
                                board.won(level) || hintBusy ? null : hint),
                          ]),
                          if (board.won(level))
                            Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: FilledButton(
                                    onPressed: () =>
                                        index + 1 < routeLevels.length
                                            ? load(index + 1)
                                            : chooseLevel(),
                                    child: Text(index + 1 < routeLevels.length
                                        ? 'Next route'
                                        : 'Campaign complete · Choose a route'))),
                          if (!board.won(level) && board.moves >= level.budget)
                            Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: label(
                                    'Out of moves. Undo or restart.', 17)),
                        ])),
                  )));
        })),
      );
  Widget control(String title, IconData icon, VoidCallback? action) => Expanded(
      child: Semantics(
          button: true,
          label: title,
          child: Opacity(
              opacity: action == null ? 0.4 : 1.0,
              child: InkWell(
                  onTap: action,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                      height: 60,
                      decoration: frame(),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (title == 'Thinking…')
                              const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                            else
                              Icon(icon,
                                  size: 27,
                                  color: title == 'Hint'
                                      ? const Color(0xffffdf65)
                                      : ice),
                            label(title, 18)
                          ]))))));
  List<Color> _tileColors(int value) {
    final palettes = [
      [const Color(0xffd3f2ff), const Color(0xff75b6cd)],
      [const Color(0xffbbf7df), const Color(0xff64cbb1)],
      [const Color(0xffffe5aa), const Color(0xffe9b86c)],
      [const Color(0xffead4ff), const Color(0xffb6a0dd)],
      [const Color(0xffffcfcc), const Color(0xffe9a1a0)],
    ];
    return palettes[
        ((math.log(value) / math.ln2).round() - 1) % palettes.length];
  }

  Widget cell(int p) {
    final wall = level.walls.contains(p),
        gate = p == level.gate && !board.gateOpen(level),
        exit = p == level.exit,
        active = p == selected,
        isIce = level.ice.contains(p),
        direction = level.directions[p],
        destination = p == hinted,
        value = board.tiles[p];
    final legal = selected != null && board.move(level, selected!, p) != null;
    return Semantics(
        button: !wall,
        label: wall
            ? 'Stone wall'
            : gate
                ? 'Gate: create ${level.target}'
                : exit
                    ? 'Exit ${level.target}'
                    : value != null
                        ? 'Tile $value${isIce ? ' on ice' : direction != null ? ' on a one-way arrow' : ''}'
                        : level.ice.contains(p)
                            ? 'Ice: slide through; stop at a wall, edge, gate or merge'
                            : level.directions.containsKey(p)
                                ? 'One-way route'
                                : 'Empty cell',
        child: GestureDetector(
            key: Key('route-cell-$p'),
            onTap: () => tap(p),
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: wall
                            ? [const Color(0xff67777d), const Color(0xff273c43)]
                            : active || exit
                                ? [
                                    const Color(0xff096d79),
                                    const Color(0xff00343e)
                                  ]
                                : isIce
                                    ? iceTerrainColors
                                    : direction != null
                                        ? arrowTerrainColors
                                        : value != null
                                            ? _tileColors(value)
                                            : [
                                                const Color(0xff042b3c),
                                                const Color(0xff001b29)
                                              ]),
                    border: Border.all(
                        color: destination
                            ? const Color(0xffffdf65)
                            : active || exit
                                ? aqua
                                : isIce
                                    ? const Color(0xffb9f6ff)
                                    : direction != null
                                        ? const Color(0xffffdc85)
                                        : value != null
                                            ? ice
                                            : legal
                                                ? const Color(0xff3eb2ad)
                                                : const Color(0xff306680),
                        width:
                            destination || active || isIce || direction != null
                                ? 2.5
                                : 1),
                    boxShadow: active || exit || destination
                        ? [
                            const BoxShadow(
                                color: Color(0x9942fff0), blurRadius: 10)
                          ]
                        : []),
                child: Stack(fit: StackFit.expand, children: [
                  if (isIce || direction != null)
                    TerrainArtwork(
                        key: Key('terrain-$p'),
                        isIce: isIce,
                        direction: direction,
                        occupied: value != null),
                  wall
                      ? CustomPaint(painter: _StonePainter(p))
                      : gate
                          ? const Icon(Icons.lock,
                              color: Color(0xffffc456), size: 28)
                          : Center(
                              child: exit
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                          label('${level.target}', 27,
                                              color: aqua),
                                          label('EXIT', 11, color: aqua)
                                        ])
                                  : value != null
                                      ? Padding(
                                          padding: EdgeInsets.only(
                                              top: isIce ||
                                                      direction != null ||
                                                      destination ||
                                                      (active && hinted != null)
                                                  ? 9
                                                  : 0),
                                          child: label('$value', 30,
                                              color: active
                                                  ? ice
                                                  : const Color(0xff002a39)))
                                      : legal
                                          ? const Icon(Icons.circle,
                                              size: 7, color: Color(0xff3a8a94))
                                          : null),
                  if (destination || (active && hinted != null))
                    Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                            key: Key(destination
                                ? 'hint-destination'
                                : 'hint-source'),
                            width: 19,
                            height: 19,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                                color: const Color(0xffffdf65),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: const Color(0xff17313b))),
                            alignment: Alignment.center,
                            child: Text(destination ? '2' : '1',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xff17313b))))),
                ]))));
  }

  void chooseLevel() {
    showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xff002633),
        isScrollControlled: true,
        builder: (context) => SafeArea(
            child: SizedBox(
                height: MediaQuery.sizeOf(context).height * .72,
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(children: [
                      label('Choose your route', 25),
                      const SizedBox(height: 6),
                      Text(
                          '${unlocked + 1} / ${routeLevels.length} routes unlocked',
                          style: const TextStyle(color: ice)),
                      const SizedBox(height: 16),
                      Expanded(
                          child: GridView.builder(
                              itemCount: routeLevels.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 4,
                                      crossAxisSpacing: 10,
                                      mainAxisSpacing: 10,
                                      childAspectRatio: 1.25),
                              itemBuilder: (context, n) => OutlinedButton(
                                  onPressed: n <= unlocked
                                      ? () {
                                          Navigator.pop(context);
                                          load(n);
                                        }
                                      : null,
                                  child: n <= unlocked
                                      ? Text('${n + 1}')
                                      : const Icon(Icons.lock_outline,
                                          size: 19)))),
                    ])))));
  }

  void help() => showGuide();
}

class _ForestPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    for (var layer = 0; layer < 3; layer++) {
      final p = Path()..moveTo(0, s.height);
      for (var x = 0.0; x <= s.width; x += s.width / 12) {
        p.lineTo(x, 25 + layer * 16 + math.sin(x * .037 + layer * 2) * 17);
      }
      p.lineTo(s.width, s.height);
      p.close();
      c.drawPath(
          p,
          Paint()
            ..color = [
              const Color(0xff07506c),
              const Color(0xff023449),
              const Color(0xff002635)
            ][layer]);
    }
    final tree = Paint()..color = const Color(0xff001821);
    for (final x in [8.0, 25.0, 43.0, s.width - 12, s.width - 32]) {
      for (var j = 0; j < 3; j++) {
        final y = 35.0 + j * 13;
        c.drawPath(
            Path()
              ..moveTo(x, y)
              ..lineTo(x - 12 - j * 2, y + 25)
              ..lineTo(x + 12 + j * 2, y + 25)
              ..close(),
            tree);
      }
    }
    final route = Path()
      ..moveTo(40, 96)
      ..lineTo(85, 102)
      ..lineTo(126, 88)
      ..lineTo(173, 96)
      ..lineTo(220, 86)
      ..lineTo(s.width - 40, 97);
    c.drawPath(
        route,
        Paint()
          ..color = aqua
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StonePainter extends CustomPainter {
  final int seed;
  _StonePainter(this.seed);
  @override
  void paint(Canvas c, Size s) {
    final paint = Paint()
      ..color = const Color(0xff26363b)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var row = 0; row < 3; row++) {
      final y = s.height * row / 3;
      c.drawLine(Offset(0, y), Offset(s.width, y + 3), paint);
      final x = s.width * (row.isEven ? 0.38 : 0.66);
      c.drawLine(Offset(x, y), Offset(x - 3, y + s.height / 3), paint);
    }
    final moss = Paint()..color = const Color(0xff5c8062);
    c.drawOval(Rect.fromLTWH(s.width * .15, s.height * .7, 9, 4), moss);
    c.drawOval(Rect.fromLTWH(s.width * .7, s.height * .28, 6, 3), moss);
  }

  @override
  bool shouldRepaint(covariant _StonePainter oldDelegate) =>
      seed != oldDelegate.seed;
}

class _ArrowPainter extends CustomPainter {
  final int from, to;
  _ArrowPainter(this.from, this.to);
  @override
  void paint(Canvas c, Size s) {
    final cell = (s.width - 32) / 5;
    Offset center(int p) => Offset(
        (p % 5) * (cell + 8) + cell / 2, (p ~/ 5) * (cell + 8) + cell / 2);
    final a = center(from), b = center(to), v = b - a, unit = v / v.distance;
    final end = b - unit * 10, start = a + unit * cell * .35;
    final paint = Paint()
      ..color = const Color(0xffffef9c)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    c.drawLine(start, end, paint);
    final normal = Offset(-unit.dy, unit.dx);
    c.drawLine(end, end - unit * 12 + normal * 8, paint);
    c.drawLine(end, end - unit * 12 - normal * 8, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter old) =>
      old.from != from || old.to != to;
}
