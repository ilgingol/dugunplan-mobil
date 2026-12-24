import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../budget/presentation/widgets/piggy_bank.dart';

// Çizimin iç tonları (P-7.5); Palette'e eklenmez.
const _shadow = Color(0xffe8dfd6);
const _inner = Color(0xfff6ead8);
const _paper = Color(0xfffffdf9);
const _lineSoft = Color(0xffe8d6bd);
const _front = Color(0xfffffaf2);
const _flapClosed = Color(0xfffff6ea);
const _flapOpen = Color(0xfffbf1e2);
const _gold = Palette.gold;
const _lineGold = Palette.catInvitation;

// P-7.5'teki kalp yollarının "s" komutu svgPath'te yoktur; aynı eğri, "s"nin
// yansıttığı denetim noktası yazılarak "c" ile çizilir (şekil aynıdır).
final _heart = svgPath(
  'M92 58c0-6 8-9 13-2c5-7 13-4 13 2c0 8-13 15-13 15c0 0-13-7-13-15z',
);
final _frontPath = svgPath(
  'M38 78 L105 122 L172 78 L172 160 Q172 164 168 164 L42 164 Q38 164 38 '
  '160 Z',
);
final _sealHeart = svgPath(
  'M99 120c0-3 4-5 6-1c2-4 6-2 6 1c0 4-6 7-6 7c0 0-6-3-6-7z',
);
final _stars = [
  (
    svgPath('M30 40q1.7 6.3 8 8q-6.3 1.7-8 8q-1.7-6.3-8-8q6.3-1.7 8-8z'),
    const Offset(30, 48),
    _gold,
  ),
  (
    svgPath(
      'M182 25.6q1.4 5 6.4 6.4q-5 1.4-6.4 6.4q-1.4-5-6.4-6.4q5-1.4 6.4-6.4z',
    ),
    const Offset(182, 32),
    _gold,
  ),
  (
    svgPath(
      'M188 111.2q1 3.8 4.8 4.8q-3.8 1-4.8 4.8q-1-3.8-4.8-4.8q3.8-1 4.8-4.8z',
    ),
    const Offset(188, 116),
    _lineGold,
  ),
];

/// Boş davetli görünümündeki zarf (P-7.5): 210×190 birimlik alan.
///
/// [flap] kapağın easeOut uygulanmış açılışı (0 kapalı, 1 açık); [card]
/// kartın yükselişi (0 aşağıda, 1 yerinde); [stars] her yıldızın belirmesi.
class EnvelopePainter extends CustomPainter {
  const EnvelopePainter({
    this.flap = 1,
    this.card = 1,
    this.stars = const [1, 1, 1],
  });

  final double flap;
  final double card;
  final List<double> stars;

  static const width = 210.0;
  static const height = 190.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / width, size.height / height);
    canvas
      ..save()
      ..translate(
        (size.width - width * scale) / 2,
        (size.height - height * scale) / 2,
      )
      ..scale(scale);
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Paint fill(Color c) => Paint()..color = c;

    final open = flap >= .5;
    final tipY = 122 - (122 - 40) * flap.clamp(0.0, 1.0);
    final flapPath = Path()
      ..moveTo(38, 78)
      ..lineTo(105, tipY)
      ..lineTo(172, 78)
      ..close();
    void drawFlap() => canvas
      ..drawPath(flapPath, fill(open ? _flapOpen : _flapClosed))
      ..drawPath(flapPath, stroke(_gold, 2.2));
    void drawSeal(double y) => canvas
      ..drawCircle(Offset(105, y), 13, fill(Palette.burgundy))
      ..save()
      ..translate(0, y - 122)
      ..drawPath(_sealHeart, fill(Palette.chipBox))
      ..restore();

    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(105, 172), width: 132, height: 14),
        fill(_shadow),
      )
      ..drawRect(const Rect.fromLTRB(38, 78, 172, 160), fill(_inner));
    if (open) drawFlap();

    final cardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(52, 30, 106, 82),
      const Radius.circular(6),
    );
    canvas
      ..save()
      ..translate(0, 46 * (1 - card.clamp(0.0, 1.0)))
      ..drawRRect(cardRect, fill(_paper))
      ..drawRRect(cardRect, stroke(_gold, 2))
      ..drawPath(_heart, stroke(Palette.burgundy, 2))
      ..drawLine(
        const Offset(80, 86),
        const Offset(130, 86),
        stroke(_lineGold, 2),
      )
      ..drawLine(
        const Offset(88, 96),
        const Offset(122, 96),
        stroke(_lineSoft, 2),
      )
      ..restore();

    canvas
      ..drawPath(_frontPath, fill(_front))
      ..drawPath(_frontPath, stroke(_gold, 2.2))
      ..drawLine(
        const Offset(38, 160),
        const Offset(92, 116),
        stroke(_lineGold, 1.8),
      )
      ..drawLine(
        const Offset(172, 160),
        const Offset(118, 116),
        stroke(_lineGold, 1.8),
      );
    if (open) {
      drawSeal(122);
    } else {
      drawFlap();
      drawSeal(tipY);
    }

    for (var k = 0; k < _stars.length; k++) {
      final t = stars[k].clamp(0.0, 1.0);
      if (t == 0) continue;
      final (path, c, color) = _stars[k];
      final s = .3 + .7 * t;
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..scale(s)
        ..translate(-c.dx, -c.dy)
        ..drawPath(path, fill(color.withValues(alpha: t)))
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(EnvelopePainter old) =>
      old.flap != flap ||
      old.card != card ||
      old.stars.length != stars.length ||
      [for (var i = 0; i < stars.length; i++) old.stars[i] != stars[i]]
          .any((d) => d);
}

/// Zarf ve kendi 650 ms'lik açılışı (P-7.5). Açılış, sayfada ilk kez
/// göründüğü karede bir kez oynar; [played] sayfanın bayrağıdır. Animasyon
/// azaltmada son hâlidir.
class Envelope extends StatefulWidget {
  const Envelope({super.key, required this.played});

  final ValueNotifier<bool> played;

  @override
  State<Envelope> createState() => _EnvelopeState();
}

class _EnvelopeState extends State<Envelope>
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
        constraints: const BoxConstraints(maxWidth: EnvelopePainter.width),
        child: AspectRatio(
          aspectRatio: EnvelopePainter.width / EnvelopePainter.height,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final ms = _c.value * 650;
              return CustomPaint(
                painter: EnvelopePainter(
                  flap: Curves.easeOut.transform(_phase(ms, 100, 160)),
                  card: Curves.easeOut.transform(_phase(ms, 230, 300)),
                  stars: [
                    for (final start in const [380.0, 440.0, 500.0])
                      Curves.easeOut.transform(_phase(ms, start, 150)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
