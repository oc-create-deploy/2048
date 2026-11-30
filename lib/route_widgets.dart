import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'campaign.dart';
import 'routes_model.dart';
import 'route_board.dart';

BoxDecoration routeCard({Color? accent}) => BoxDecoration(
        color: const Color(0xff132d38),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
            color: accent?.withValues(alpha: .6) ?? const Color(0xff29434d)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 5))
        ]);

class RouteBackground extends StatelessWidget {
  final Widget child;
  final int chapter;
  const RouteBackground({super.key, required this.child, this.chapter = 0});
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
            Color(0xff112d38),
            Color(0xff081e29),
            Color(0xff0b232b)
          ])),
      child: Stack(children: [
        Positioned.fill(
            child: IgnorePointer(
                child: CustomPaint(painter: _Landscape(chapter)))),
        child
      ]));
}

class _Landscape extends CustomPainter {
  final int chapter;
  _Landscape(this.chapter);
  @override
  void paint(Canvas c, Size s) {
    final color = chapterColors[chapter % 6];
    for (var n = 0; n < 4; n++) {
      final p = Path()..moveTo(-10, s.height * (.58 + n * .11));
      for (var x = 0.0; x <= s.width + 20; x += 20) {
        p.lineTo(x, s.height * (.58 + n * .11) + math.sin(x * .012 + n) * 28);
      }
      p.lineTo(s.width, s.height);
      p.lineTo(0, s.height);
      p.close();
      c.drawPath(p, Paint()..color = color.withValues(alpha: .012 + n * .006));
    }
    for (var n = 0; n < 14; n++) {
      final x = (n * 73.0 + 19) % s.width, y = (n * 113.0 + 67) % s.height;
      c.drawCircle(Offset(x, y), n % 3 == 0 ? 1.3 : .7,
          Paint()..color = color.withValues(alpha: .12));
    }
  }

  @override
  bool shouldRepaint(_Landscape old) => old.chapter != chapter;
}

class RouteBrand extends StatelessWidget {
  final bool compact;
  const RouteBrand({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: compact ? 32 : 38,
            height: compact ? 32 : 38,
            decoration: BoxDecoration(
                color: routeMint.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: routeMint.withValues(alpha: .25))),
            child: const Icon(Icons.alt_route_rounded,
                color: routeMint, size: 24)),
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
                              fontSize: compact ? 19 : 23,
                              fontWeight: FontWeight.w800,
                              color: routeInk,
                              letterSpacing: -.6)),
                      const Text('THINK  ·  MERGE  ·  ESCAPE',
                          style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                              color: routeMuted,
                              letterSpacing: 1.4)),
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
                              ? const Color(0xffa2e4ca)
                              : const Color(0xff17333e),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: primary
                                  ? const Color(0xffb7f2d8)
                                  : const Color(0xff35515a))),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (busy)
                              const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Color(0xff173d35)))
                            else
                              Icon(icon,
                                  size: 22,
                                  color: primary
                                      ? const Color(0xff173d35)
                                      : routeInk),
                            const SizedBox(height: 2),
                            Text(title,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: primary
                                        ? const Color(0xff173d35)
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
                        : 'Out of moves. Undo is always free.',
                    style: const TextStyle(fontSize: 12, color: routeMuted))
              ]))
        ]),
        const SizedBox(height: 14),
        SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: won ? onNext : onRestart,
                style: FilledButton.styleFrom(
                    backgroundColor: routeMint,
                    foregroundColor: const Color(0xff173d35),
                    minimumSize: const Size(0, 46)),
                child: Text(won ? 'Next route' : 'Try again'))),
        Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(onPressed: onRestart, child: const Text('Replay')),
              const Text('·', style: TextStyle(color: routeMuted)),
              TextButton(onPressed: onRoutes, child: const Text('All routes'))
            ]),
      ]));
}

class RoutePicker extends StatelessWidget {
  final int current, unlocked;
  final ValueChanged<int> onPick;
  const RoutePicker(
      {super.key,
      required this.current,
      required this.unlocked,
      required this.onPick});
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
                    backgroundColor: const Color(0xff29434d),
                    color: routeMint))),
        const SizedBox(height: 12),
        Expanded(
            child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: 6,
                itemBuilder: (context, chapter) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                              padding: const EdgeInsets.fromLTRB(4, 15, 4, 10),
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
                                        'Route ${n + 1}, ${routeNames[n]}${locked ? ', locked' : ''}',
                                    child: Opacity(
                                        opacity: locked ? 0.42 : 1,
                                        child: InkWell(
                                            onTap:
                                                locked ? null : () => onPick(n),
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
                                                            '${n + 1}'.padLeft(
                                                                2, '0'),
                                                            style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                fontSize: 17,
                                                                color: n ==
                                                                        current
                                                                    ? routeMint
                                                                    : routeInk)),
                                                        const Spacer(),
                                                        Icon(
                                                            locked
                                                                ? Icons
                                                                    .lock_outline_rounded
                                                                : n < unlocked
                                                                    ? Icons
                                                                        .check_circle_outline_rounded
                                                                    : Icons
                                                                        .radio_button_unchecked_rounded,
                                                            size: 15,
                                                            color: n < unlocked
                                                                ? routeMint
                                                                : routeMuted)
                                                      ]),
                                                      const SizedBox(height: 6),
                                                      Expanded(
                                                          child: Center(
                                                              child: AspectRatio(
                                                                  aspectRatio:
                                                                      5 / 6,
                                                                  child: CustomPaint(
                                                                      painter:
                                                                          RoutePreview(
                                                                              l))))),
                                                      const SizedBox(height: 6),
                                                      Text(routeNames[n],
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: const TextStyle(
                                                              fontSize: 9,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: routeInk)),
                                                      Text('GOAL ${l.target}',
                                                          style: const TextStyle(
                                                              fontSize: 8,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  routeMuted)),
                                                    ])))));
                              }),
                        ]))),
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
                  ? const Color(0xff8ecfe1)
                  : level.directions.containsKey(p)
                      ? const Color(0xffdfbd7a)
                      : level.walls.contains(p)
                          ? const Color(0xff273f48)
                          : const Color(0xff46616a);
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
