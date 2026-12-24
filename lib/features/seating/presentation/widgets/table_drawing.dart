import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../budget/presentation/widgets/piggy_bank.dart';

// Çizimin iç tonları (P-8.5); Palette'e eklenmez.
const _seatEmpty = Color(0xfffffdfb);
const _lineEmpty = Color(0xffd6c9cd);
const _backEmpty = Color(0xffefe6e8);
const _cloth = Color(0xfffffaf3);
const _ring = Color(0xffead9bd);
const _plateRing = Color(0xffefe2cf);
const _petal = Color(0xffecd3b0);
const _stem = Color(0xff8fa37a);
const _haloShadow = Color(0xffe8dfd6);

double _rad(double deg) => deg * math.pi / 180;

/// Tek sandalye (P-8.5): (0,0) merkezli, arkalık +y yönünde. Çağıran
/// tuvali sandalyenin yerine taşır ve döndürür.
void paintChair(
  Canvas canvas,
  double w, {
  required bool filled,
  double fill = 1,
}) {
  final h = 0.78 * w;
  final b = 0.3 * w;
  final t = filled ? fill : 0.0;
  final seatFill = Color.lerp(_seatEmpty, Palette.heroTop, t)!;
  final seatLine = Color.lerp(_lineEmpty, Palette.burgundy, t)!;
  final backFill = Color.lerp(_backEmpty, Palette.heroBottom, t)!;
  final backLine = Color.lerp(_lineEmpty, Palette.heroBottom, t)!;

  final back = RRect.fromRectAndRadius(
    Rect.fromLTWH(-0.58 * w, h / 2 - 0.2 * b, 1.16 * w, b),
    Radius.circular(b / 2),
  );
  final seat = RRect.fromRectAndRadius(
    Rect.fromLTWH(-w / 2, -h / 2, w, h),
    Radius.circular(0.22 * w),
  );
  canvas
    ..drawRRect(seat, Paint()..color = seatFill)
    ..drawRRect(
      seat,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = seatLine,
    )
    ..drawRRect(back, Paint()..color = backFill)
    ..drawRRect(
      back,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = backLine,
    );
}

/// Kesikli halka: 2 dolu, 3 boş birim.
void _dashedCircle(Canvas canvas, Offset c, double r, double width) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = _ring;
  final circumference = 2 * math.pi * r;
  final count = (circumference / 5).floor();
  if (count == 0) return;
  final step = 2 * math.pi / count;
  final dash = step * 2 / 5;
  final rect = Rect.fromCircle(center: c, radius: r);
  for (var i = 0; i < count; i++) {
    canvas.drawArc(rect, i * step, dash, false, paint);
  }
}

/// Ortadaki çiçek (P-8.5); k ölçek birimidir.
void paintFlower(Canvas canvas, Offset c, double k) {
  final petal = Paint()..color = _petal;
  for (var i = 0; i < 5; i++) {
    final a = _rad(-90 + 72.0 * i);
    canvas.drawCircle(
      c + Offset(math.cos(a), math.sin(a)) * 4.2 * k,
      3.3 * k,
      petal,
    );
  }
  final start = c + Offset(-9 * k, 5 * k);
  final stem = Path()
    ..moveTo(start.dx, start.dy)
    ..relativeQuadraticBezierTo(4 * k, -5 * k, 8 * k, -k);
  canvas
    ..drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * k
        ..strokeCap = StrokeCap.round
        ..color = _stem,
    )
    ..drawCircle(c, 2.8 * k, Paint()..color = Palette.burgundy);
}

/// Masa çizimi (P-8.5): yuvarlak masa ve çevresinde [capacity] sandalye;
/// ilk [filled] sandalye üstten saat yönünde doludur.
class TablePainter extends CustomPainter {
  const TablePainter({
    required this.capacity,
    required this.filled,
    required this.detail,
    this.fill = 1,
  });

  final int capacity;
  final int filled;
  final bool detail;
  final double fill;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    final c = Offset(s / 2, s / 2);
    final r = 0.29 * s;
    final rc = 0.405 * s;
    final n = math.max(capacity, 1);
    final w = math.min(0.13 * s, 2 * math.pi * rc / n * 0.62);

    for (var k = 0; k < capacity; k++) {
      final a = _rad(-90 + 360.0 * k / n);
      canvas
        ..save()
        ..translate(c.dx + rc * math.cos(a), c.dy + rc * math.sin(a))
        ..rotate(a - math.pi / 2);
      paintChair(canvas, w, filled: k < filled, fill: fill);
      canvas.restore();
    }

    canvas
      ..drawCircle(
        c + Offset(0, 0.012 * s),
        r + 1,
        Paint()..color = Palette.burgundy.withValues(alpha: .10),
      )
      ..drawCircle(c, r, Paint()..color = _cloth)
      ..drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = detail ? 2 : 1.6
          ..color = Palette.gold,
      );

    if (detail) {
      _dashedCircle(canvas, c, r - 0.035 * s, 1.2);
      final plate = Paint()..color = Colors.white.withValues(alpha: fill);
      final plateLine = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = Palette.catInvitation.withValues(alpha: fill);
      final plateRing = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = _plateRing.withValues(alpha: fill);
      final d = r - 0.085 * s;
      for (var k = 0; k < math.min(filled, capacity); k++) {
        final a = _rad(-90 + 360.0 * k / n);
        final p = c + Offset(math.cos(a), math.sin(a)) * d;
        canvas
          ..drawCircle(p, 0.046 * s, plate)
          ..drawCircle(p, 0.046 * s, plateLine)
          ..drawCircle(p, 0.026 * s, plateRing);
      }
      paintFlower(canvas, c, s / 105);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TablePainter old) =>
      old.capacity != capacity ||
      old.filled != filled ||
      old.detail != detail ||
      old.fill != fill;
}

/// Masa çizimi parçası; süstür.
class TableDrawing extends StatelessWidget {
  const TableDrawing({
    super.key,
    required this.capacity,
    required this.filled,
    required this.size,
    this.fill = 1,
  });

  final int capacity;
  final int filled;
  final double size;
  final double fill;

  bool get detail => size >= 90;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: TablePainter(
          capacity: capacity,
          filled: filled,
          detail: detail,
          fill: fill,
        ),
      ),
    ),
  );
}

final _star = svgPath(
  'M0 -8l2.5 5.5 5.5 2.5-5.5 2.5-2.5 5.5-2.5-5.5-5.5-2.5 5.5-2.5z',
);

/// Boş ekran çizimi (P-8.5): 210×190 birimlik alan.
class TableHaloPainter extends CustomPainter {
  const TableHaloPainter({
    this.table = 1,
    this.chairs = const [1, 1, 1, 1, 1, 1, 1, 1],
    this.stars = 1,
  });

  /// Masa ve gölgelerin ilerlemesi (0–1, eğri uygulanmış).
  final double table;

  /// Her sandalyenin ilerlemesi.
  final List<double> chairs;
  final double stars;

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

    const center = Offset(105, 95);
    // Masa ve gölgeler.
    canvas
      ..saveLayer(
        null,
        Paint()..color = Colors.black.withValues(alpha: table.clamp(0, 1)),
      )
      ..translate(center.dx, center.dy)
      ..scale(0.9 + 0.1 * table)
      ..translate(-center.dx, -center.dy)
      ..drawOval(
        Rect.fromCenter(center: const Offset(105, 182), width: 140, height: 12),
        Paint()..color = _haloShadow,
      )
      ..restore();

    for (var k = 0; k < 8; k++) {
      final t = chairs[k].clamp(0.0, 1.0);
      if (t <= 0) continue;
      final a = _rad(-90 + 45.0 * k);
      canvas
        ..saveLayer(null, Paint()..color = Colors.black.withValues(alpha: t))
        ..translate(105 + 64 * math.cos(a), 95 + 64 * math.sin(a))
        ..scale(0.4 + 0.6 * t)
        ..rotate(a - math.pi / 2);
      paintChair(canvas, 20, filled: k == 0 || k == 3 || k == 6);
      canvas.restore();
    }

    canvas
      ..saveLayer(
        null,
        Paint()..color = Colors.black.withValues(alpha: table.clamp(0, 1)),
      )
      ..translate(center.dx, center.dy)
      ..scale(0.9 + 0.1 * table)
      ..translate(-center.dx, -center.dy)
      ..drawCircle(
        const Offset(105, 97),
        45,
        Paint()..color = Palette.burgundy.withValues(alpha: .10),
      )
      ..drawCircle(center, 44, Paint()..color = _cloth)
      ..drawCircle(
        center,
        44,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = Palette.gold,
      );
    _dashedCircle(canvas, center, 38, 1.4);
    paintFlower(canvas, center, 1.7);
    canvas.restore();

    final st = stars.clamp(0.0, 1.0);
    if (st > 0) {
      for (final (p, s, color) in const [
        (Offset(22, 30), 1.0, Palette.gold),
        (Offset(190, 24), 0.8, Palette.gold),
        (Offset(194, 150), 0.6, Palette.catInvitation),
      ]) {
        canvas
          ..save()
          ..translate(p.dx, p.dy)
          ..scale(s * st);
        canvas.drawPath(_star, Paint()..color = color.withValues(alpha: st));
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TableHaloPainter old) =>
      old.table != table || old.stars != stars || old.chairs != chairs;
}

/// Boş ekran çizimi ve 650 ms'lik girişi (P-8.5); süstür. [played] sayfa
/// ömrü boyunca tutulur: boş görünüm yeniden gelirse oynamaz.
class TableHalo extends StatefulWidget {
  const TableHalo({super.key, required this.played});

  final ValueNotifier<bool> played;

  @override
  State<TableHalo> createState() => _TableHaloState();
}

class _TableHaloState extends State<TableHalo>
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
        constraints: const BoxConstraints(maxWidth: 210),
        child: AspectRatio(
          aspectRatio: TableHaloPainter.width / TableHaloPainter.height,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final ms = _c.value * 650;
              return CustomPaint(
                painter: TableHaloPainter(
                  table: Curves.easeOutCubic.transform(_phase(ms, 0, 195)),
                  chairs: [
                    for (var k = 0; k < 8; k++)
                      Curves.easeOutCubic.transform(
                        _phase(ms, 195 + 32.5 * k, 117),
                      ),
                  ],
                  stars: _phase(ms, 507, 98),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
