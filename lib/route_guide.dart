import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'routes_model.dart';
import 'route_motion.dart';
import 'route_board.dart';
import 'route_widgets.dart';

const routeGuideRevision = 2;
const _lessons = [
  RouteLevel([5, 6, 7, 8, 9, 14], {5: 8, 8: 8}, 99, 9, 16),
  RouteLevel([5, 6, 7, 8, 9, 14], {5: 16}, 99, null, 16, {6, 7, 8, 9}),
  RouteLevel([5, 6, 7, 8, 9, 12, 14], {12: 16}, 99, null, 16, {}, {7: 1}),
  RouteLevel([5, 6, 7, 8, 9, 14], {5: 8, 8: 8}, 99, 9, 16),
];

class RouteGuide extends StatefulWidget {
  final bool firstLaunch;
  const RouteGuide({super.key, this.firstLaunch = false});
  @override
  State<RouteGuide> createState() => _RouteGuideState();
}

class _RouteGuideState extends State<RouteGuide> {
  final controller = PageController();
  int page = 0;
  final motions = <RouteMotion?>[null, null, null, null];
  final boards = [for (final l in _lessons) RouteState(Map.of(l.tiles), 0)];
  final selected = <int?>[null, null, null, null],
      hinted = <int?>[null, null, null, null];
  final histories = [for (var n = 0; n < 4; n++) <RouteState>[]];
  final errors = <String?>[null, null, null, null];
  static const intros = [
    'Tap an 8, then the other 8 to make 16. Guide 16 through the gate to EXIT.',
    'Slide across blue ice to its edge, then turn toward EXIT.',
    'Enter arrows from any side; leave only in their direction.',
    'Watch an ad for one Hint or Undo in the game. Practice here is free; Restart is always free.',
  ];
  void tap(int p) {
    final n = page, l = _lessons[n], b = boards[n];
    if (b.won(l) || motions[n] != null) return;
    if (hinted[n] != null && selected[n] == p) return;
    final next = selected[n] == null ? null : b.move(l, selected[n]!, p);
    setState(() {
      errors[n] = null;
      if (next != null) {
        histories[n].add(b);
        boards[n] = next;
        if (!MediaQuery.disableAnimationsOf(context)) {
          motions[n] = RouteMotion(l, b, next, selected[n]!, p);
        }
        selected[n] = null;
        hinted[n] = null;
      } else if (b.tiles.containsKey(p)) {
        selected[n] = p;
        hinted[n] = null;
      } else {
        selected[n] = null;
        hinted[n] = null;
        errors[n] = n == 1
            ? 'Keep gliding to the blue cell at the far right.'
            : n == 2
                ? 'Enter the arrow, then follow it to the right.'
                : 'Use a clear row or column. Matching numbers merge.';
      }
    });
  }

  String coach(int n) {
    if (motions[n] != null) {
      return motions[n]!.icy
          ? 'Gliding across the ice…'
          : 'Watch the blocks move…';
    }
    final b = boards[n];
    if (b.won(_lessons[n])) return 'Route clear. That’s the idea!';
    if (errors[n] != null) return errors[n]!;
    if (n == 0 || n == 3) {
      if (b.tiles.length > 1) {
        return selected[n] == null
            ? 'Tap an 8 to select it.'
            : 'Now tap the other 8. Watch them merge.';
      }
      if (b.tiles.keys.single == 9) {
        return 'One turn left: guide 16 down into EXIT.';
      }
      return 'Goal made! Slide 16 through the open gate.';
    }
    if (n == 1) {
      return b.tiles.keys.single == 9
          ? 'The edge stops you. Now turn down into EXIT.'
          : 'Tap 16, then the frozen cell at the far right.';
    }
    final p = b.tiles.keys.single;
    return p == 12
        ? 'Tap 16, then enter the arrow above it.'
        : p == 7
            ? 'Follow the arrow: slide right to the end.'
            : 'Now turn down into EXIT.';
  }

  void demoHint() {
    final n = page, l = _lessons[n], path = solveRoute(l, boards[n]);
    if (path == null || path.isEmpty) return;
    setState(() {
      selected[n] = path.first.$1;
      hinted[n] = path.first.$2;
      errors[n] = 'Move the marked block 1 to cell 2.';
    });
  }

  void reset(int n) => setState(() {
        motions[n] = null;
        boards[n] = RouteState(Map.of(_lessons[n].tiles), 0);
        selected[n] = null;
        hinted[n] = null;
        histories[n].clear();
        errors[n] = null;
      });
  void finish() => Navigator.of(context).pop(true);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !widget.firstLaunch,
      child: Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: routeInk, width: 3)),
          backgroundColor: const Color(0xffe3f6ff),
          child: RouteBackground(
              child: SafeArea(
                  child: Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(children: [
                            Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(18, 4, 10, 4),
                                child: Row(children: [
                                  const Spacer(),
                                  TextButton(
                                      onPressed: finish,
                                      child: Text(widget.firstLaunch
                                          ? 'Skip'
                                          : 'Close'))
                                ])),
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(children: [
                                  for (var n = 0; n < 4; n++)
                                    Expanded(
                                        child: InkWell(
                                            onTap: () => controller.animateToPage(n,
                                                duration: const Duration(
                                                    milliseconds: 220),
                                                curve: Curves.easeOut),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Container(
                                                margin: const EdgeInsets.symmetric(
                                                    horizontal: 3),
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 9),
                                                decoration: BoxDecoration(
                                                    color: page == n
                                                        ? routeMint.withValues(
                                                            alpha: .12)
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    border: Border.all(
                                                        color: page == n
                                                            ? routeMint.withValues(
                                                                alpha: .45)
                                                            : const Color(0xff3d5479))),
                                                child: Column(children: [
                                                  Icon(
                                                      const [
                                                        Icons
                                                            .merge_type_rounded,
                                                        Icons
                                                            .view_in_ar_rounded,
                                                        Icons
                                                            .turn_right_rounded,
                                                        Icons
                                                            .lightbulb_outline_rounded
                                                      ][n],
                                                      size: 19,
                                                      color: page == n
                                                          ? routeMint
                                                          : routeMuted),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                      const [
                                                        'MERGE',
                                                        'ICE',
                                                        'ARROWS',
                                                        'TOOLS'
                                                      ][n],
                                                      style: TextStyle(
                                                          fontSize: 8,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          letterSpacing: .8,
                                                          color: page == n
                                                              ? routeMint
                                                              : routeMuted))
                                                ])))),
                                ])),
                            Expanded(
                                child: PageView.builder(
                                    controller: controller,
                                    itemCount: 4,
                                    onPageChanged: (n) =>
                                        setState(() => page = n),
                                    itemBuilder: (context, n) => LayoutBuilder(
                                        builder: (context, box) => FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.topCenter,
                                            child: SizedBox(
                                                width: box.maxWidth - 32,
                                                child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(intros[n],
                                                          style: const TextStyle(
                                                              fontSize: 13,
                                                              height: 1.45,
                                                              color:
                                                                  routeMuted)),
                                                      const SizedBox(
                                                          height: 17),
                                                      Semantics(
                                                          image: true,
                                                          label:
                                                              'Playable ${const [
                                                            'merge and gate',
                                                            'ice',
                                                            'one-way arrow',
                                                            'Hint and Undo'
                                                          ][n]} lesson',
                                                          child: TapRegion(
                                                              onTapOutside:
                                                                  (_) {
                                                                if (mounted &&
                                                                    selected[
                                                                            n] !=
                                                                        null) {
                                                                  setState(() {
                                                                    selected[
                                                                            n] =
                                                                        null;
                                                                    hinted[n] =
                                                                        null;
                                                                  });
                                                                }
                                                              },
                                                              child: RouteBoard(
                                                                  key: Key(
                                                                      'guide-image-$n'),
                                                                  keyPrefix:
                                                                      'lesson-$n',
                                                                  rows: 3,
                                                                  level:
                                                                      _lessons[
                                                                          n],
                                                                  state:
                                                                      boards[n],
                                                                  motion:
                                                                      motions[
                                                                          n],
                                                                  onMotionEnd:
                                                                      () {
                                                                    if (mounted) {
                                                                      setState(() =>
                                                                          motions[n] =
                                                                              null);
                                                                    }
                                                                  },
                                                                  selected:
                                                                      selected[
                                                                          n],
                                                                  hinted:
                                                                      hinted[n],
                                                                  onTap: (p) {
                                                                    if (page ==
                                                                        n) {
                                                                      tap(p);
                                                                    }
                                                                  }))),
                                                      const SizedBox(
                                                          height: 12),
                                                      Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(12),
                                                          decoration: routeCard(
                                                              accent: boards[n].won(
                                                                      _lessons[
                                                                          n])
                                                                  ? routeMint
                                                                  : null),
                                                          child: Row(children: [
                                                            Icon(
                                                                boards[n].won(
                                                                        _lessons[
                                                                            n])
                                                                    ? Icons
                                                                        .check_circle_outline_rounded
                                                                    : Icons
                                                                        .touch_app_outlined,
                                                                color:
                                                                    routeMint,
                                                                size: 20),
                                                            const SizedBox(
                                                                width: 10),
                                                            Expanded(
                                                                child: Text(
                                                                    coach(n),
                                                                    style: const TextStyle(
                                                                        fontSize:
                                                                            12,
                                                                        height:
                                                                            1.35,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w600,
                                                                        color:
                                                                            routeInk))),
                                                          ])),
                                                      const SizedBox(
                                                          height: 10),
                                                      Wrap(
                                                          spacing: 8,
                                                          alignment:
                                                              WrapAlignment.end,
                                                          crossAxisAlignment:
                                                              WrapCrossAlignment
                                                                  .center,
                                                          children: [
                                                            if (n == 3)
                                                              OutlinedButton.icon(
                                                                  onPressed:
                                                                      demoHint,
                                                                  icon: const Icon(
                                                                      Icons
                                                                          .lightbulb_outline_rounded,
                                                                      size: 16),
                                                                  label: const Text(
                                                                      'Try Hint')),
                                                            if (n == 3)
                                                              const SizedBox(
                                                                  width: 8),
                                                            if (n == 3)
                                                              TextButton(
                                                                  onPressed: histories[
                                                                              n]
                                                                          .isEmpty
                                                                      ? null
                                                                      : () =>
                                                                          setState(
                                                                              () {
                                                                            boards[n] =
                                                                                histories[n].removeLast();
                                                                            selected[n] =
                                                                                null;
                                                                            hinted[n] =
                                                                                null;
                                                                            errors[n] =
                                                                                null;
                                                                          }),
                                                                  child: const Text(
                                                                      'Undo')),
                                                            TextButton.icon(
                                                                onPressed: () =>
                                                                    reset(n),
                                                                icon: const Icon(
                                                                    Icons
                                                                        .restart_alt_rounded,
                                                                    size: 16),
                                                                label: const Text(
                                                                    'Reset')),
                                                          ]),
                                                      Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(top: 4),
                                                          child: Text(
                                                              n == 0
                                                                  ? 'One move per slide. No diagonals, jumping, or random spawns.'
                                                                  : n == 1
                                                                      ? 'Ice stops at walls, board edges, locked gates, or an equal-tile merge.'
                                                                      : n == 2
                                                                          ? 'You can enter from any side. Leaving and passing through must follow the arrow.'
                                                                          : 'Hint: tap 1, then 2. Undo reverses one move.',
                                                              style: const TextStyle(
                                                                  fontSize: 11,
                                                                  height: 1.45,
                                                                  color:
                                                                      routeMuted))),
                                                    ])))))),
                            Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 6, 20, 8),
                                child: Row(children: [
                                  if (page > 0)
                                    TextButton(
                                        onPressed: () =>
                                            controller.previousPage(
                                                duration: const Duration(
                                                    milliseconds: 220),
                                                curve: Curves.easeOut),
                                        child: const Text('Back')),
                                  if (page > 0) const SizedBox(width: 12),
                                  Expanded(
                                      child: FilledButton(
                                          onPressed: page == 3
                                              ? finish
                                              : () => controller.nextPage(
                                                  duration: const Duration(
                                                      milliseconds: 220),
                                                  curve: Curves.easeOut),
                                          style: FilledButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xffffd26e),
                                              foregroundColor:
                                                  const Color(0xff34415c),
                                              minimumSize: const Size(0, 48)),
                                          child: Text(page == 3
                                              ? (widget.firstLaunch
                                                  ? 'Start playing'
                                                  : 'Back to game')
                                              : 'Next lesson'))),
                                ])),
                            Align(
                                alignment: Alignment.bottomRight,
                                child: TextButton(
                                    style: TextButton.styleFrom(
                                        textStyle: const TextStyle(
                                            fontSize: 7, fontFamily: 'Fredoka'),
                                        minimumSize: const Size(48, 32),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12)),
                                    onPressed: () => launchUrl(
                                        Uri.parse(
                                            'https://classic-2048-game.pages.dev/privacy/'),
                                        mode: LaunchMode.externalApplication),
                                    child: const Text('Privacy'))),
                          ])))))));
}
