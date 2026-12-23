import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../domain/event_rules.dart';

/// Park–Miller üreteci (P-4.7): docs/ekranlar/P04-kapak.js'teki R ile aynı dizi.
class CoverRandom {
  CoverRandom(int seed) : _x = seed;

  int _x;

  double next() {
    _x = (_x * 16807) % 2147483647;
    return (_x - 1) / 2147483646;
  }
}

/// JS'teki toFixed(n) karşılığı: n basamağa yuvarlar.
double _fixed(num value, int digits) {
  final scale = math.pow(10, digits);
  return (value * scale).round() / scale;
}

double _f1(num value) => _fixed(value, 1);

/// Görünüm pencereleri (600×400 birimlik düzlemde x, y, genişlik, yükseklik).
enum CoverWindow {
  /// Büyük kart, önizleme ve düğün bilgileri kartı (JS: ban).
  banner(Rect.fromLTWH(0, 115, 600, 240)),

  /// Küçük kapak (JS: th).
  thumb(Rect.fromLTWH(330, 120, 240, 280)),

  /// Boş liste kemeri (JS: kemer).
  arch(Rect.fromLTWH(330, 110, 240, 290)),

  /// Tam düzlem; yalnız altın görüntü testinde (JS: big).
  full(Rect.fromLTWH(0, 0, 600, 400));

  const CoverWindow(this.rect);

  final Rect rect;
}

class _Colors {
  const _Colors({
    required this.sky,
    required this.sun,
    required this.sunRadius,
    required this.sc,
    required this.glow,
    required this.far,
    required this.mid,
    required this.near,
    required this.water,
    required this.f0,
    required this.f1,
    required this.flowers,
    required this.arch,
  });

  final List<Color> sky;
  final Offset sun;
  final double sunRadius;
  final Color sc;
  final Color glow;
  final Color far;
  final Color mid;
  final Color near;
  final List<Color> water;
  final Color f0;
  final Color f1;
  final List<Color> flowers;
  final Color arch;

  /// P-5.7: ışığın alanları bu paletin üzerine yazılır (JS: pal(s, v)).
  _Colors over(_Light o) => _Colors(
    sky: o.sky,
    sun: o.sun,
    sunRadius: o.sunRadius,
    sc: o.sc,
    glow: o.glow,
    far: o.far,
    mid: o.mid,
    near: o.near,
    water: o.water,
    f0: o.f0 ?? f0,
    f1: o.f1 ?? f1,
    flowers: flowers,
    arch: arch,
  );
}

/// P05-kapak.js V tablosundaki bir ışığın alanları; f0 ve f1 yalnız gecede.
class _Light {
  const _Light({
    required this.sky,
    required this.sun,
    required this.sunRadius,
    required this.sc,
    required this.glow,
    required this.far,
    required this.mid,
    required this.near,
    required this.water,
    this.f0,
    this.f1,
  });

  final List<Color> sky;
  final Offset sun;
  final double sunRadius;
  final Color sc;
  final Color glow;
  final Color far;
  final Color mid;
  final Color near;
  final List<Color> water;
  final Color? f0;
  final Color? f1;
}

const _white = Color(0xFFFFFFFF);

const _palettes = {
  Season.spring: _Colors(
    sky: [Color(0xFFF2BFCB), Color(0xFFFAD9D6), Color(0xFFFDF0E3)],
    sun: Offset(430, 150),
    sunRadius: 28,
    sc: Color(0xFFFFF8EC),
    glow: Color(0xFFFFE3E6),
    far: Color(0xFFCDB9CC),
    mid: Color(0xFFAFC39A),
    near: Color(0xFF94B27F),
    water: [Color(0xFFEACFD6), Color(0xFFA9BCC4)],
    f0: Color(0xFF5E7C4A),
    f1: Color(0xFF6E8E58),
    flowers: [Color(0xFFF29FB5), Color(0xFFFFFFFF), Color(0xFFF7C4D2)],
    arch: Color(0xFFFFFFFF),
  ),
  Season.summer: _Colors(
    sky: [Color(0xFFE5A39D), Color(0xFFF7C6A2), Color(0xFFFFE5BA)],
    sun: Offset(400, 192),
    sunRadius: 32,
    sc: Color(0xFFFFF3D6),
    glow: Color(0xFFFFD6A3),
    far: Color(0xFFC88E90),
    mid: Color(0xFFA66A75),
    near: Color(0xFF8C5060),
    water: [Color(0xFFF1B78F), Color(0xFF8A5865)],
    f0: Color(0xFF55243A),
    f1: Color(0xFF6A3246),
    flowers: [Color(0xFFF7E6D6), Color(0xFFE89FA7), Color(0xFFFFFFFF)],
    arch: Color(0xFFFBEFE6),
  ),
  Season.autumn: _Colors(
    sky: [Color(0xFFD58A69), Color(0xFFECB688), Color(0xFFF8DCB3)],
    sun: Offset(380, 190),
    sunRadius: 30,
    sc: Color(0xFFFFEBC0),
    glow: Color(0xFFFFC88C),
    far: Color(0xFFB98472),
    mid: Color(0xFF9C5C44),
    near: Color(0xFF804631),
    water: [Color(0xFFE3AE80), Color(0xFF784838)],
    f0: Color(0xFF57281F),
    f1: Color(0xFF6B3425),
    flowers: [Color(0xFFE8964A), Color(0xFFC4552F), Color(0xFFF2C36B)],
    arch: Color(0xFFFBEBDD),
  ),
  Season.winter: _Colors(
    sky: [Color(0xFFA7A1C3), Color(0xFFCEC5DD), Color(0xFFEEE8F2)],
    sun: Offset(420, 168),
    sunRadius: 26,
    sc: Color(0xFFFFFFFF),
    glow: Color(0xFFFFFFFF),
    far: Color(0xFFBCB5D1),
    mid: Color(0xFF8D85A9),
    near: Color(0xFF716990),
    water: [Color(0xFFDCD6E8), Color(0xFF9A93B5)],
    f0: Color(0xFFEFEBF4),
    f1: Color(0xFFE0DAE9),
    flowers: [Color(0xFFB23A48), Color(0xFFFFFFFF), Color(0xFFC9505C)],
    arch: Color(0xFF5C4A66),
  ),
};

/// P-5.7 sabah (JS: sabah) ve gece (JS: gece) ışıkları; akşamüstü P04
/// paletinin kendisidir.
const _lights = {
  CoverLight.morning: {
    Season.spring: _Light(
      sky: [Color(0xFFBFD6E8), Color(0xFFE3EAF0), Color(0xFFFBF1E8)],
      sun: Offset(170, 120),
      sunRadius: 22,
      sc: Color(0xFFFFFDF5),
      glow: Color(0xFFFFFFFF),
      far: Color(0xFFB9C3D6),
      mid: Color(0xFFA9C49A),
      near: Color(0xFF8FB27C),
      water: [Color(0xFFD7E4EC), Color(0xFF9DB6C2)],
    ),
    Season.summer: _Light(
      sky: [Color(0xFFA9CFE6), Color(0xFFDCEBF0), Color(0xFFFFF4DE)],
      sun: Offset(180, 110),
      sunRadius: 24,
      sc: Color(0xFFFFFDF2),
      glow: Color(0xFFFFF6DA),
      far: Color(0xFFAFB7CF),
      mid: Color(0xFF9C8494),
      near: Color(0xFF86677A),
      water: [Color(0xFFCFE2EA), Color(0xFF7E8FA6)],
    ),
    Season.autumn: _Light(
      sky: [Color(0xFFC9D6E0), Color(0xFFECE6DC), Color(0xFFFBEBD3)],
      sun: Offset(170, 120),
      sunRadius: 22,
      sc: Color(0xFFFFF9EC),
      glow: Color(0xFFFFF0D6),
      far: Color(0xFFB7B2B8),
      mid: Color(0xFFA87455),
      near: Color(0xFF8B5A3E),
      water: [Color(0xFFD9DFE2), Color(0xFF8D8E95)],
    ),
    Season.winter: _Light(
      sky: [Color(0xFFC3D7EA), Color(0xFFE4EDF5), Color(0xFFFAFBFD)],
      sun: Offset(180, 118),
      sunRadius: 22,
      sc: Color(0xFFFFFFFF),
      glow: Color(0xFFFFFFFF),
      far: Color(0xFFC6CEE0),
      mid: Color(0xFF93A0BC),
      near: Color(0xFF7A87A6),
      water: [Color(0xFFE1E9F2), Color(0xFF9AAAC2)],
    ),
  },
  CoverLight.night: {
    Season.spring: _Light(
      sky: [Color(0xFF1E2340), Color(0xFF3A3A62), Color(0xFF6B5A7E)],
      sun: Offset(440, 104),
      sunRadius: 17,
      sc: Color(0xFFF6F1E1),
      glow: Color(0xFFB9B6E0),
      far: Color(0xFF4A4766),
      mid: Color(0xFF3E5240),
      near: Color(0xFF344A37),
      water: [Color(0xFF4A4870), Color(0xFF1E2240)],
      f0: Color(0xFF2C3A28),
      f1: Color(0xFF33452F),
    ),
    Season.summer: _Light(
      sky: [Color(0xFF1B1E3A), Color(0xFF2F2F57), Color(0xFF5B4B72)],
      sun: Offset(430, 100),
      sunRadius: 17,
      sc: Color(0xFFF5F0E0),
      glow: Color(0xFFA9A4D6),
      far: Color(0xFF46405E),
      mid: Color(0xFF3B2E45),
      near: Color(0xFF33263D),
      water: [Color(0xFF3F3D66), Color(0xFF191B36)],
      f0: Color(0xFF2A1622),
      f1: Color(0xFF331C2A),
    ),
    Season.autumn: _Light(
      sky: [Color(0xFF1F1C35), Color(0xFF3A2F4F), Color(0xFF6A4D5E)],
      sun: Offset(420, 104),
      sunRadius: 17,
      sc: Color(0xFFF6EEDD),
      glow: Color(0xFFB4A6CC),
      far: Color(0xFF4C3F55),
      mid: Color(0xFF3F2C2A),
      near: Color(0xFF352420),
      water: [Color(0xFF463C5E), Color(0xFF1D1A30)],
      f0: Color(0xFF2A1612),
      f1: Color(0xFF33201A),
    ),
    Season.winter: _Light(
      sky: [Color(0xFF141A33), Color(0xFF26305A), Color(0xFF4E5A86)],
      sun: Offset(430, 100),
      sunRadius: 17,
      sc: Color(0xFFF4F6FF),
      glow: Color(0xFFA8B6E8),
      far: Color(0xFF5A6488),
      mid: Color(0xFF3E4870),
      near: Color(0xFF343D62),
      water: [Color(0xFF3B4774), Color(0xFF161C38)],
      f0: Color(0xFFC9CFE6),
      f1: Color(0xFFB7BEDA),
    ),
  },
};

_Colors _paletteOf(Season s, CoverLight light) {
  final base = _palettes[s]!;
  final o = _lights[light]?[s];
  return o == null ? base : base.over(o);
}

Paint _fill(Color color, {double opacity = 1, double blur = 0}) {
  final paint = Paint()
    ..style = PaintingStyle.fill
    ..color = color.withValues(alpha: color.a * opacity);
  if (blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
  return paint;
}

Paint _stroke(
  Color color,
  double width, {
  double opacity = 1,
  bool round = false,
}) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
  ..color = color.withValues(alpha: color.a * opacity);

/// Grup opaklığı: içindekiler tek katman olarak çizilir.
void _group(Canvas canvas, double opacity, void Function() draw) {
  canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
  draw();
  canvas.restore();
}

void _ellipse(
  Canvas canvas,
  double cx,
  double cy,
  double rx,
  double ry,
  Paint p,
) => canvas.drawOval(
  Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
  p,
);

Path _polygon(List<num> xy) {
  final path = Path()..moveTo(xy[0].toDouble(), xy[1].toDouble());
  for (var i = 2; i < xy.length; i += 2) {
    path.lineTo(xy[i].toDouble(), xy[i + 1].toDouble());
  }
  return path..close();
}

/// Servi: iki kübik eğri.
void _cypress(Canvas canvas, double x, double b, double h, Color c) {
  final path = Path()
    ..moveTo(x, b)
    ..cubicTo(x - 13, _f1(b - h * .35), x - 8, _f1(b - h * .8), x, b - h)
    ..cubicTo(x + 8, _f1(b - h * .8), x + 13, _f1(b - h * .35), x, b)
    ..close();
  canvas.drawPath(path, _fill(c));
}

/// Çam: üç üçgen, gövde, beyaz tepe ve kar çizgisi.
void _pine(Canvas canvas, double x, double b, double h, Color c) {
  final w = h * .36;
  for (final t in const [
    [1.0, .62, .6],
    [.8, .36, .8],
    [.56, .08, 1.0],
  ]) {
    canvas.drawPath(
      _polygon([
        x,
        _f1(b - h * t[0]),
        _f1(x + w * t[2]),
        _f1(b - h * t[1]),
        _f1(x - w * t[2]),
        _f1(b - h * t[1]),
      ]),
      _fill(c),
    );
  }
  canvas.drawRect(
    Rect.fromLTWH(x - 2, _f1(b - h * .1), 4, _f1(h * .1)),
    _fill(c),
  );
  canvas.drawPath(
    _polygon([
      x,
      b - h,
      _f1(x + w * .24),
      _f1(b - h * .85),
      _f1(x - w * .24),
      _f1(b - h * .85),
    ]),
    _fill(_white),
  );
  canvas.drawPath(
    Path()
      ..moveTo(_f1(x - w * .5), _f1(b - h * .38))
      ..relativeQuadraticBezierTo(_f1(w * .5), -4, _f1(w), 0),
    _stroke(_white, 2, opacity: .85, round: true),
  );
}

/// Yuvarlak ağaç: gövde ve üç daire.
void _roundTree(
  Canvas canvas,
  double x,
  double b,
  double h,
  List<Color> cs,
  Color trunk,
) {
  final r = h * .32;
  canvas.drawPath(
    Path()
      ..moveTo(x, b)
      ..lineTo(x, _f1(b - h * .55)),
    _stroke(trunk, 4),
  );
  canvas.drawCircle(
    Offset(_f1(x - r * .5), _f1(b - h * .62)),
    _f1(r),
    _fill(cs[0]),
  );
  canvas.drawCircle(
    Offset(_f1(x + r * .55), _f1(b - h * .66)),
    _f1(r * .9),
    _fill(cs[1]),
  );
  canvas.drawCircle(Offset(x, _f1(b - h * .85)), _f1(r * .85), _fill(cs[2]));
}

/// Çiçek açmış ağaç: iki dallı gövde ve dokuz daire.
void _blossom(Canvas canvas, double x, double b, double h) {
  canvas.drawPath(
    Path()
      ..moveTo(x, b)
      ..cubicTo(
        x - 2,
        _f1(b - h * .25),
        x + 4,
        _f1(b - h * .4),
        x - 4,
        _f1(b - h * .6),
      )
      ..moveTo(x + 1, _f1(b - h * .35))
      ..cubicTo(
        x + 10,
        _f1(b - h * .42),
        x + 16,
        _f1(b - h * .5),
        x + 20,
        _f1(b - h * .6),
      ),
    _stroke(const Color(0xFF6B4A3A), 4, round: true),
  );
  final cy = b - h * .68;
  const cs = [Color(0xFFF3B4C4), Color(0xFFF8CDD8), Color(0xFFEC9DB2)];
  for (final q in const [
    [-30, -6, 18, 0],
    [-12, -24, 20, 1],
    [12, -20, 22, 2],
    [30, -4, 18, 0],
    [-20, 10, 16, 1],
    [6, 6, 20, 0],
    [26, 14, 14, 1],
    [-36, 14, 12, 2],
    [0, -36, 14, 2],
  ]) {
    canvas.drawCircle(
      Offset(x + q[0], _f1(cy + q[1])),
      q[2].toDouble(),
      _fill(cs[q[3]]),
    );
  }
}

/// Düğün kemeri: direkler, yarım çember, tül ve çiçekler.
void _archFlowers(Canvas canvas, _Colors p, Season s) {
  canvas.drawPath(
    Path()
      ..moveTo(490, 346)
      ..lineTo(490, 284)
      ..arcToPoint(
        const Offset(550, 284),
        radius: const Radius.circular(30),
        clockwise: true,
      )
      ..lineTo(550, 338),
    _stroke(p.arch, 3.6, round: true),
  );
  canvas.drawPath(
    Path()
      ..moveTo(492, 281)
      ..quadraticBezierTo(520, 302, 548, 281),
    _stroke(_white, 2.2, opacity: .7),
  );
  final leaf = switch (s) {
    Season.winter => const Color(0xFF4C6B5A),
    Season.autumn => const Color(0xFF7A5A2E),
    _ => const Color(0xFF6E8E58),
  };
  const spots = [
    [490.0, 284.0],
    [494.0, 269.0],
    [505.0, 258.0],
    [520.0, 254.0],
    [535.0, 258.0],
    [546.0, 269.0],
    [550.0, 284.0],
    [490.0, 298.0],
    [550.0, 298.0],
    [490.0, 312.0],
    [550.0, 314.0],
  ];
  for (var j = 0; j < spots.length; j++) {
    final q = spots[j];
    canvas.drawCircle(Offset(q[0] + 2, q[1] + 2), 5, _fill(leaf));
    canvas.drawCircle(
      Offset(q[0], q[1]),
      j.isOdd ? 3.6 : 4.6,
      _fill(p.flowers[j % 3]),
    );
  }
  canvas.drawCircle(const Offset(483, 344), 7, _fill(leaf));
  canvas.drawCircle(const Offset(482, 341), 4, _fill(p.flowers[0]));
  canvas.drawCircle(const Offset(557, 336), 7, _fill(leaf));
  canvas.drawCircle(const Offset(558, 333), 4, _fill(p.flowers[1]));
}

/// Mevsime özgü uçuşanlar: kar, yaprak veya kuşlar.
void _particles(Canvas canvas, Season s, int si) {
  final r = CoverRandom((si + 1) * 977 + 13);
  switch (s) {
    case Season.winter:
      for (var j = 0; j < 70; j++) {
        final cx = _f1(r.next() * 600);
        final cy = _f1(r.next() * 400);
        final radius = _f1(0.8 + r.next() * 1.8);
        final opacity = _fixed(0.55 + r.next() * 0.4, 2);
        canvas.drawCircle(
          Offset(cx, cy),
          radius,
          _fill(_white, opacity: opacity),
        );
      }
    case Season.spring || Season.autumn:
      final spring = s == Season.spring;
      final cs = spring
          ? const [Color(0xFFF4A9BC), Color(0xFFFBD3DD), Color(0xFFEE8FA8)]
          : const [Color(0xFFE07B3A), Color(0xFFC4552F), Color(0xFFEBA94E)];
      final n = spring ? 26 : 20;
      final size = spring ? 1.0 : 1.6;
      for (var j = 0; j < n; j++) {
        final x = _f1(r.next() * 600);
        final y = _f1(40 + r.next() * 300);
        final angle = _fixed(r.next() * 180, 0);
        canvas
          ..save()
          ..translate(x, y)
          ..rotate(angle * math.pi / 180);
        _ellipse(
          canvas,
          0,
          0,
          _f1(3.2 * size),
          _f1(1.6 * size),
          _fill(cs[j % 3], opacity: .9),
        );
        canvas.restore();
      }
    case Season.summer:
      final bird = _stroke(const Color(0xFF6A3246), 1.6, round: true);
      _group(canvas, .7, () {
        for (final q in const [
          [232.0, 118.0, 6.0, -5.0, 10.0, 4.0, -5.0, 10.0],
          [262.0, 104.0, 5.0, -4.0, 8.0, 3.0, -4.0, 8.0],
          [214.0, 134.0, 4.0, -3.0, 7.0, 3.0, -3.0, 7.0],
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(q[0], q[1])
              ..relativeQuadraticBezierTo(q[2], q[3], q[4], 0)
              ..relativeQuadraticBezierTo(q[5], q[6], q[7], 0),
            bird,
          );
        }
      });
  }
}

/// Bir mevsimin 600×400 birimlik kapağı; P05-kapak.js inner(s, v) ile aynı
/// sırada (1–15) çizer. evening P04 çiziminin kendisidir (P-5.7).
void paintCoverScene(
  Canvas canvas,
  Season s, [
  CoverLight light = CoverLight.evening,
]) {
  final night = light == CoverLight.night;
  final p = _paletteOf(s, light);
  final si = s.index;
  final sx = p.sun.dx;
  final sy = p.sun.dy;
  final sr = p.sunRadius;
  const plane = Rect.fromLTWH(0, 0, 600, 400);

  // 1. Gökyüzü ve güneş ışıltısı
  canvas.drawRect(
    plane,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(0, 400),
        p.sky,
        const [0, .55, 1],
      ),
  );
  canvas.drawRect(
    plane,
    Paint()
      ..shader = ui.Gradient.radial(
        p.sun,
        230,
        [
          p.glow.withValues(alpha: .95),
          p.glow.withValues(alpha: .45),
          p.glow.withValues(alpha: 0),
        ],
        const [0, .35, 1],
      ),
  );
  if (night) {
    final st = CoverRandom((si + 1) * 211 + 5);
    for (var j = 0; j < 55; j++) {
      final cx = _f1(st.next() * 600);
      final cy = _f1(st.next() * 190);
      final radius = _f1(0.6 + st.next() * 1.3);
      final opacity = _fixed(0.45 + st.next() * 0.5, 2);
      canvas.drawCircle(
        Offset(cx, cy),
        radius,
        _fill(_white, opacity: opacity),
      );
    }
  }

  // 2. Bulutlar (bulanıklık 7)
  _group(canvas, night ? .14 : (s == Season.winter ? .55 : .45), () {
    final cloud = _fill(_white, blur: 7);
    _ellipse(canvas, 120, 90, 90, 14, cloud);
    _ellipse(canvas, 170, 104, 60, 10, cloud);
    _ellipse(canvas, 500, 70, 70, 11, cloud);
    _ellipse(canvas, 300, 130, 50, 8, cloud);
  });

  // 3. Güneş: bulanık hale ve disk
  canvas.drawCircle(p.sun, _f1(sr * 1.7), _fill(p.sc, opacity: .4, blur: 7));
  canvas.drawCircle(p.sun, sr, _fill(p.sc));
  if (night) {
    const spot = Color(0xFF000000);
    canvas
      ..drawCircle(Offset(sx - 5, sy - 4), 4, _fill(spot, opacity: .06))
      ..drawCircle(Offset(sx + 6, sy + 5), 2.6, _fill(spot, opacity: .06));
  }

  // 4. Uzak dağlar (bulanıklık 1,9); kışta karlı tepeler
  if (s == Season.winter) {
    canvas.drawPath(
      _polygon(const [
        0, 236, 70, 196, 120, 222, 190, 160, 250, 214, 310, 186, 370, 222, //
        440, 170, 500, 210, 560, 182, 600, 206, 600, 262, 0, 262,
      ]),
      _fill(p.far, blur: 1.9),
    );
    final snow = _fill(_white, opacity: .92, blur: 1.9);
    for (final peak in const [
      [190.0, 160, 172, 178, 182, 176, 190, 184, 198, 175, 210, 179],
      [440.0, 170, 424, 186, 433, 184, 441, 191, 449, 183, 458, 186],
      [310.0, 186, 298, 197, 306, 196, 311, 201, 316, 196, 322, 198],
      [70.0, 196, 58, 206, 66, 205, 71, 210, 76, 205, 82, 207],
      [560.0, 182, 548, 192, 556, 191, 561, 196, 566, 191, 572, 193],
    ]) {
      canvas.drawPath(_polygon(peak), snow);
    }
  } else {
    canvas.drawPath(
      Path()
        ..moveTo(0, 226)
        ..cubicTo(40, 208, 80, 198, 120, 212)
        ..cubicTo(160, 226, 200, 184, 250, 202)
        ..cubicTo(300, 220, 330, 220, 380, 198)
        ..cubicTo(430, 176, 470, 178, 520, 196)
        ..cubicTo(570, 214, 580, 212, 600, 204)
        ..lineTo(600, 262)
        ..lineTo(0, 262)
        ..close(),
      _fill(p.far, blur: 1.9),
    );
  }

  // 5. Ufuk sisi
  canvas.drawRect(
    const Rect.fromLTWH(0, 186, 600, 76),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 186),
        const Offset(0, 262),
        [p.sky[2].withValues(alpha: 0), p.sky[2].withValues(alpha: .45)],
      ),
  );

  // 6. Orta tepeler
  canvas.drawPath(
    Path()
      ..moveTo(0, 234)
      ..cubicTo(50, 220, 110, 224, 160, 240)
      ..cubicTo(210, 256, 240, 254, 300, 258)
      ..lineTo(0, 258)
      ..close(),
    _fill(p.mid),
  );
  canvas.drawPath(
    Path()
      ..moveTo(330, 258)
      ..cubicTo(400, 248, 470, 230, 530, 234)
      ..cubicTo(590, 238, 590, 244, 600, 242)
      ..lineTo(600, 258)
      ..close(),
    _fill(p.near),
  );

  // 7. Su ve güneşin su üstündeki parıltısı
  canvas.drawRect(
    const Rect.fromLTWH(0, 256, 600, 144),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 256),
        const Offset(0, 400),
        p.water,
      ),
  );
  _ellipse(canvas, sx, 262, 110, 9, _fill(p.sc, opacity: .45, blur: 7));

  // 8. Yansıma: 11 yumuşak çizgi
  final rr = CoverRandom((si + 1) * 31 + 7);
  for (var j = 0; j < 11; j++) {
    final w = sr * 2.2 * (1 - j * .07) * (0.7 + rr.next() * 0.6);
    final dx = (rr.next() - .5) * 10;
    canvas.drawRRect(
      RRect.fromRectXY(
        Rect.fromLTWH(_f1(sx - w / 2 + dx), 261.0 + j * 10, _f1(w), 3),
        1.5,
        1.5,
      ),
      _fill(p.sc, opacity: _fixed(0.95 - j * 0.07, 2), blur: 1.9),
    );
  }
  _group(canvas, .35, () {
    final line = _fill(_white);
    canvas
      ..drawRect(const Rect.fromLTWH(80, 276, 40, 1.4), line)
      ..drawRect(const Rect.fromLTWH(150, 290, 26, 1.4), line)
      ..drawRect(const Rect.fromLTWH(250, 270, 34, 1.4), line)
      ..drawRect(const Rect.fromLTWH(460, 300, 30, 1.4), line)
      ..drawRect(const Rect.fromLTWH(300, 318, 22, 1.4), line);
  });

  // 9. Sandal (kış hariç)
  if (s != Season.winter) {
    canvas.drawPath(
      _polygon(const [268, 314, 312, 314, 305, 321, 275, 321]),
      _fill(p.f0),
    );
    canvas.drawLine(
      const Offset(275, 323),
      const Offset(305, 323),
      _stroke(p.sc, 1.2, opacity: .5),
    );
  }

  // 10. Sol kıyı ve kenar ışığı
  final shore = Path()
    ..moveTo(0, 296)
    ..cubicTo(70, 290, 140, 312, 180, 344)
    ..cubicTo(220, 376, 240, 396, 250, 400);
  canvas.drawPath(
    Path.from(shore)
      ..lineTo(0, 400)
      ..close(),
    _fill(p.f0),
  );
  canvas.drawPath(shore, _stroke(p.sky[2], 2, opacity: .35));

  // 11. Ağaçlar
  switch (s) {
    case Season.spring:
      _blossom(canvas, 70, 300, 120);
      _cypress(canvas, 130, 312, 70, const Color(0xFF55713F));
    case Season.summer:
      _cypress(canvas, 26, 300, 84, p.f0);
      _cypress(canvas, 50, 302, 124, p.f0);
      _cypress(canvas, 76, 306, 94, const Color(0xFF6E3446));
    case Season.autumn:
      _cypress(canvas, 22, 298, 86, p.f0);
      _roundTree(canvas, 60, 302, 100, const [
        Color(0xFFD9773B),
        Color(0xFFB9502F),
        Color(0xFFE9A24C),
      ], const Color(0xFF4A241B));
      _roundTree(canvas, 110, 312, 76, const [
        Color(0xFFC4552F),
        Color(0xFFE3A14A),
        Color(0xFFD9773B),
      ], const Color(0xFF4A241B));
    case Season.winter:
      _pine(canvas, 36, 302, 112, const Color(0xFF3F3858));
      _pine(canvas, 72, 306, 88, const Color(0xFF4A4266));
      _pine(canvas, 108, 312, 66, const Color(0xFF3F3858));
  }

  // 12. Sağ tepe, kenar ışığı ve tepelerdeki çiçekler (kış hariç)
  final hill = Path()
    ..moveTo(360, 400)
    ..cubicTo(410, 356, 490, 338, 600, 332);
  canvas.drawPath(
    Path.from(hill)
      ..lineTo(600, 400)
      ..close(),
    _fill(p.f1),
  );
  canvas.drawPath(hill, _stroke(p.sky[2], 2, opacity: .35));
  if (s != Season.winter) {
    final fr = CoverRandom((si + 1) * 53 + 11);
    for (var j = 0; j < 46; j++) {
      final left = j.isOdd;
      final x = left ? fr.next() * 150 : 430 + fr.next() * 170;
      final yt = left ? 296 + math.max(0, x - 40) * .2 : 332 + (600 - x) * .27;
      final y = yt + 14 + fr.next() * (392 - yt - 14);
      final radius = _f1(1.4 + fr.next() * 1.2);
      canvas.drawCircle(
        Offset(_f1(x), _f1(y)),
        radius,
        _fill(p.flowers[j % 3], opacity: night ? .45 : .85),
      );
    }
  }

  // 13. Kemer ve uçuşanlar
  _archFlowers(canvas, p, s);
  if (!(night && s == Season.summer)) _particles(canvas, s, si);
  if (night) {
    final centers = [
      for (var j = 0; j <= 12; j++)
        Offset(
          _f1(520 - 36 * math.cos(math.pi * j / 12)),
          _f1(286 - 36 * math.sin(math.pi * j / 12)),
        ),
    ];
    final glow = _fill(const Color(0xFFFFE2A0), blur: 1.9);
    for (final c in centers) {
      canvas.drawCircle(c, 2.6, glow);
    }
    final bulb = _fill(const Color(0xFFFFF6DA));
    for (final c in centers) {
      canvas.drawCircle(c, 1.3, bulb);
    }
  }

  // 14. Doku: 600 nokta, sırayla beyaz ve siyah, opaklık 0,06
  final gr = CoverRandom((si + 1) * 131 + 7);
  final pale = _fill(_white, opacity: .06);
  final dark = _fill(const Color(0xFF000000), opacity: .06);
  for (var j = 0; j < 600; j++) {
    final cx = _f1(gr.next() * 600);
    final cy = _f1(gr.next() * 400);
    canvas.drawCircle(Offset(cx, cy), .8, j.isOdd ? dark : pale);
  }

  // 15. Kenar kararması
  const shade = Color(0xFF2A1420);
  canvas.drawRect(
    plane,
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(300, 200),
        380,
        [shade.withValues(alpha: 0), shade.withValues(alpha: .38)],
        const [.55, 1],
      ),
  );
}

/// Pencereyi kutuyu taşmadan dolduracak biçimde ölçekler, ortalar ve keser.
void _fitWindow(Canvas canvas, Rect box, Rect window) {
  final scale = math.max(box.width / window.width, box.height / window.height);
  canvas
    ..clipRect(box)
    ..translate(
      box.left + (box.width - window.width * scale) / 2 - window.left * scale,
      box.top + (box.height - window.height * scale) / 2 - window.top * scale,
    )
    ..scale(scale);
}

/// Mevsim kapağı (P-4.7, P-5.7). Süstür; [CoverImage] anlamsal ağaçtan
/// çıkarır.
class WeddingCover extends CustomPainter {
  const WeddingCover({
    required this.season,
    required this.window,
    this.light = CoverLight.evening,
  });

  final Season season;
  final CoverWindow window;
  final CoverLight light;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _fitWindow(canvas, Offset.zero & size, window.rect);
    paintCoverScene(canvas, season, light);
    canvas.restore();
  }

  @override
  bool shouldRepaint(WeddingCover oldDelegate) =>
      oldDelegate.season != season ||
      oldDelegate.window != window ||
      oldDelegate.light != light;
}

/// Kapağı verilen kutuya çizer; anlamsal ağaçta yoktur.
class CoverImage extends StatelessWidget {
  const CoverImage({
    super.key,
    required this.season,
    required this.window,
    this.light = CoverLight.evening,
  });

  final Season season;
  final CoverWindow window;
  final CoverLight light;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: WeddingCover(season: season, window: window, light: light),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

Path _archOutline() => Path()
  ..moveTo(80, 176)
  ..lineTo(80, 88)
  ..relativeArcToPoint(
    const Offset(100, 0),
    radius: const Radius.circular(50),
    clockwise: true,
  )
  ..relativeLineTo(0, 88)
  ..close();

/// Boş liste kemerli çizimi (P04-kapak.js arch): 260×200 birimlik düzlem.
class ArchPainter extends CustomPainter {
  const ArchPainter();

  static const _gold = Color(0xFFB88B4C);
  static const _burgundy = Color(0xFF652E42);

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
    final outline = _archOutline();
    canvas
      ..save()
      ..clipPath(outline);
    _fitWindow(
      canvas,
      const Rect.fromLTWH(80, 38, 100, 138),
      CoverWindow.arch.rect,
    );
    paintCoverScene(canvas, Season.summer);
    canvas.restore();
    canvas.drawPath(outline, _stroke(_gold, 1.2));
    canvas.drawCircle(const Offset(130, 176), 19, _fill(_white));
    canvas.drawCircle(const Offset(130, 176), 19, _stroke(_gold, 1.2));
    canvas.drawCircle(const Offset(125, 176), 7, _stroke(_burgundy, 1.8));
    canvas.drawCircle(const Offset(135, 176), 7, _stroke(_gold, 1.8));
    final star = _fill(_gold);
    // M130 18q1.5 6 6 7q-4.5 1-6 7q-1.5-6-6-7q4.5-1 6-7z
    canvas.drawPath(
      Path()
        ..moveTo(130, 18)
        ..relativeQuadraticBezierTo(1.5, 6, 6, 7)
        ..relativeQuadraticBezierTo(-4.5, 1, -6, 7)
        ..relativeQuadraticBezierTo(-1.5, -6, -6, -7)
        ..relativeQuadraticBezierTo(4.5, -1, 6, -7)
        ..close(),
      star,
    );
    // M204 70q1 4 4 5q-3 1-4 5q-1-4-4-5q3-1 4-5z ve M56 130 aynı biçim
    for (final o in const [Offset(204, 70), Offset(56, 130)]) {
      canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..relativeQuadraticBezierTo(1, 4, 4, 5)
          ..relativeQuadraticBezierTo(-3, 1, -4, 5)
          ..relativeQuadraticBezierTo(-1, -4, -4, -5)
          ..relativeQuadraticBezierTo(3, -1, 4, -5)
          ..close(),
        star,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ArchPainter oldDelegate) => false;
}
