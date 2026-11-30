import 'dart:math' as math;
import 'package:flutter/material.dart';

const iceTerrainColors = [Color(0xffa9efff), Color(0xff207caa)];
const arrowTerrainColors = [Color(0xffffdc85), Color(0xffac671f)];
IconData routeDirectionIcon(int direction) => const {
      1: Icons.arrow_forward_rounded,
      -1: Icons.arrow_back_rounded,
      5: Icons.arrow_downward_rounded,
      -5: Icons.arrow_upward_rounded,
    }[direction]!;

class TerrainArtwork extends StatelessWidget {
  final bool isIce, occupied;
  final int? direction;
  const TerrainArtwork(
      {super.key, this.isIce = false, this.direction, this.occupied = false});
  @override
  Widget build(BuildContext context) => IgnorePointer(
          child: Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: TerrainPatternPainter(isIce, direction, occupied)),
        if (occupied)
          Align(
              alignment: Alignment.topRight,
              child: Container(
                  margin: const EdgeInsets.all(2),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                      color: isIce
                          ? const Color(0xff075576)
                          : const Color(0xff633805),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: Colors.white70)),
                  child: Icon(
                      isIce ? Icons.ac_unit : routeDirectionIcon(direction!),
                      size: 12,
                      color: isIce
                          ? const Color(0xffd6fbff)
                          : const Color(0xffffdc85)))),
      ]));
}

class TerrainPatternPainter extends CustomPainter {
  final bool isIce, occupied;
  final int? direction;
  TerrainPatternPainter(this.isIce, this.direction, this.occupied);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: occupied ? .18 : .48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    if (isIce) {
      for (final x in [.12, .53, .84]) {
        final p = Path()
          ..moveTo(w * x, 0)
          ..lineTo(w * (x - .09), h * .24)
          ..lineTo(w * (x + .10), h * .48)
          ..lineTo(w * (x - .13), h * .73)
          ..lineTo(w * x, h);
        canvas.drawPath(p, stroke);
      }
      if (!occupied) {
        final snow = Paint()
          ..color = const Color(0xffe9ffff)
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round;
        final center = Offset(w / 2, h / 2), radius = math.min(w, h) * .29;
        for (var i = 0; i < 6; i++) {
          final angle = i * math.pi / 3,
              arm = Offset(math.cos(angle), math.sin(angle));
          final tip = center + arm * radius;
          canvas.drawLine(center, tip, snow);
          for (final side in [-1, 1]) {
            final branch = Offset(math.cos(angle + side * math.pi / 3),
                math.sin(angle + side * math.pi / 3));
            canvas.drawLine(center + arm * radius * .65,
                center + arm * radius * .65 - branch * radius * .25, snow);
          }
        }
      }
    } else {
      final outline = Paint()
        ..color =
            const Color(0xff583605).withValues(alpha: occupied ? .12 : .25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(4, 4, w - 8, h - 8), const Radius.circular(5)),
          outline);
      if (!occupied) {
        canvas.save();
        canvas.translate(w / 2, h / 2);
        canvas.rotate(direction == 1
            ? 0
            : direction == -1
                ? math.pi
                : direction == 5
                    ? math.pi / 2
                    : -math.pi / 2);
        final r = math.min(w, h) * .31;
        final arrow = Path()
          ..moveTo(-r, -r * .23)
          ..lineTo(r * .20, -r * .23)
          ..lineTo(r * .20, -r * .72)
          ..lineTo(r, r * 0)
          ..lineTo(r * .20, r * .72)
          ..lineTo(r * .20, r * .23)
          ..lineTo(-r, r * .23)
          ..close();
        canvas.drawPath(arrow, Paint()..color = const Color(0xff573300));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(TerrainPatternPainter old) =>
      old.isIce != isIce ||
      old.direction != direction ||
      old.occupied != occupied;
}

// Code-native illustrations share the live board's terrain vocabulary.
class GuideDiagram extends StatelessWidget {
  final int page;
  const GuideDiagram(this.page, {super.key});
  @override
  Widget build(BuildContext context) => Semantics(
      image: true,
      label: const [
        'Two equal 8 tiles slide together to form 16 in one move.',
        'A 64 tile unlocks the gate and enters the exit labelled 64.',
        'A tile crosses blue snowflake ice and stops at the stone wall.',
        'A tile enters an amber arrow from below, then leaves to the right.',
        'Hint marks source 1 and destination 2; Undo reverses your last move.',
      ][page],
      child: AspectRatio(
          aspectRatio: 1.65,
          child: CustomPaint(
              painter: _GuidePainter(page), key: Key('guide-image-$page'))));
}

class _GuidePainter extends CustomPainter {
  final int page;
  _GuidePainter(this.page);
  @override
  void paint(Canvas c, Size size) {
    final scale = size.width / 330;
    c.save();
    c.scale(scale);
    final bg = Paint()..color = const Color(0xff092d3b);
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, 0, 330, 200), const Radius.circular(18)),
        bg);
    void text(String value, Offset at,
        {double font = 23, Color color = const Color(0xffe5fbff)}) {
      final p = TextPainter(
          text: TextSpan(
              text: value,
              style: TextStyle(
                  fontFamily: 'RouteSerif',
                  fontSize: font,
                  fontWeight: FontWeight.w700,
                  color: color)),
          textDirection: TextDirection.ltr)
        ..layout(maxWidth: 318);
      p.paint(c, Offset(at.dx - p.width / 2, at.dy - p.height / 2));
    }

    void tile(double x, double y, String label,
        {bool ice = false, int? dir, bool stone = false, bool exit = false}) {
      final rect = Rect.fromLTWH(x, y, 54, 54);
      c.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          Paint()
            ..color = stone
                ? const Color(0xff67777d)
                : ice
                    ? const Color(0xff3498bb)
                    : dir != null
                        ? const Color(0xffe9b451)
                        : exit
                            ? const Color(0xff07626c)
                            : const Color(0xffc2f2e4));
      if (ice || dir != null) {
        c.save();
        c.translate(x, y);
        TerrainPatternPainter(ice, dir, label.isNotEmpty)
            .paint(c, const Size(54, 54));
        c.restore();
      }
      if (stone) {
        for (var i = 1; i < 3; i++) {
          c.drawLine(
              Offset(x, y + i * 18),
              Offset(x + 54, y + i * 18),
              Paint()
                ..color = const Color(0xff263c43)
                ..strokeWidth = 2);
        }
      }
      if (label.isNotEmpty) {
        text(label, Offset(x + 27, y + 27),
            color: exit ? const Color(0xff9bfff1) : const Color(0xff062c37),
            font: exit ? 20 : 24);
      }
    }

    void line(Offset a, Offset b, {Color color = const Color(0xff78ffe8)}) {
      final p = Paint()
        ..color = color
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      c.drawLine(a, b, p);
      final v = b - a,
          unit = v / v.distance,
          normal = Offset(-unit.dy, unit.dx);
      c.drawLine(b, b - unit * 10 + normal * 6, p);
      c.drawLine(b, b - unit * 10 - normal * 6, p);
    }

    switch (page) {
      case 0:
        tile(20, 58, '8');
        tile(125, 58, '8');
        line(const Offset(80, 85), const Offset(117, 85));
        text('=', const Offset(207, 85));
        tile(240, 58, '16');
        text('MATCH → MERGE', const Offset(165, 155), font: 16);
      case 1:
        tile(22, 62, '64');
        line(const Offset(82, 89), const Offset(126, 89));
        tile(137, 62, '', exit: true);
        final bars = Paint()
          ..color = const Color(0xffffd784)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        c.drawRect(const Rect.fromLTWH(145, 70, 36, 38), bars);
        c.drawPath(
            Path()
              ..moveTo(145, 70)
              ..lineTo(161, 64)
              ..lineTo(161, 111)
              ..lineTo(145, 108),
            bars);
        c.drawLine(const Offset(153, 68), const Offset(153, 110), bars);
        tile(245, 62, '64', exit: true);
        text('OPEN GATE', const Offset(165, 155), font: 16);
        line(const Offset(199, 89), const Offset(233, 89));
      case 2:
        tile(16, 64, '16');
        tile(80, 64, '', ice: true);
        tile(144, 64, '', ice: true);
        tile(208, 64, '16', ice: true);
        tile(272, 64, '', stone: true);
        line(const Offset(43, 40), const Offset(235, 40));
        text('SLIDE THROUGH · STOP AT WALL', const Offset(165, 159), font: 14);
      case 3:
        tile(137, 18, '', dir: 1);
        tile(137, 121, '16');
        tile(242, 18, '16');
        line(const Offset(164, 113), const Offset(164, 80));
        line(const Offset(199, 45), const Offset(234, 45));
        text('ENTER ANY SIDE · FOLLOW THE ARROW', const Offset(165, 187),
            font: 13);
      case 4:
        tile(38, 62, '16');
        tile(238, 62, '16');
        line(const Offset(100, 89), const Offset(230, 89));
        for (final pair in [(65.0, '1'), (265.0, '2')]) {
          c.drawCircle(Offset(pair.$1, 42), 14,
              Paint()..color = const Color(0xffffdf65));
          text(pair.$2, Offset(pair.$1, 42),
              font: 18, color: const Color(0xff243440));
        }
        text('HINT SHOWS · YOU MAKE THE MOVE', const Offset(165, 158),
            font: 14);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_GuidePainter old) => old.page != page;
}
