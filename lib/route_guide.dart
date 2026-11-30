import 'package:flutter/material.dart';
import 'route_art.dart';

const routeGuideRevision = 1;

class RouteGuide extends StatefulWidget {
  final bool firstLaunch;
  const RouteGuide({super.key, this.firstLaunch = false});
  @override
  State<RouteGuide> createState() => _RouteGuideState();
}

class _RouteGuideState extends State<RouteGuide> {
  final controller = PageController();
  int page = 0;
  static const titles = [
    'Tap. Slide. Merge.',
    'Make the goal, then exit.',
    'Blue ice keeps you sliding.',
    'Gold arrows show your way out.',
    'Plan ahead. Help is here.'
  ];
  static const bodies = [
    'Tap a tile, then a destination in the same row or column. Equal numbers merge; every slide costs one move. No diagonals, jumping over tiles, or new spawns.',
    'Match the goal shown below the board to unlock gates. Only a tile already equal to that number can enter the exit. Stone walls block every tile.',
    'Blue snowflake cells are ice. Slide straight through empty ice. Stop at a wall, board edge, locked gate, or by merging. At a boundary, turn on your next move.',
    'Enter gold arrows from any side. Leave only in the arrow direction; a slide crossing the cell must follow it too. The gold badge stays visible under a tile.',
    'Hint marks the start as 1 and destination as 2; you make the move. Finish within the move budget. Undo is free, Restart resets this puzzle. Reopen this guide with ?.',
  ];
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void finish() => Navigator.of(context).pop(true);
  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !widget.firstLaunch,
      child: Dialog.fullscreen(
          backgroundColor: const Color(0xff001923),
          child: SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(children: [
                        Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 12, 4),
                            child: Row(children: [
                              Expanded(
                                  child: Text(
                                      widget.firstLaunch
                                          ? 'WELCOME TO MERGE ROUTES'
                                          : 'HOW TO PLAY',
                                      style: const TextStyle(
                                          color: Color(0xff78ffe8),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          letterSpacing: 1))),
                              TextButton(
                                  onPressed: finish,
                                  child: Text(widget.firstLaunch
                                      ? 'Skip guide'
                                      : 'Close')),
                            ])),
                        Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                            child: Row(children: [
                              for (var i = 0; i < 5; i++)
                                Expanded(
                                    child: Container(
                                        margin: const EdgeInsets.only(right: 5),
                                        height: 4,
                                        decoration: BoxDecoration(
                                            color: i == page
                                                ? const Color(0xff78ffe8)
                                                : const Color(0xff214858),
                                            borderRadius:
                                                BorderRadius.circular(4)))),
                              const SizedBox(width: 8),
                              Text('${page + 1} / 5',
                                  style: const TextStyle(
                                      color: Color(0xffc9eff9))),
                            ])),
                        Expanded(
                            child: PageView.builder(
                                controller: controller,
                                itemCount: 5,
                                onPageChanged: (n) => setState(() => page = n),
                                itemBuilder: (context, n) =>
                                    LayoutBuilder(builder: (context, box) {
                                      final compact = box.maxHeight < 500;
                                      return SingleChildScrollView(
                                          key: Key('guide-page-$n'),
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 8, 20, 12),
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(titles[n],
                                                    style: TextStyle(
                                                        fontFamily:
                                                            'RouteSerif',
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize:
                                                            compact ? 22 : 26,
                                                        color: const Color(
                                                            0xffe6fbff))),
                                                SizedBox(
                                                    height: compact ? 12 : 20),
                                                SizedBox(
                                                    height: compact
                                                        ? 120
                                                        : (box.maxWidth - 40) /
                                                            1.65,
                                                    child: Center(
                                                        child:
                                                            GuideDiagram(n))),
                                                SizedBox(
                                                    height: compact ? 12 : 20),
                                                Text(bodies[n],
                                                    style: TextStyle(
                                                        fontSize:
                                                            compact ? 14 : 16,
                                                        height: 1.35,
                                                        color: const Color(
                                                            0xffd3e9f0))),
                                              ]));
                                    }))),
                        Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                            child: Row(children: [
                              if (page > 0)
                                OutlinedButton(
                                    onPressed: () => controller.previousPage(
                                        duration:
                                            const Duration(milliseconds: 220),
                                        curve: Curves.easeOut),
                                    child: const Text('Back')),
                              if (page > 0) const SizedBox(width: 12),
                              Expanded(
                                  child: FilledButton(
                                      style: FilledButton.styleFrom(
                                          minimumSize: const Size(0, 52)),
                                      onPressed: page == 4
                                          ? finish
                                          : () => controller.nextPage(
                                              duration: const Duration(
                                                  milliseconds: 220),
                                              curve: Curves.easeOut),
                                      child: Text(page == 4
                                          ? (widget.firstLaunch
                                              ? 'Start playing'
                                              : 'Back to game')
                                          : 'Next'))),
                            ])),
                      ]))))));
}
