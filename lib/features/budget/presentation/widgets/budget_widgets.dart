import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/model/enums.dart';
import '../../../../core/model/money.dart';
import '../../../../core/model/synced.dart';
import '../../../../core/theme.dart';
import '../../../account/presentation/texts.dart';
import '../../../account/presentation/widgets/account_widgets.dart';
import '../../../plan/domain/plan_rules.dart';
import '../../../plan/presentation/plan_texts.dart';
import '../../../plan/presentation/widgets/plan_widgets.dart';
import '../../domain/budget_rules.dart';
import '../../domain/expense.dart';
import '../budget_texts.dart';

/// Kategori rengi (P-6.5).
Color categoryColor(ServiceCategory c) => switch (c) {
  ServiceCategory.venue => Palette.burgundy,
  ServiceCategory.catering => Palette.gold,
  ServiceCategory.photo => Palette.catPhoto,
  ServiceCategory.music => Palette.catMusic,
  ServiceCategory.attire => Palette.declined,
  ServiceCategory.flowers => Palette.catFlowers,
  ServiceCategory.invitation => Palette.catInvitation,
  ServiceCategory.other => Palette.catOther,
};

/// Kategori simgesi (P-6.5).
IconData categoryIcon(ServiceCategory c) => switch (c) {
  ServiceCategory.venue => Icons.castle_outlined,
  ServiceCategory.catering => Icons.restaurant_outlined,
  ServiceCategory.photo => Icons.photo_camera_outlined,
  ServiceCategory.music => Icons.music_note_outlined,
  ServiceCategory.attire => Icons.checkroom_outlined,
  ServiceCategory.flowers => Icons.local_florist_outlined,
  ServiceCategory.invitation => Icons.mail_outline,
  ServiceCategory.other => Icons.more_horiz,
};

/// O-6 beyaz kart: köşe 16, 1 dp çizgi.
class BudgetCard extends StatelessWidget {
  const BudgetCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palette.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Palette.cardLine),
    ),
    child: Padding(padding: padding, child: child),
  );
}

/// Kategori simgesi kutusu (P-6.12): zemin kategori rengi %13, simge
/// kategori renginde. Süstür.
class CategoryIconBox extends StatelessWidget {
  const CategoryIconBox({
    super.key,
    required this.category,
    this.box = 36,
    this.icon = 20,
  });

  final ServiceCategory category;
  final double box;
  final double icon;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(category);
    return ExcludeSemantics(
      child: Container(
        width: box,
        height: box,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(box >= 36 ? 12 : 10),
        ),
        child: Icon(categoryIcon(category), size: icon, color: color),
      ),
    );
  }
}

/// S08 özet kartının zemini (P-6.12): bordo geçiş, sağ üstte altın parıltı.
class SummaryHero extends StatelessWidget {
  const SummaryHero({super.key, required this.child});

  final Widget child;

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Palette.heroTop, Palette.burgundy, Palette.heroBottom],
    stops: [0, .55, 1],
  );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Palette.burgundy.withValues(alpha: .28),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: CustomPaint(
        painter: const HeroGlowPainter(),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

/// Sağ üstteki altın parıltı (P-6.12); süstür.
class HeroGlowPainter extends CustomPainter {
  const HeroGlowPainter();

  static const radius = 85.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width - 45, 35);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Palette.gold.withValues(alpha: .35),
            Palette.gold.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(HeroGlowPainter old) => false;
}

/// Özet kartının gövdesi (P-6.12): BudgetSummaryBody'nin metinleri koyu
/// zemin renkleriyle. S07 BudgetSummaryBody'yi kullanmaya devam eder.
class HeroSummaryBody extends StatelessWidget {
  const HeroSummaryBody({super.key, required this.summary});

  final BudgetSummary summary;

  static const white = Palette.card;
  static final white85 = Palette.card.withValues(alpha: .85);
  static final white75 = Palette.card.withValues(alpha: .75);
  static const alert = Palette.lateLine;
  static const barFill = LinearGradient(
    colors: [Palette.catInvitation, Palette.gold],
  );

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final target = s.target;
    final over = s.over;
    final big = TextSpan(
      text: formatMoney(s.spent),
      style: TextStyle(
        fontFamily: 'serif',
        fontSize: 28,
        color: over != null ? alert : white,
      ),
    );
    final number = Text.rich(
      TextSpan(
        children: [
          big,
          TextSpan(
            text: target == null
                ? ' ${PlanTexts.spent}'
                : ' / ${formatMoney(target)}',
            style: TextStyle(fontSize: 13, color: white75),
          ),
        ],
      ),
    );
    if (target == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          number,
          const SizedBox(height: 4),
          Text(
            PlanTexts.noRatio,
            style: TextStyle(fontSize: 13, color: white85),
          ),
        ],
      );
    }
    final percent = s.percent!;
    const small = TextStyle(fontSize: 12, color: white);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        number,
        const SizedBox(height: 12),
        HeroBar(
          fraction: over == null ? s.spent / target : 1,
          over: over != null,
        ),
        const SizedBox(height: 8),
        Row(
          children: over == null
              ? [
                  Expanded(
                    child: Text(PlanTexts.percentSpent(percent), style: small),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: white.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        child: Text(
                          PlanTexts.left(formatMoney(s.remaining!)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ]
              : [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 14,
                    color: alert,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      PlanTexts.over(formatMoney(over)),
                      style: const TextStyle(fontSize: 12, color: alert),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    PlanTexts.percent(percent),
                    style: const TextStyle(fontSize: 12, color: alert),
                  ),
                ],
        ),
      ],
    );
  }
}

/// Özet kartının çubuğu (P-6.12): beyaz %18 zemin, altın geçişli dolgu;
/// aşımda lateLine. GrowOnce ile dolar; süstür.
class HeroBar extends StatelessWidget {
  const HeroBar({super.key, required this.fraction, required this.over});

  final double fraction;
  final bool over;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.card.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(4),
        ),
        child: GrowOnce(
          builder: (context, grow) => Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction.clamp(0.0, 1.0) * grow,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: over ? HeroSummaryBody.alert : null,
                  gradient: over ? null : HeroSummaryBody.barFill,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Bekleme etiketi (P-3.11).
class PendingTag extends StatelessWidget {
  const PendingTag({super.key});

  @override
  Widget build(BuildContext context) => const Align(
    alignment: Alignment.centerLeft,
    child: RoleChip(AccountTexts.pending, icon: Icons.schedule),
  );
}

/// Halka grafik (P-6.5): 96 dp, 14 dp halka, dilimler saat 12'den saat
/// yönünde. Süstür; anlamsal ağaçtan çıkarılır.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.shares,
    required this.selected,
    required this.top,
    required this.bottom,
    this.size = 96,
    this.ring = DonutPainter.defaultRing,
  });

  final List<CategoryShare> shares;
  final ServiceCategory? selected;
  final String top;
  final String bottom;

  /// P-6.12: büyük halka 140 dp ve 18 dp kalınlıktır.
  final double size;
  final double ring;

  bool get _large => size > 96;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: size,
      height: size,
      child: GrowOnce(
        builder: (context, grow) => CustomPaint(
          painter: DonutPainter(
            shares: shares,
            selected: selected,
            grow: grow,
            ring: ring,
          ),
          child: Center(
            child: SizedBox(
              width: _large ? 92 : 56,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      top,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: _large ? 11 : 10,
                        color: Palette.muted,
                      ),
                    ),
                    Text(
                      bottom,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: _large ? 18 : 12,
                        color: Palette.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class DonutPainter extends CustomPainter {
  const DonutPainter({
    required this.shares,
    required this.selected,
    this.grow = 1,
    this.ring = defaultRing,
  });

  final List<CategoryShare> shares;
  final ServiceCategory? selected;
  final double grow;
  final double ring;

  static const defaultRing = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (math.min(size.width, size.height) - ring) / 2;
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: radius);
    Paint arc(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = ring;
    canvas.drawCircle(center, radius, arc(Palette.skeleton));
    final total = shares.fold<int>(0, (s, e) => s + e.kurus);
    if (total == 0 || grow <= 0) return;
    final sweepAll = 2 * math.pi * grow;
    // 1 dp boşluğun açısı; tek dilimde boşluk yoktur.
    final gap = shares.length > 1 ? 1 / radius : 0.0;
    final minArc = 1 / radius;
    var start = -math.pi / 2;
    for (final share in shares) {
      final full = sweepAll * share.kurus / total;
      final arcLength = full * radius;
      var sweep = arcLength < 3 ? full : full - gap;
      if (sweep < minArc) sweep = minArc;
      final dim = selected != null && selected != share.category;
      final color = dim
          ? Color.lerp(Palette.skeleton, categoryColor(share.category), .25)!
          : categoryColor(share.category);
      canvas.drawArc(rect, start, sweep, false, arc(color));
      start += full;
    }
  }

  @override
  bool shouldRepaint(DonutPainter old) =>
      old.grow != grow ||
      old.ring != ring ||
      old.selected != selected ||
      !_sameShares(old.shares, shares);

  static bool _sameShares(List<CategoryShare> a, List<CategoryShare> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Kategori satırı (P-6.5): en az 48 dp, dokununca süzer.
class CategoryRow extends StatelessWidget {
  const CategoryRow({
    super.key,
    required this.share,
    required this.selected,
    required this.dimmed,
    required this.onTap,
    this.twoLine = false,
  });

  final CategoryShare share;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  /// P-6.13: iki sütunlu düzende ad üstte, tutar ve yüzde altta.
  final bool twoLine;

  @override
  Widget build(BuildContext context) {
    final name = categoryLabel(share.category);
    final amount = formatMoney(share.kurus);
    final textColor = dimmed ? Palette.muted : Palette.ink;
    final radius = BorderRadius.circular(8);
    return Semantics(
      button: true,
      selected: selected,
      label: BudgetTexts.categoryRow(name, amount, share.percent),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? Palette.noteBox : null,
            borderRadius: radius,
            border: Border.all(
              color: selected ? Palette.nextLine : Colors.transparent,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: twoLine
                  ? _twoLine(name, amount, textColor)
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: LayoutBuilder(
                        builder: (context, box) => Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: categoryColor(share.category),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Tutar en çok satırın yarısını kaplar; sığmazsa küçülür.
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: box.maxWidth / 2,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  amount,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: MediaQuery.textScalerOf(context).scale(36),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '%${share.percent}',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Palette.muted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _twoLine(String name, String amount, Color textColor) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: categoryColor(share.category),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: textColor),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Row(
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    amount,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '%${share.percent}',
                maxLines: 1,
                style: const TextStyle(fontSize: 12, color: Palette.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Kategori kartı (P-6.5): halka solda, satırlar sağda.
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.shares,
    required this.selected,
    required this.onSelect,
  });

  final List<CategoryShare> shares;
  final ServiceCategory? selected;
  final ValueChanged<ServiceCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final total = shares.fold<int>(0, (s, e) => s + e.kurus);
    final picked = selected == null
        ? null
        : shares.where((s) => s.category == selected).firstOrNull;
    return BudgetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(
                Icons.donut_large_outlined,
                size: 20,
                color: Palette.fieldIcon,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  BudgetTexts.categories,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Palette.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, box) {
              final top = picked == null
                  ? BudgetTexts.total
                  : categoryLabel(picked.category);
              final bottom = formatMoney(picked?.kurus ?? total);
              Widget row(CategoryShare share, {bool twoLine = false}) =>
                  CategoryRow(
                    share: share,
                    selected: share.category == selected,
                    dimmed: selected != null && share.category != selected,
                    onTap: () => onSelect(share.category),
                    twoLine: twoLine,
                  );
              // P-6.12: geniş kartta büyük halka ortada, satırlar altta iki
              // sütunda; dar ekranda veya büyük metinde P-6.5 düzeni.
              final wide =
                  box.maxWidth > MediaQuery.textScalerOf(context).scale(300);
              if (!wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    DonutChart(
                      shares: shares,
                      selected: selected,
                      top: top,
                      bottom: bottom,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [for (final share in shares) row(share)],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: DonutChart(
                      shares: shares,
                      selected: selected,
                      top: top,
                      bottom: bottom,
                      size: 140,
                      ring: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < shares.length; i += 2)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: row(shares[i], twoLine: true)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: i + 1 < shares.length
                              ? row(shares[i + 1], twoLine: true)
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
          if (shares.length >= 2 && selected == null) ...[
            const SizedBox(height: 6),
            const Text(
              BudgetTexts.filterHint,
              style: TextStyle(fontSize: 12, color: Palette.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Süzgeç etiketi (P-6.5): burgundy zemin, dokununca süzgeç kalkar.
class FilterTag extends StatelessWidget {
  const FilterTag({super.key, required this.category, required this.onClear});

  final ServiceCategory category;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final name = categoryLabel(category);
    return Semantics(
      button: true,
      label: BudgetTexts.removeFilter(name),
      excludeSemantics: true,
      child: InkWell(
        onTap: onClear,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Palette.burgundy,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(categoryIcon(category), size: 14, color: Colors.white),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.close, size: 14, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gider satırı (P-6.5): en az 56 dp.
class ExpenseRow extends StatelessWidget {
  const ExpenseRow({super.key, required this.item, required this.onTap});

  final Synced<Expense> item;

  /// Null ise yazılamaz; ok ve dokunma yoktur.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final e = item.value;
    final title = expenseTitle(e);
    final category = categoryLabel(e.category);
    final amount = formatMoney(e.amountKurus);
    final label = item.hasPendingWrites
        ? '$title, $category, $amount, ${AccountTexts.pending}'
        : '$title, $category, $amount';
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  CategoryIconBox(category: e.category),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Palette.ink,
                          ),
                        ),
                        Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Tutar en çok satırın yarısını kaplar; sığmazsa küçülür.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        amount,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Palette.ink,
                        ),
                      ),
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: Palette.softIcon,
                    ),
                  ],
                ],
              ),
            ),
            if (item.hasPendingWrites) ...[
              const SizedBox(height: 6),
              const PendingTag(),
            ],
          ],
        ),
      ),
    );
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: onTap == null ? row : InkWell(onTap: onTap, child: row),
    );
  }
}

/// Giderlerin tek beyaz kartı; satırlar arası 1 dp çizgi.
class ExpenseCard extends StatelessWidget {
  const ExpenseCard({super.key, required this.items, required this.onOpen});

  final List<Synced<Expense>> items;

  /// Null ise yazılamaz.
  final ValueChanged<Expense>? onOpen;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Ink(
      decoration: BoxDecoration(
        color: Palette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Palette.cardLine),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                const Divider(height: 1, thickness: 1, color: Palette.divider),
              ExpenseRow(
                item: items[i],
                onTap: onOpen == null ? null : () => onOpen!(items[i].value),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
