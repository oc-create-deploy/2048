import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'campaign.dart';
import 'routes_model.dart';
import 'route_board.dart';

BoxDecoration routeCard({Color? accent}) =>
    BoxDecoration(
        color:
            accent == null ? const Color(0xfffff9e5) : const Color(0xffffefb5),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xff344d73), width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0xffb19b78), blurRadius: 0, offset: Offset(0, 4))
        ]);

class RouteBackground extends StatefulWidget {
  final Widget child;
  final int chapter;
  const RouteBackground({super.key, required this.child, this.chapter = 0});
  @override
  State<RouteBackground> createState() => _RouteBackgroundState();
}

class _RouteBackgroundState extends State<RouteBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 32));
  Offset look = Offset.zero;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.stop();
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
      onPointerMove: (event) {
        if (MediaQuery.disableAnimationsOf(context)) return;
        final size = MediaQuery.sizeOf(context);
        setState(() => look = Offset((event.position.dx / size.width - .5) * 8,
            (event.position.dy / size.height - .5) * 5));
      },
      onPointerUp: (_) {
        if (look != Offset.zero) setState(() => look = Offset.zero);
      },
      child: DecoratedBox(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                Color(0xffbdeaff),
                Color(0xffe2f6ff),
                Color(0xffd2f3ec)
              ])),
          child: Stack(children: [
            Positioned.fill(
                child: IgnorePointer(
                    child: CustomPaint(
                        painter: _Landscape(widget.chapter, clock, look)))),
            widget.child
          ])));
}

class _Landscape extends CustomPainter {
  final int chapter;
  final Animation<double> clock;
  final Offset look;
  _Landscape(this.chapter, this.clock, this.look) : super(repaint: clock);
  @override
  void paint(Canvas c, Size s) {
    final phase = clock.value * math.pi * 2;
    for (var n = 0; n < 6; n++) {
      final x = ((n * 137.0 +
                      24 +
                      clock.value * (s.width + 140) * (n.isEven ? 1 : 2)) %
                  (s.width + 140)) -
              70 +
              look.dx * (n.isEven ? .3 : .7),
          y = 48.0 + n * 109 + math.sin(phase + n) * 3 + look.dy * .4;
      final paint = Paint()..color = Colors.white.withValues(alpha: .65);
      c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 78, height: 22), paint);
      c.drawCircle(Offset(x - 15, y - 8), 18, paint);
      c.drawCircle(Offset(x + 9, y - 13), 23, paint);
    }
    for (var n = 0; n < 3; n++) {
      final p = Path()..moveTo(-20, s.height * (.82 + n * .07));
      for (var x = -20.0; x < s.width + 40; x += 15) {
        p.lineTo(
            x,
            s.height * (.82 + n * .07) +
                math.sin(x * .012 + n + math.sin(phase) * .08) * 24 +
                look.dy * (n + 1) * .5);
      }
      p.lineTo(s.width, s.height);
      p.lineTo(0, s.height);
      p.close();
      c.drawPath(
          p,
          Paint()
            ..color = const [
              Color(0xffb4df9c),
              Color(0xff8cc98a),
              Color(0xff72b798)
            ][n]
                .withValues(alpha: .5));
    }
    for (var i = 0; i < 32; i++) {
      final x = i * s.width / 31, y = s.height - 3 + (i % 3) * 4;
      final wind = math.sin(phase * 5 + i * .6) * 6 + look.dx * .3;
      final blade = Path()
        ..moveTo(x - 2, y)
        ..quadraticBezierTo(
            x - 5 + wind * .5, y - 14, x + wind, y - 24 - (i % 4) * 3)
        ..quadraticBezierTo(x + 3 + wind * .5, y - 12, x + 2, y)
        ..close();
      c.drawPath(
          blade,
          Paint()
            ..color =
                i.isEven ? const Color(0xff6fba8d) : const Color(0xff8ac678));
    }
  }

  @override
  bool shouldRepaint(_Landscape old) =>
      old.chapter != chapter || old.look != look;
}

class RouteBrand extends StatelessWidget {
  final bool compact;
  const RouteBrand({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Semantics(
            image: true,
            label: 'Merge Routes logo',
            child: Container(
                width: compact ? 42 : 54,
                height: compact ? 42 : 54,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: routeInk, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Color(0xff6aa591), offset: Offset(0, 3))
                    ]),
                clipBehavior: Clip.antiAlias,
                child: Image.asset('assets/route_mark.png',
                    excludeFromSemantics: true))),
        const SizedBox(width: 10),
        Flexible(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Merge Routes',
                          style: TextStyle(
                              fontSize: compact ? 21 : 25,
                              fontWeight: FontWeight.w800,
                              color: routeInk,
                              letterSpacing: -.6)),
                      const Text('PICK A PATH. MAKE A MERGE.',
                          style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                              color: routeMuted,
                              letterSpacing: .7)),
                    ]))),
      ]);
}

class RouteStat extends StatelessWidget {
  final String title, value;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color? accent;
  const RouteStat(
      {super.key,
      required this.title,
      required this.value,
      this.icon,
      this.onTap,
      this.accent});
  @override
  Widget build(BuildContext context) => Expanded(
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: routeCard(accent: accent),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 7,
                            height: 1,
                            letterSpacing: .6,
                            fontWeight: FontWeight.w700,
                            color: routeMuted)),
                    const SizedBox(height: 2),
                    Row(children: [
                      Expanded(
                          child: FittedBox(
                              alignment: Alignment.centerLeft,
                              fit: BoxFit.scaleDown,
                              child: Text(value,
                                  style: TextStyle(
                                      fontSize: 20,
                                      height: 1,
                                      fontWeight: FontWeight.w800,
                                      color: accent ?? routeInk,
                                      letterSpacing: -.6)))),
                      if (icon != null) Icon(icon, color: routeMuted, size: 17)
                    ]),
                  ]))));
}

class RouteAction extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary, busy;
  const RouteAction(
      {super.key,
      required this.title,
      required this.icon,
      this.onTap,
      this.primary = false,
      this.busy = false});
  @override
  Widget build(BuildContext context) => Expanded(
      child: Semantics(
          button: true,
          label: title,
          child: Opacity(
              opacity: onTap == null && !busy ? 0.38 : 1,
              child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                      height: 57,
                      decoration: BoxDecoration(
                          color: primary
                              ? const Color(0xffffd26e)
                              : const Color(0xfffff5dd),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xff344d73), width: 2)),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (busy)
                              const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Color(0xff34415c)))
                            else
                              Icon(icon,
                                  size: 22,
                                  color: primary
                                      ? const Color(0xff34415c)
                                      : routeInk),
                            const SizedBox(height: 2),
                            Text(title,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: primary
                                        ? const Color(0xff34415c)
                                        : routeInk)),
                          ]))))));
}

class RouteResult extends StatelessWidget {
  final bool won;
  final int moves, budget;
  final String route;
  final VoidCallback onNext, onRestart, onRoutes;
  const RouteResult(
      {super.key,
      required this.won,
      required this.moves,
      required this.budget,
      required this.route,
      required this.onNext,
      required this.onRestart,
      required this.onRoutes});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: routeCard(accent: won ? routeMint : const Color(0xffe8c383)),
      child: Column(children: [
        Row(children: [
          Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: (won ? routeMint : const Color(0xffe8c383))
                      .withValues(alpha: .12),
                  shape: BoxShape.circle),
              child: Icon(won ? Icons.check_rounded : Icons.refresh_rounded,
                  color: won ? routeMint : const Color(0xffe8c383), size: 25)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(won ? 'Route clear' : 'A new approach',
                    style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: routeInk)),
                Text(
                    won
                        ? '$moves moves · ${budget - moves} to spare'
                        : 'Out of moves. Retry, or close to use rewarded Undo.',
                    style: const TextStyle(fontSize: 12, color: routeMuted))
              ]))
        ]),
        const SizedBox(height: 14),
        SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: won ? onNext : onRestart,
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xffffd26e),
                    foregroundColor: const Color(0xff34415c),
                    minimumSize: const Size(0, 46)),
                child: Text(won ? 'Next route' : 'Try again'))),
        Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (won)
                TextButton(onPressed: onRestart, child: const Text('Replay')),
              if (won) const Text('·', style: TextStyle(color: routeMuted)),
              TextButton(onPressed: onRoutes, child: const Text('All routes'))
            ]),
      ]));
}

class RoutePicker extends StatelessWidget {
  final int current, unlocked;
  final ValueChanged<int> onPick;
  final bool showClose;
  const RoutePicker(
      {super.key,
      required this.current,
      required this.unlocked,
      required this.onPick,
      this.showClose = true});
  @override
  Widget build(BuildContext context) => SafeArea(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 12, 12),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Your routes',
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: routeInk)),
                    const SizedBox(height: 3),
                    Text('${unlocked + 1} of ${routeLevels.length} unlocked',
                        style: const TextStyle(fontSize: 12, color: routeMuted))
                  ])),
              if (showClose)
                IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: routeMuted))
            ])),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                    value: (unlocked + 1) / routeLevels.length,
                    minHeight: 4,
                    backgroundColor: const Color(0xff3d5479),
                    color: routeMint))),
        const SizedBox(height: 12),
        Expanded(
            child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Colors.white, Colors.transparent],
                    stops: [0, .91, 1]).createShader(bounds),
                child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 48),
                    itemCount: 6,
                    itemBuilder: (context, chapter) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(4, 15, 4, 10),
                                  child: Text(
                                      '${(chapter + 1).toString().padLeft(2, '0')}  ${chapterNames[chapter]}',
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.4,
                                          color: chapterColors[chapter]))),
                              GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: 6,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          crossAxisSpacing: 8,
                                          mainAxisSpacing: 8,
                                          childAspectRatio: .83),
                                  itemBuilder: (context, offset) {
                                    final n = chapter * 6 + offset,
                                        locked = n > unlocked,
                                        l = routeLevels[n];
                                    return Semantics(
                                        button: !locked,
                                        label:
                                            'Level ${n + 1}${locked ? ', locked' : ''}',
                                        child: Opacity(
                                            opacity: locked ? 0.42 : 1,
                                            child: InkWell(
                                                onTap: locked
                                                    ? null
                                                    : () => onPick(n),
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                child: Container(
                                                    padding:
                                                        const EdgeInsets.all(9),
                                                    decoration: routeCard(
                                                        accent: n == current
                                                            ? routeMint
                                                            : null),
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(children: [
                                                            Text(
                                                                '${n + 1}'
                                                                    .padLeft(
                                                                        2, '0'),
                                                                style: TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w800,
                                                                    fontSize:
                                                                        17,
                                                                    color: n ==
                                                                            current
                                                                        ? routeMint
                                                                        : routeInk)),
                                                            const Spacer(),
                                                            Icon(
                                                                locked
                                                                    ? Icons
                                                                        .lock_outline_rounded
                                                                    : n <
                                                                            unlocked
                                                                        ? Icons
                                                                            .check_circle_outline_rounded
                                                                        : Icons
                                                                            .radio_button_unchecked_rounded,
                                                                size: 15,
                                                                color: n <
                                                                        unlocked
                                                                    ? routeMint
                                                                    : routeMuted)
                                                          ]),
                                                          const SizedBox(
                                                              height: 6),
                                                          Expanded(
                                                              child: Center(
                                                                  child: AspectRatio(
                                                                      aspectRatio:
                                                                          5 / 6,
                                                                      child: CustomPaint(
                                                                          painter:
                                                                              RoutePreview(l))))),
                                                          const SizedBox(
                                                              height: 6),
                                                          Text('LEVEL ${n + 1}',
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: const TextStyle(
                                                                  fontSize: 9,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color:
                                                                      routeInk)),
                                                          Text(
                                                              'GOAL ${l.target}',
                                                              style: const TextStyle(
                                                                  fontSize: 8,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color:
                                                                      routeMuted)),
                                                        ])))));
                                  }),
                            ])))),
      ]));
}

class RoutePreview extends CustomPainter {
  final RouteLevel level;
  RoutePreview(this.level);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width / 5, h = s.height / 6;
    for (var p = 0; p < 30; p++) {
      final color = p == level.exit
          ? routeMint
          : level.tiles.containsKey(p)
              ? const Color(0xffd5e7db)
              : level.ice.contains(p)
                  ? const Color(0xff63cce9)
                  : level.directions.containsKey(p)
                      ? const Color(0xffdfbd7a)
                      : level.walls.contains(p)
                          ? const Color(0xffddcba6)
                          : const Color(0xff9bb2bd);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(p % 5 * w + 1, p ~/ 5 * h + 1, w - 2, h - 2),
              const Radius.circular(1.5)),
          Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(RoutePreview old) => old.level != level;
}
