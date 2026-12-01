import 'package:flutter/material.dart';

/// Original route-built display lettering: only the game's name, not a stock font.
class MergeRoutesIdentity extends StatelessWidget {
  const MergeRoutesIdentity({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
      label: 'Merge Routes',
      header: true,
      image: true,
      child: const ExcludeSemantics(
          child: SizedBox(
              width: 304,
              height: 136,
              child: CustomPaint(painter: _IdentityPainter()))));
}

class _IdentityPainter extends CustomPainter {
  const _IdentityPainter();
  static const ink = Color(0xff253c60), cream = Color(0xfffff7df);
  Path glyph(String c) {
    final p = Path();
    switch (c) {
      case 'M':
        p.moveTo(2, 40);
        p.lineTo(2, 2);
        p.lineTo(16, 20);
        p.lineTo(30, 2);
        p.lineTo(30, 40);
      case 'E':
        p.moveTo(29, 2);
        p.lineTo(2, 2);
        p.lineTo(2, 40);
        p.lineTo(29, 40);
        p.moveTo(2, 21);
        p.lineTo(24, 21);
      case 'R':
        p.moveTo(2, 40);
        p.lineTo(2, 2);
        p.lineTo(17, 2);
        p.quadraticBezierTo(30, 2, 30, 13);
        p.quadraticBezierTo(30, 23, 17, 23);
        p.lineTo(2, 23);
        p.moveTo(17, 23);
        p.lineTo(31, 40);
      case 'G':
        p.moveTo(29, 8);
        p.quadraticBezierTo(25, 2, 16, 2);
        p.quadraticBezierTo(2, 2, 2, 15);
        p.lineTo(2, 27);
        p.quadraticBezierTo(2, 40, 16, 40);
        p.lineTo(29, 40);
        p.lineTo(29, 23);
        p.lineTo(18, 23);
      case 'O':
        p.moveTo(16, 2);
        p.quadraticBezierTo(2, 2, 2, 15);
        p.lineTo(2, 27);
        p.quadraticBezierTo(2, 40, 16, 40);
        p.quadraticBezierTo(30, 40, 30, 27);
        p.lineTo(30, 15);
        p.quadraticBezierTo(30, 2, 16, 2);
        p.close();
      case 'U':
        p.moveTo(2, 2);
        p.lineTo(2, 27);
        p.quadraticBezierTo(2, 40, 16, 40);
        p.quadraticBezierTo(30, 40, 30, 27);
        p.lineTo(30, 2);
      case 'T':
        p.moveTo(0, 2);
        p.lineTo(32, 2);
        p.moveTo(16, 2);
        p.lineTo(16, 40);
      case 'S':
        p.moveTo(29, 6);
        p.quadraticBezierTo(24, 2, 16, 2);
        p.quadraticBezierTo(2, 2, 2, 12);
        p.quadraticBezierTo(2, 21, 16, 21);
        p.quadraticBezierTo(30, 21, 30, 31);
        p.quadraticBezierTo(30, 40, 16, 40);
        p.quadraticBezierTo(7, 40, 2, 36);
    }
    return p;
  }

  void outline(Canvas c, Path p, Color fill, {double width = 6}) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    c.drawPath(
        p.shift(const Offset(0, 3)),
        stroke
          ..color = const Color(0xff789f9f)
          ..strokeWidth = width + 5);
    c.drawPath(
        p,
        stroke
          ..color = ink
          ..strokeWidth = width + 4);
    c.drawPath(
        p,
        stroke
          ..color = fill
          ..strokeWidth = width);
  }

  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 460, s.height / 206);
    void tile(Rect r, Color a, Color b, {double turn = 0}) {
      c.save();
      c.translate(r.center.dx, r.center.dy);
      c.rotate(turn);
      final box = RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: r.width, height: r.height),
          const Radius.circular(17));
      c.drawRRect(box.shift(const Offset(0, 5)),
          Paint()..color = const Color(0xff739a99));
      c.drawRRect(
          box,
          Paint()
            ..shader = LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [a, b]).createShader(box.outerRect));
      c.drawRRect(
          box,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5);
      c.drawLine(
          Offset(-r.width / 2 + 13, -r.height / 2 + 10),
          Offset(r.width / 2 - 16, -r.height / 2 + 10),
          Paint()
            ..color = Colors.white.withValues(alpha: .65)
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round);
      c.restore();
    }

    // Two matching pieces feed into one goal piece along a joined route.
    final join = Path()
      ..moveTo(175, 37)
      ..lineTo(175, 88)
      ..quadraticBezierTo(175, 98, 185, 98)
      ..lineTo(275, 98)
      ..quadraticBezierTo(285, 98, 285, 88)
      ..lineTo(285, 37);
    outline(c, join, cream, width: 11);
    tile(const Rect.fromLTWH(144, 10, 60, 60), const Color(0xffc0edb0),
        const Color(0xff73caa0),
        turn: -.12);
    tile(const Rect.fromLTWH(256, 10, 60, 60), const Color(0xffc0edb0),
        const Color(0xff73caa0),
        turn: .12);
    tile(const Rect.fromLTWH(198, 53, 64, 64), const Color(0xffffe69a),
        const Color(0xffffbd63));
    // Paired inlays become one center diamond: a compact merge signature.
    for (final x in [174.0, 286.0]) {
      c.drawCircle(Offset(x, 40), 6, Paint()..color = ink);
    }
    final diamond = Path()
      ..moveTo(230, 73)
      ..lineTo(242, 86)
      ..lineTo(230, 99)
      ..lineTo(218, 86)
      ..close();
    c.drawPath(diamond, Paint()..color = ink);
    // Distinct route-notch terminals, measured optical spacing, no generic text.
    const title = 'MERGE ROUTES';
    var x = 14.0;
    for (final letter in title.split('')) {
      if (letter == ' ') {
        x += 18;
        continue;
      }
      c.save();
      c.translate(x, 148);
      outline(c, glyph(letter), cream, width: 6.6);
      c.restore();
      x += 38;
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_IdentityPainter oldDelegate) => false;
}
