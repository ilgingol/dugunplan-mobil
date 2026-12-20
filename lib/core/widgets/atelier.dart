// P-1.4, P-3.5, P-5.4
import 'package:flutter/material.dart';

import '../theme/theme.dart';

class Monogram extends StatelessWidget {
  final String name;
  final double radius;
  const Monogram(this.name, {super.key, this.radius = 21});
  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty);
    final letters = words
        .take(2)
        .map((s) => s.characters.first.replaceAll('i', 'İ').toUpperCase())
        .join();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.gold,
      child: CircleAvatar(
        radius: radius - 1.2,
        backgroundColor: AppColors.blush,
        child: letters.isEmpty
            ? const Icon(Icons.person_outline)
            : Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  child: Text(
                    letters,
                    style: AppTypography.serif(radius * .69),
                  ),
                ),
              ),
      ),
    );
  }
}

// P-1.5 — Ölçeklenebilir DP imzası.
class Signature extends StatelessWidget {
  final bool light;
  const Signature({super.key, this.light = false});
  @override
  Widget build(BuildContext context) {
    final ink = light ? Colors.white : AppColors.wine;
    return Row(
      children: [
        ExcludeSemantics(
          child: CustomPaint(
            size: const Size(46, 46),
            painter: _Seal(light ? Colors.white : const Color(0xff986b35)),
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            'DüğünPlan',
            style: AppTypography.serif(light ? 26 : 22, color: ink),
          ),
        ),
      ],
    );
  }
}

class _Seal extends CustomPainter {
  final Color color;
  const _Seal(this.color);
  @override
  void paint(Canvas c, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.45;
    c.drawPath(
      Path()
        ..moveTo(5, 15)
        ..cubicTo(-5, 4, 40, -2, 29, 17)
        ..cubicTo(21, 32, -2, 23, 5, 21)
        ..cubicTo(14, 18, 14, 12, 18, 8),
      p,
    );
    c.drawPath(
      Path()
        ..moveTo(15, 32)
        ..cubicTo(7, 42, 20, 47, 25, 32)
        ..lineTo(30, 18)
        ..moveTo(21, 22)
        ..cubicTo(21, 12, 49, 10, 42, 24)
        ..cubicTo(38, 31, 27, 31, 24, 28),
      p,
    );
  }

  @override
  bool shouldRepaint(_Seal old) => old.color != color;
}

class SheetEdge extends StatelessWidget {
  const SheetEdge({super.key});
  @override
  Widget build(BuildContext context) => const Positioned(
    bottom: -1,
    left: 0,
    right: 0,
    height: 21,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}

class CompactMetric extends StatelessWidget {
  final String title;
  final Widget content;
  final VoidCallback open;
  const CompactMetric(this.title, this.open, this.content, {super.key});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: open,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 58),
      child: Semantics(button: true, label: title, child: content),
    ),
  );
}

class RatioLine extends StatelessWidget {
  final String title, value;
  final ProgressRing ring;
  const RatioLine(this.title, this.value, this.ring, {super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      ring,
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            Text(
              value,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    ],
  );
}

class Sunset extends StatelessWidget {
  final Widget child;
  final double height;
  const Sunset({super.key, required this.child, required this.height});
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Image.asset(
          'assets/sunset.png',
          fit: BoxFit.cover,
          alignment: const Alignment(.62, 0),
          excludeFromSemantics: true,
          cacheWidth: 1080,
          errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.wine),
        ),
      ),
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0x22261117), Color(0xcc1c0b11)],
              stops: [0, .32, 1],
            ),
          ),
        ),
      ),
      ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: height,
          minWidth: double.infinity,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 64, 20, 39),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [child],
          ),
        ),
      ),
    ],
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420),
    curve: Curves.easeOut,
    builder: (_, v, _) => SizedBox(
      width: 60,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final side in [-1, 1])
            Transform.translate(
              offset: Offset(side * (16 - 6 * v), 0),
              child: Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: side == 1 ? AppColors.gold : AppColors.wine,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class PlanTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback open;
  final Widget content;
  const PlanTile(this.label, this.icon, this.open, this.content, {super.key});
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: InkWell(
      onTap: open,
      borderRadius: AppRadius.card,
      child: Padding(
        padding: AppSpacing.inset,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 19, color: AppColors.wine),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.muted,
                ),
              ],
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    ),
  );
}

class ProgressRing extends StatelessWidget {
  final double value;
  final Color color;
  const ProgressRing(this.value, {super.key, this.color = AppColors.wine});
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: SizedBox.square(
      dimension: 49,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 360),
              tween: Tween(begin: 0, end: value),
              builder: (_, v, _) => CircularProgressIndicator(
                value: v,
                strokeCap: StrokeCap.round,
                color: color,
                backgroundColor: AppColors.line,
                strokeWidth: 5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              child: Text(
                '%${(100 * value).round()}',
                style: AppTypography.serif(16, color: color),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
