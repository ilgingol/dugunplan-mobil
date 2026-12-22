import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Gün batımında kıyı ve birbirine geçen iki alyans.
///
/// P-3.7: [sunrise] 0 ile 1 arasında güneşin yükselişini, su parıltısını ve
/// yıldızları canlandırır. 1 değerinde çizim P01 ile birebir aynıdır.
class Coast extends CustomPainter {
  const Coast({this.sunrise = 1});

  final double sunrise;

  static double _span(double t, double begin, double end) =>
      ((t - begin) / (end - begin)).clamp(0.0, 1.0);

  @override
  void paint(Canvas c, Size size) {
    final t = sunrise.clamp(0.0, 1.0);
    final rise = Curves.easeOut.transform(_span(t, 0, .75));
    final glint = _span(t, .35, 1);
    final twinkle = Curves.easeOutBack.transform(_span(t, .6, 1));
    int fade(int argb) => glint == 1
        ? argb
        : (((argb >> 24) * glint).round() << 24) | (argb & 0xffffff);
    c.save();
    c.scale(size.width / 260);
    Paint fill(int rgb) => Paint()..color = Color(rgb);
    Paint line(int rgb, double width) => fill(rgb)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    const gold = 0xffb88b4c, wine = 0xff652e42, cream = 0xfffcf9f6;
    Path arch(double inset) => Path()
      ..moveTo(31 + inset, 243 - inset)
      ..lineTo(31 + inset, 122)
      ..arcToPoint(
        Offset(229 - inset, 122),
        radius: Radius.circular(99 - inset),
      )
      ..lineTo(229 - inset, 243 - inset)
      ..close();
    final frame = arch(6);
    c.save();
    c.clipPath(frame);
    c.drawRect(
      const Rect.fromLTWH(30, 20, 200, 225),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffdfacaa), Color(0xffffd6b2), Color(0xffffe8bd)],
          stops: [0, .53, .7],
        ).createShader(const Rect.fromLTWH(30, 20, 200, 225)),
    );
    c.drawCircle(Offset(158, 132 + 40 * (1 - rise)), 32, fill(0xfffff4d4));
    c.drawPath(
      Path()
        ..moveTo(20, 122)
        ..quadraticBezierTo(72, 105, 121, 152)
        ..cubicTo(157, 159, 190, 126, 235, 121)
        ..lineTo(235, 180)
        ..lineTo(20, 180)
        ..close(),
      fill(0xffdc9685),
    );
    c.drawPath(
      Path()
        ..moveTo(35, 150)
        ..cubicTo(90, 120, 138, 184, 180, 149)
        ..lineTo(225, 127)
        ..lineTo(225, 170)
        ..lineTo(35, 170)
        ..close(),
      fill(0xffb97071),
    );
    c.drawRect(
      const Rect.fromLTWH(30, 164, 200, 76),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffffd4a4), Color(0xffd58b82)],
        ).createShader(const Rect.fromLTWH(30, 164, 200, 76)),
    );
    final sun = math.Random(11);
    for (int i = 0; i < 65; i++) {
      final y = 165 + sun.nextDouble() * 64;
      final x = 158 + (sun.nextDouble() - .5) * (y - 134) * .58;
      c.drawLine(
        Offset(x, y),
        Offset(x + sun.nextDouble() * 12, y),
        line(fade(0xbffff1c8), 1.3),
      );
    }
    for (int i = 0; i < 25; i++) {
      final x = 40 + sun.nextDouble() * 170, y = 168 + sun.nextDouble() * 58;
      c.drawLine(
        Offset(x, y),
        Offset(x + sun.nextDouble() * 27, y),
        line(fade(0x5afff4ce), .8),
      );
    }
    void tree(double x, double y, double h, double r, int color) {
      c.drawLine(Offset(x, y), Offset(x, y - h * .45), line(color, 1.5));
      c.drawPath(
        Path()
          ..moveTo(x, y - h)
          ..cubicTo(
            x - r * .4,
            y - h * .94,
            x - r * 1.9,
            y - h * .1,
            x,
            y - h * .12,
          )
          ..cubicTo(
            x + r * 1.75,
            y - h * .14,
            x + r * .32,
            y - h * .92,
            x,
            y - h,
          ),
        fill(color),
      );
    }

    for (final p in [
      (190.0, 164.0, 24.0),
      (199.0, 164.0, 36.0),
      (208.0, 163.0, 31.0),
      (216.0, 160.0, 48.0),
    ]) {
      tree(p.$1, p.$2, p.$3, 4, 0xff884954);
    }
    c.drawPath(
      Path()
        ..moveTo(160, 175)
        ..quadraticBezierTo(194, 155, 231, 151)
        ..lineTo(232, 175)
        ..close(),
      fill(0xff884954),
    );
    c.drawPath(
      Path()
        ..moveTo(30, 129)
        ..quadraticBezierTo(75, 142, 117, 185)
        ..lineTo(30, 185)
        ..close(),
      fill(0xff854351),
    );
    tree(83, 174, 58, 6, 0xff793749);
    tree(66, 173, 85, 8, wine);
    tree(50, 173, 102, 10, wine);
    c.drawPath(
      Path()
        ..moveTo(20, 155)
        ..cubicTo(90, 163, 82, 214, 163, 222)
        ..quadraticBezierTo(210, 219, 240, 181)
        ..lineTo(240, 248)
        ..lineTo(20, 248)
        ..close(),
      fill(wine),
    );
    c.restore();
    c.drawPath(arch(0), line(gold, 1));
    void grow(Offset center, void Function() draw) {
      if (twinkle == 1) return draw();
      c.save();
      c.translate(center.dx, center.dy);
      c.scale(twinkle);
      c.translate(-center.dx, -center.dy);
      draw();
      c.restore();
    }

    void star(double x, double y, double r) => grow(Offset(x, y), () {
      c.drawPath(
        Path()
          ..moveTo(x, y - r)
          ..quadraticBezierTo(x, y, x + r * .62, y)
          ..quadraticBezierTo(x, y, x, y + r)
          ..quadraticBezierTo(x, y, x - r * .62, y)
          ..quadraticBezierTo(x, y, x, y - r),
        fill(gold),
      );
    });

    grow(
      const Offset(130, 24),
      () => c.drawCircle(const Offset(130, 24), 11, fill(cream)),
    );
    star(130, 22, 13);
    star(240, 94, 8);
    star(19, 169, 6);
    c.drawCircle(const Offset(130, 242), 42, fill(cream));
    c.drawCircle(const Offset(130, 242), 37, line(gold, .85));
    c.drawCircle(const Offset(122, 244), 14, line(wine, 2.2));
    c.drawCircle(const Offset(138, 244), 14, line(gold, 2.2));
    star(138, 224, 5);
    c.restore();
  }

  @override
  bool shouldRepaint(Coast oldDelegate) => oldDelegate.sunrise != sunrise;
}
