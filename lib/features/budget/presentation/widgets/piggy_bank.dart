import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme.dart';

/// Basit SVG yol çözümleyicisi: M, m, L, l, H, h, V, v, C, c, Q, q, A, a, Z.
/// Yalnız kumbara çiziminin sabit yolları için kullanılır.
Path svgPath(String d) {
  final tokens = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)')
      .allMatches(d)
      .map((m) => m.group(0)!)
      .toList();
  final path = Path();
  var i = 0;
  var cmd = '';
  var cx = 0.0, cy = 0.0, sx = 0.0, sy = 0.0;
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp(r'[A-Za-z]').hasMatch(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final dx = rel ? cx : 0.0, dy = rel ? cy : 0.0;
    switch (cmd.toLowerCase()) {
      case 'm':
        cx = dx + n();
        cy = dy + n();
        path.moveTo(cx, cy);
        sx = cx;
        sy = cy;
        cmd = rel ? 'l' : 'L';
      case 'l':
        cx = dx + n();
        cy = dy + n();
        path.lineTo(cx, cy);
      case 'h':
        cx = dx + n();
        path.lineTo(cx, cy);
      case 'v':
        cy = dy + n();
        path.lineTo(cx, cy);
      case 'c':
        final x1 = dx + n(), y1 = dy + n(), x2 = dx + n(), y2 = dy + n();
        cx = dx + n();
        cy = dy + n();
        path.cubicTo(x1, y1, x2, y2, cx, cy);
      case 'q':
        final x1 = dx + n(), y1 = dy + n();
        cx = dx + n();
        cy = dy + n();
        path.quadraticBezierTo(x1, y1, cx, cy);
      case 'a':
        final rx = n(), ry = n(), rotation = n();
        final large = n() != 0, sweep = n() != 0;
        cx = dx + n();
        cy = dy + n();
        path.arcToPoint(
          Offset(cx, cy),
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: large,
          clockwise: sweep,
        );
      case 'z':
        path.close();
        cx = sx;
        cy = sy;
      default:
        throw FormatException('SVG komutu desteklenmiyor: $cmd');
    }
  }
  return path;
}

const _gold = Palette.gold;
const _body = Color(0xfffbf4ea);
const _blush = Color(0xfff6e3e3);
const _shadow = Color(0xfff1e6da);
const _coin = Color(0xfffffbf4);

final _tail = svgPath('M70 108c-9-1-15-6-14-12c1-6 8-7 11-2c2 4-2 7-5 5');
final _legBack = svgPath('M99 146v14a4 4 0 0 0 4 4h8a4 4 0 0 0 4-4v-10');
final _legFront = svgPath('M146 150v10a4 4 0 0 0 4 4h8a4 4 0 0 0 4-4v-14');
final _ear = svgPath('M152 78c2-12 8-20 13-22c3 7 3 17 0 26');
final _earIn = svgPath('M156 77c2-7 5-11 8-13c1 4 1 9 0 13');
final _bodyPath = svgPath(
  'M74 112c0-28 26-46 58-46c30 0 50 14 56 32l8 2c4 1 6 5 6 9v8c0 4-2 8-6 '
  '9l-8 2c-6 18-28 30-56 30c-34 0-58-18-58-46z',
);
final _snout = svgPath('M188 100c5 1 8 5 8 9v8c0 4-3 8-8 9');
final _eye = svgPath('M161 99q4-4 8 0');
final _shine = svgPath('M92 92q8-10 22-13');
final _slotCover = svgPath('M104 60h48v8h-48z');
final _slot = svgPath('M114 68.5q14-3 28 0');
final _stars = [
  (svgPath('M206 34q1.5 6 6 7q-4.5 1-6 7q-1.5-6-6-7q4.5-1 6-7z'), 206.0, 41.0),
  (svgPath('M58 56q1 4 4 5q-3 1-4 5q-1-4-4-5q3-1 4-5z'), 58.0, 61.0),
  (svgPath('M218 128q1 4 4 5q-3 1-4 5q-1-4-4-5q3-1 4-5z'), 218.0, 133.0),
];

/// Boş bütçe görünümündeki kumbara (P-6.5). Taslaktaki SVG'nin yollarını
/// 260×200 birimlik alanda çizer.
///
/// [stars] her yıldızın 0–1 arası belirme değeri; [coinDrop] paranın 0–1
/// arası inişi; [coinOpacity] paranın opaklığı.
class PiggyBankPainter extends CustomPainter {
  const PiggyBankPainter({
    this.stars = const [1, 1, 1],
    this.coinDrop = 1,
    this.coinOpacity = 0,
  });

  final List<double> stars;
  final double coinDrop;
  final double coinOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 260, size.height / 200);
    canvas
      ..save()
      ..translate(
        (size.width - 260 * scale) / 2,
        (size.height - 200 * scale) / 2,
      )
      ..scale(scale);
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Paint fill(Color c) => Paint()..color = c;

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(130, 168), width: 124, height: 10),
      fill(_shadow),
    );
    canvas.drawPath(_tail, stroke(_gold, 1.5));
    for (final leg in [_legBack, _legFront]) {
      canvas
        ..drawPath(leg, fill(Colors.white))
        ..drawPath(leg, stroke(_gold, 1.5));
    }
    canvas
      ..drawPath(_ear, fill(_coin))
      ..drawPath(_ear, stroke(_gold, 1.5))
      ..drawPath(_earIn, fill(_blush));
    final bodyFill = Paint()
      ..shader = ui.Gradient.linear(const Offset(0, 66), const Offset(0, 158), [
        Colors.white,
        _body,
      ]);
    canvas
      ..drawPath(_bodyPath, bodyFill)
      ..drawPath(_bodyPath, stroke(_gold, 1.6))
      ..drawPath(_snout, fill(_coin))
      ..drawPath(_snout, stroke(_gold, 1.5));
    for (final y in [108.5, 117.5]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(191, y), width: 2.8, height: 4.4),
        fill(_gold),
      );
    }
    canvas
      ..drawPath(_eye, stroke(Palette.burgundy, 2))
      ..drawCircle(const Offset(172, 114), 5, fill(_blush))
      ..drawPath(_shine, stroke(Colors.white.withValues(alpha: .9), 3));

    if (coinOpacity > 0) {
      final y = 36 + 30 * coinDrop;
      final alpha = coinOpacity.clamp(0.0, 1.0);
      canvas
        ..drawCircle(Offset(128, y), 14, fill(_coin.withValues(alpha: alpha)))
        ..drawCircle(
          Offset(128, y),
          14,
          stroke(_gold.withValues(alpha: alpha), 1.6),
        )
        ..drawCircle(
          Offset(128, y),
          10.5,
          stroke(_gold.withValues(alpha: .6 * alpha), .8),
        );
      final lira = TextPainter(
        text: TextSpan(
          text: '₺',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 14,
            color: Palette.burgundy.withValues(alpha: alpha),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      lira.paint(canvas, Offset(128 - lira.width / 2, y - lira.height / 2));
    }
    canvas
      ..drawPath(_slotCover, fill(Palette.ivory))
      ..drawPath(_slot, stroke(Palette.burgundy, 3));

    for (var k = 0; k < _stars.length; k++) {
      final t = stars[k].clamp(0.0, 1.0);
      if (t == 0) continue;
      final (path, x, y) = _stars[k];
      final s = .3 + .7 * t;
      canvas
        ..save()
        ..translate(x, y)
        ..scale(s)
        ..translate(-x, -y)
        ..drawPath(path, fill(_gold.withValues(alpha: t)))
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PiggyBankPainter old) =>
      old.coinDrop != coinDrop ||
      old.coinOpacity != coinOpacity ||
      !_same(old.stars, stars);

  static bool _same(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Kumbara ve kendi 650 ms'lik açılışı (P-6.5). Açılış, sayfada ilk kez
/// göründüğü karede bir kez oynar; [played] sayfanın bayrağıdır ve aynı
/// sayfada yeniden görününce oynamaz. Animasyon azaltmada son hâlidir.
class PiggyBank extends StatefulWidget {
  const PiggyBank({super.key, required this.played});

  /// Sayfa ömrü boyunca tutulan bayrak: ilk açılışta true yapılır.
  final ValueNotifier<bool> played;

  @override
  State<PiggyBank> createState() => _PiggyBankState();
}

class _PiggyBankState extends State<PiggyBank>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.value > 0) return;
    if (widget.played.value || MediaQuery.disableAnimationsOf(context)) {
      widget.played.value = true;
      _c.value = 1;
      return;
    }
    widget.played.value = true;
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static double _phase(double ms, double start, double length) =>
      ((ms - start) / length).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240, maxHeight: 160),
        child: AspectRatio(
          aspectRatio: 260 / 200,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final ms = _c.value * 650;
              final stars = [
                for (final start in const [150.0, 230.0, 310.0])
                  Curves.easeOut.transform(_phase(ms, start, 300)),
              ];
              final drop = _phase(ms, 300, 350);
              final opacity = ms < 300 || ms >= 650
                  ? 0.0
                  : drop < .85
                  ? 1.0
                  : (1 - drop) / .15;
              return CustomPaint(
                painter: PiggyBankPainter(
                  stars: stars,
                  coinDrop: Curves.easeIn.transform(drop),
                  coinOpacity: opacity,
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

/// Kumbaranın arkasındaki altın hale (P-6.12): 220 dp daire, noteBox'tan
/// ivory'nin saydamına radyal geçiş. Süstür; yerleşimi değiştirmez.
class PiggyHalo extends StatelessWidget {
  const PiggyHalo({super.key});

  static const size = 220.0;

  static const gradient = RadialGradient(
    colors: [Palette.noteBox, Palette.noteBox, Color(0x00fcf9f6)],
    stops: [0, .55, .72],
  );

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: gradient),
        ),
      ),
    ),
  );
}
