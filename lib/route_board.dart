import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'routes_model.dart';
import 'route_art.dart';

const routeInk = Color(0xff253c60),
    routeMuted = Color(0xff50688b),
    routeMint = Color(0xff247ca6);
List<Color> tileColors(int value) => const [
      [Color(0xffbded9c), Color(0xff8ed87b)],
      [Color(0xff95e2ff), Color(0xff61c5ee)],
      [Color(0xffffe69a), Color(0xffffc55b)],
      [Color(0xffd5b6ff), Color(0xffb58bea)],
      [Color(0xffffb7a9), Color(0xfff58e87)],
    ][((math.log(value) / math.ln2).round() - 1) % 5];

class RouteBoard extends StatelessWidget {
  final RouteLevel level;
  final RouteState state;
  final int? selected, hinted;
  final ValueChanged<int> onTap;
  final int rows;
  final String keyPrefix;
  const RouteBoard(
      {super.key,
      required this.level,
      required this.state,
      required this.onTap,
      this.selected,
      this.hinted,
      this.rows = 6,
      this.keyPrefix = 'route-cell'});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final gap = rows < 6 ? 5.0 : 7.0,
            cell = (box.maxWidth - 18 - gap * 4) / 5;
        final height = cell * rows + gap * (rows - 1);
        return Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xfff6e5be), Color(0xffedd09a)]),
                border: Border.all(color: const Color(0xff344d73)),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x44000000),
                      blurRadius: 22,
                      offset: Offset(0, 10))
                ]),
            child: SizedBox(
                height: height,
                child: Stack(children: [
                  GridView.builder(
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: rows * 5,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: gap,
                          mainAxisSpacing: gap),
                      itemBuilder: (context, p) => RouteCell(
                          key: Key('$keyPrefix-$p'),
                          position: p,
                          level: level,
                          state: state,
                          selected: selected == p,
                          hintSource: selected == p && hinted != null,
                          hintTarget: hinted == p,
                          legal: selected != null &&
                              state.move(level, selected!, p) != null,
                          onTap: () => onTap(p))),
                  if (selected != null && hinted != null)
                    Positioned.fill(
                        child: IgnorePointer(
                            child: CustomPaint(
                                painter:
                                    RouteConnector(selected!, hinted!, gap)))),
                ])));
      });
}

class RouteCell extends StatelessWidget {
  final int position;
  final RouteLevel level;
  final RouteState state;
  final bool selected, hintSource, hintTarget, legal;
  final VoidCallback onTap;
  const RouteCell(
      {super.key,
      required this.position,
      required this.level,
      required this.state,
      required this.onTap,
      this.selected = false,
      this.hintSource = false,
      this.hintTarget = false,
      this.legal = false});
  @override
  Widget build(BuildContext context) {
    final p = position,
        wall = level.walls.contains(p),
        frost = level.ice.contains(p),
        direction = level.directions[p];
    final gate = p == level.gate,
        locked = gate && !state.gateOpen(level),
        exit = p == level.exit,
        value = state.tiles[p];
    final terrain = frost || direction != null;
    final colors = wall
        ? const [Color(0xffa6bed0), Color(0xff8faabb)]
        : selected || exit
            ? const [Color(0xffc8f09b), Color(0xffa6d977)]
            : frost
                ? iceTerrainColors
                : direction != null
                    ? arrowTerrainColors
                    : value != null
                        ? tileColors(value)
                        : const [Color(0xfffff7df), Color(0xfff2e3bd)];
    final border = hintTarget
        ? const Color(0xffffe6a2)
        : selected || exit
            ? routeMint
            : frost
                ? const Color(0xffa7ddec)
                : direction != null
                    ? const Color(0xffe8c383)
                    : value != null
                        ? const Color(0xff344d73)
                        : const Color(0xffa59c88);
    final description = wall
        ? 'Stone wall'
        : exit
            ? 'Exit ${level.target}'
            : locked
                ? 'Locked gate'
                : '${value != null ? 'Tile $value' : 'Empty cell'}${frost ? ', ice' : ''}${direction != null ? ', leave ${const {
                    1: 'right',
                    -1: 'left',
                    5: 'down',
                    -5: 'up'
                  }[direction]}' : ''}';
    return Semantics(
        button: !wall,
        label:
            '${hintSource ? 'Hint start 1, ' : hintTarget ? 'Hint destination 2, ' : ''}$description',
        child: GestureDetector(
            onTap: wall ? null : onTap,
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: colors),
                    border: Border.all(
                        color: border,
                        width: selected || exit || hintTarget ? 3 : 2),
                    boxShadow: selected || hintTarget
                        ? const [
                            BoxShadow(color: Color(0x337fe4c4), blurRadius: 10)
                          ]
                        : []),
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(fit: StackFit.expand, children: [
                      if (wall) CustomPaint(painter: RockPainter(p)),
                      if (terrain)
                        TerrainArtwork(
                            key: Key('terrain-$p'),
                            isIce: frost,
                            direction: direction,
                            occupied: value != null),
                      if (!wall)
                        Center(
                            child: locked
                                ? const Icon(Icons.lock_outline_rounded,
                                    color: Color(0xff9a622c), size: 25)
                                : exit
                                    ? FittedBox(
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment
                                                .center,
                                            children: [
                                            FittedBox(
                                                child: Text('${level.target}',
                                                    style: const TextStyle(
                                                        color: routeMint,
                                                        fontSize: 23,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        letterSpacing: -.6))),
                                            const Text('EXIT',
                                                style: TextStyle(
                                                    fontSize: 8,
                                                    color: routeMint,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 1.5)),
                                          ]))
                                    : value != null
                                        ? Padding(
                                            padding: EdgeInsets.fromLTRB(
                                                3,
                                                terrain ||
                                                        hintSource ||
                                                        hintTarget
                                                    ? 10
                                                    : 0,
                                                3,
                                                0),
                                            child: FittedBox(
                                                child: Text('$value',
                                                    style: TextStyle(
                                                        color: selected
                                                            ? routeInk
                                                            : const Color(
                                                                0xff263957),
                                                        fontSize: 30,
                                                        fontWeight: FontWeight
                                                            .w800,
                                                        letterSpacing: -.8))))
                                        : gate
                                            ? const Icon(
                                                Icons.lock_open_rounded,
                                                size: 18,
                                                color: Color(0xff5b7484))
                                            : legal
                                                ? Container(
                                                    width: 5,
                                                    height: 5,
                                                    decoration:
                                                        const BoxDecoration(
                                                            color: routeMint,
                                                            shape: BoxShape
                                                                .circle))
                                                : null),
                      if (hintSource || hintTarget)
                        Align(
                            alignment: Alignment.topLeft,
                            child: Container(
                                key: Key(hintSource
                                    ? 'hint-source'
                                    : 'hint-destination'),
                                margin: const EdgeInsets.all(2),
                                width: 18,
                                height: 18,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    color: const Color(0xffffe5a0),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: const Color(0xff233f40))),
                                child: Text(hintSource ? '1' : '2',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xff233f40))))),
                    ])))));
  }
}

class RockPainter extends CustomPainter {
  final int seed;
  RockPainter(this.seed);
  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(3, 4, s.width - 6, s.height - 8),
        Radius.circular(s.width * .22));
    c.drawRRect(
        r.shift(const Offset(0, 2)), Paint()..color = const Color(0xff617f98));
    c.drawRRect(r, Paint()..color = const Color(0xffa7c0d4));
    c.drawRRect(
        r,
        Paint()
          ..color = const Color(0xff344d73)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    c.drawLine(
        Offset(s.width * .23, 9),
        Offset(s.width * .56, 9),
        Paint()
          ..color = const Color(0xffd8e6ee)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round);
    c.drawCircle(Offset(s.width * .7, s.height * .7), 2,
        Paint()..color = const Color(0xff7696ad));
  }

  @override
  bool shouldRepaint(RockPainter old) => false;
}

class RouteConnector extends CustomPainter {
  final int from, to;
  final double gap;
  RouteConnector(this.from, this.to, this.gap);
  @override
  void paint(Canvas c, Size s) {
    final cell = (s.width - gap * 4) / 5;
    Offset center(int p) => Offset(
        p % 5 * (cell + gap) + cell / 2, p ~/ 5 * (cell + gap) + cell / 2);
    final a = center(from),
        b = center(to),
        v = b - a,
        u = v / v.distance,
        n = Offset(-u.dy, u.dx),
        end = b - u * 8,
        start = a + u * cell * .3;
    c.drawLine(
        start,
        end,
        Paint()
          ..color = const Color(0xbb142e35)
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round);
    final paint = Paint()
      ..color = const Color(0xffffe4a1)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    c.drawLine(start, end, paint);
    c.drawLine(end, end - u * 10 + n * 6, paint);
    c.drawLine(end, end - u * 10 - n * 6, paint);
  }

  @override
  bool shouldRepaint(RouteConnector old) =>
      old.from != from || old.to != to || old.gap != gap;
}
