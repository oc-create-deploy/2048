import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'routes_model.dart';
import 'route_art.dart';
import 'route_motion.dart';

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

class RouteBoard extends StatefulWidget {
  final RouteLevel level;
  final RouteState state;
  final int? selected, hinted;
  final ValueChanged<int> onTap;
  final int rows;
  final String keyPrefix;
  final RouteMotion? motion;
  final VoidCallback? onMotionEnd;
  const RouteBoard(
      {super.key,
      required this.level,
      required this.state,
      required this.onTap,
      this.selected,
      this.hinted,
      this.rows = 6,
      this.keyPrefix = 'route-cell',
      this.motion,
      this.onMotionEnd});
  @override
  State<RouteBoard> createState() => _RouteBoardState();
}

class _RouteBoardState extends State<RouteBoard> with TickerProviderStateMixin {
  late final AnimationController slide = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 360))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && widget.motion != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onMotionEnd?.call();
        });
      }
    });
  late final AnimationController frost =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      frost.stop();
    } else if (!frost.isAnimating) {
      frost.repeat();
    }
  }

  @override
  void didUpdateWidget(RouteBoard old) {
    super.didUpdateWidget(old);
    if (widget.motion != null && !identical(widget.motion, old.motion)) {
      slide.duration = Duration(
          milliseconds: widget.motion!.icy
              ? 720
              : widget.motion!.merged
                  ? 440
                  : 340);
      slide.forward(from: 0);
    }
  }

  @override
  void dispose() {
    slide.dispose();
    frost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final gap = widget.rows < 6 ? 5.0 : 7.0,
            cell = (box.maxWidth - 18 - gap * 4) / 5;
        final height = cell * widget.rows + gap * (widget.rows - 1);
        Offset center(int p) => Offset((p % 5) * (cell + gap) + cell / 2,
            (p ~/ 5) * (cell + gap) + cell / 2);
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
                child: AnimatedBuilder(
                    animation: slide,
                    builder: (context, _) {
                      final m = widget.motion, p = slide.value;
                      final tiles = Map<int, int>.of(widget.state.tiles);
                      if (m != null) {
                        tiles.remove(m.to);
                        if (m.merged && p < .75) {
                          tiles[m.to] = m.before.tiles[m.to]!;
                        }
                      }
                      final view = RouteState(tiles, widget.state.moves);
                      final t = m != null && m.icy
                          ? Curves.easeOutCubic.transform(p)
                          : Curves.easeInOutCubic.transform(p);
                      final position = m == null
                          ? Offset.zero
                          : Offset.lerp(center(m.from), center(m.to), t)!;
                      return Stack(children: [
                        GridView.builder(
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: widget.rows * 5,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 5,
                                    crossAxisSpacing: gap,
                                    mainAxisSpacing: gap),
                            itemBuilder: (c, i) => RouteCell(
                                key: Key('${widget.keyPrefix}-$i'),
                                position: i,
                                iceClock:
                                    MediaQuery.disableAnimationsOf(context)
                                        ? null
                                        : frost,
                                level: widget.level,
                                state: view,
                                selected: widget.selected == i,
                                hintSource: widget.selected == i &&
                                    widget.hinted != null,
                                hintTarget: widget.hinted == i,
                                legal: widget.selected != null &&
                                    widget.state.move(widget.level,
                                            widget.selected!, i) !=
                                        null,
                                onTap: () => widget.onTap(i))),
                        Positioned.fill(
                            child: IgnorePointer(
                                child: CustomPaint(
                                    painter: _IceSheen(
                                        widget.level, cell, gap, frost),
                                    isComplex: true))),
                        if (widget.selected != null && widget.hinted != null)
                          Positioned.fill(
                              child: IgnorePointer(
                                  child: CustomPaint(
                                      painter: RouteConnector(widget.selected!,
                                          widget.hinted!, gap)))),
                        if (m != null && m.icy)
                          Positioned.fill(
                              child: IgnorePointer(
                                  child: CustomPaint(
                                      painter: _GlideTrail(
                                          center(m.from), position, cell)))),
                        if (m != null)
                          Positioned(
                              key: const Key('moving-tile'),
                              left: position.dx - cell / 2,
                              top: position.dy - cell / 2,
                              width: cell,
                              height: cell,
                              child: IgnorePointer(
                                  child: Transform.scale(
                                      scale: m.merged && p > .7
                                          ? 1 +
                                              math.sin(((p - .7) / .3).clamp(0.0, 1.0) * math.pi) *
                                                  .16
                                          : 1,
                                      child: Container(
                                          decoration: BoxDecoration(
                                              gradient: LinearGradient(colors: tileColors(m.merged && p > .8 ? m.after.tiles[m.to]! : m.value)),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: routeInk, width: 2),
                                              boxShadow: const [
                                                BoxShadow(
                                                    color: Color(0x55344d73),
                                                    offset: Offset(0, 3),
                                                    blurRadius: 3)
                                              ]),
                                          child: Center(
                                              child: Padding(
                                                  padding: const EdgeInsets.all(4),
                                                  child: FittedBox(child: Text('${m.merged && p > .8 ? m.after.tiles[m.to] : m.value}', style: const TextStyle(fontSize: 30, color: routeInk, fontWeight: FontWeight.w800))))))))),
                        if (m != null && m.merged && p > .7)
                          Positioned.fill(
                              child: IgnorePointer(
                                  child: CustomPaint(
                                      painter: _MergeBurst(center(m.to), cell,
                                          ((p - .7) / .3).clamp(0.0, 1.0))))),
                        if (m != null &&
                            m.unlocked &&
                            m.level.gate != null &&
                            p > .7)
                          Positioned.fill(
                              child: IgnorePointer(
                                  child: CustomPaint(
                                      painter: _MergeBurst(
                                          center(m.level.gate!),
                                          cell,
                                          ((p - .7) / .3).clamp(0.0, 1.0))))),
                      ]);
                    })));
      });
}

class _IceSheen extends CustomPainter {
  final RouteLevel level;
  final double cell, gap;
  final Animation<double> clock;
  _IceSheen(this.level, this.cell, this.gap, this.clock)
      : super(repaint: clock);
  @override
  void paint(Canvas c, Size s) {
    for (final i in level.ice) {
      final r = Rect.fromLTWH(
          i % 5 * (cell + gap), i ~/ 5 * (cell + gap), cell, cell);
      c.save();
      c.clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(9)));
      final x = r.left + (clock.value * 1.8 - .4) * cell;
      c.drawLine(
          Offset(x, r.bottom),
          Offset(x + cell * .5, r.top),
          Paint()
            ..color = Colors.white.withValues(alpha: .35)
            ..strokeWidth = 3);
      final a = math.sin(clock.value * math.pi * 2 + i) * .2 + .25;
      c.drawCircle(Offset(r.left + cell * .75, r.top + cell * .25), 1.8,
          Paint()..color = Colors.white.withValues(alpha: a));
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_IceSheen old) => old.level != level || old.cell != cell;
}

class _GlideTrail extends CustomPainter {
  final Offset start, end;
  final double cell;
  _GlideTrail(this.start, this.end, this.cell);
  @override
  void paint(Canvas c, Size s) {
    final v = end - start;
    if (v.distance < 1) return;
    final u = v / v.distance;
    final tail = end - u * math.min(v.distance, cell * 1.5);
    for (final offset in [-.18, .18]) {
      final n = Offset(-u.dy, u.dx) * cell * offset;
      c.drawLine(
          tail + n,
          end + n,
          Paint()
            ..color = const Color(0xff65c9ef).withValues(alpha: .65)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_GlideTrail old) => old.end != end;
}

class _MergeBurst extends CustomPainter {
  final Offset point;
  final double cell, p;
  _MergeBurst(this.point, this.cell, this.p);
  @override
  void paint(Canvas c, Size s) {
    for (var n = 0; n < 8; n++) {
      final a = n * math.pi / 4;
      final d = cell * (.3 + p * .55);
      final v = point + Offset(math.cos(a), math.sin(a)) * d;
      c.drawCircle(v, (1 - p) * 3,
          Paint()..color = const Color(0xffffbd48).withValues(alpha: 1 - p));
    }
  }

  @override
  bool shouldRepaint(_MergeBurst old) => old.p != p;
}

class RouteCell extends StatelessWidget {
  final int position;
  final RouteLevel level;
  final RouteState state;
  final bool selected, hintSource, hintTarget, legal;
  final VoidCallback onTap;
  final Animation<double>? iceClock;
  const RouteCell(
      {super.key,
      required this.position,
      required this.level,
      required this.state,
      required this.onTap,
      this.selected = false,
      this.hintSource = false,
      this.hintTarget = false,
      this.legal = false,
      this.iceClock});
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
    Widget number(Widget child) => frost && iceClock != null
        ? AnimatedBuilder(
            animation: iceClock!,
            child: child,
            builder: (context, child) => Transform.translate(
                offset: Offset(math.sin(iceClock!.value * math.pi * 2) * 1.2,
                    math.sin(iceClock!.value * math.pi * 4) * .6),
                child: child))
        : child;
    Widget numberedTile() {
      final label = FittedBox(
          child: Text('$value',
              style: const TextStyle(
                  color: routeInk,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.8)));
      if (!frost) {
        return Padding(
            padding: EdgeInsets.fromLTRB(3,
                direction != null || hintSource || hintTarget ? 10 : 0, 3, 0),
            child: label);
      }
      return number(Container(
        key: Key('ice-rider-$p'),
        margin: const EdgeInsets.fromLTRB(6, 5, 6, 9),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: tileColors(value!)),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: routeInk, width: 2),
            boxShadow: const [
              BoxShadow(
                  color: Color(0xff467e9c), offset: Offset(0, 3), blurRadius: 1)
            ]),
        child: Stack(fit: StackFit.expand, children: [
          Center(child: label),
          IgnorePointer(child: CustomPaint(painter: const TileFrostPainter()))
        ]),
      ));
    }

    final terrain = frost || direction != null;
    final colors = wall
        ? const [Color(0xffa6bed0), Color(0xff8faabb)]
        : exit
            ? const [Color(0xffc8f09b), Color(0xffa6d977)]
            : frost
                ? iceTerrainColors
                : direction != null
                    ? arrowTerrainColors
                    : value != null
                        ? tileColors(value)
                        : const [Color(0xfffff7df), Color(0xfff2e3bd)];
    final border = selected
        ? const Color(0xffffae24)
        : hintTarget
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
        selected: selected,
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
                        width: selected
                            ? 4
                            : exit || hintTarget
                                ? 3
                                : 2),
                    boxShadow: selected || hintTarget
                        ? const [
                            BoxShadow(
                                color: Color(0xaaed9b20),
                                blurRadius: 8,
                                spreadRadius: 1)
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
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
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
                                        ? numberedTile()
                                        : gate
                                            ? TweenAnimationBuilder<double>(
                                                key: ValueKey('open-$p'),
                                                tween: Tween(begin: .5, end: 1),
                                                duration: Duration(
                                                    milliseconds:
                                                        MediaQuery.disableAnimationsOf(
                                                                context)
                                                            ? 0
                                                            : 600),
                                                curve: Curves.elasticOut,
                                                builder: (context, v, child) =>
                                                    Transform.scale(
                                                        scale: v, child: child),
                                                child: const Icon(
                                                    Icons.lock_open_rounded,
                                                    size: 18,
                                                    color: routeMint))
                                            : legal
                                                ? Container(
                                                    width: 5,
                                                    height: 5,
                                                    decoration: const BoxDecoration(
                                                        color: routeMint,
                                                        shape: BoxShape.circle))
                                                : null),
                      if (selected && !hintSource)
                        const Positioned(
                            top: 1,
                            left: 1,
                            child: Icon(Icons.check_circle_rounded,
                                color: Color(0xff8b4a00), size: 17)),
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
    final random = math.Random(seed + 17);
    for (var n = 0; n < 8; n++) {
      final at = Offset(s.width * (.15 + random.nextDouble() * .7),
          s.height * (.22 + random.nextDouble() * .6));
      c.drawOval(
          Rect.fromCenter(
              center: at, width: 2 + random.nextDouble() * 3, height: 1.5),
          Paint()..color = const Color(0xff7896ab));
    }
    c.drawPath(
        Path()
          ..moveTo(s.width * .65, 6)
          ..lineTo(s.width * .53, s.height * .28)
          ..lineTo(s.width * .62, s.height * .4)
          ..lineTo(s.width * .48, s.height * .54),
        Paint()
          ..color = const Color(0xff637f97)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round);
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

class TileFrostPainter extends CustomPainter {
  const TileFrostPainter();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0xcce7fbff)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(3, 3), Offset(s.width * .44, 3), p);
    c.drawLine(const Offset(3, 3), Offset(3, s.height * .25), p);
    c.drawLine(Offset(s.width - 3, s.height - 3),
        Offset(s.width * .72, s.height - 3), p);
    for (var i = 0; i < 3; i++) {
      final x = 4 + i * 4.0;
      c.drawLine(Offset(x, s.height - 2), Offset(x + 2, s.height - 5 - i),
          p..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(TileFrostPainter old) => false;
}
