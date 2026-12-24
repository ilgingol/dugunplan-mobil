import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../budget/presentation/widgets/budget_widgets.dart';
import '../../../guests/domain/guest_rules.dart';
import '../../../guests/presentation/widgets/guest_widgets.dart';
import '../../../plan/presentation/widgets/plan_widgets.dart';
import '../../domain/seating_rules.dart';
import '../seating_texts.dart';
import 'table_drawing.dart';

const _serif = 'serif';
final _white85 = Palette.card.withValues(alpha: .85);
final _white75 = Palette.card.withValues(alpha: .75);

/// S12 özet kartı (P-8.5).
class SeatingSummaryHero extends StatelessWidget {
  const SeatingSummaryHero({super.key, required this.totals});

  final SeatingTotals totals;

  @override
  Widget build(BuildContext context) {
    final t = totals;
    final label = SeatingTexts.summaryLabel(
      t.seats,
      t.seated,
      t.unseated,
      t.free,
    );
    return Semantics(
      container: true,
      label: t.hasPending ? '$label, ${SeatingTexts.pendingLabel}' : label,
      excludeSemantics: true,
      child: SummaryHero(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              SeatingTexts.total,
              style: TextStyle(fontSize: 13, color: _white85),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${t.seats}',
                    style: const TextStyle(
                      fontFamily: _serif,
                      fontSize: 28,
                      color: Palette.card,
                    ),
                  ),
                  TextSpan(
                    text: ' ${SeatingTexts.seatsWord}',
                    style: TextStyle(fontSize: 13, color: _white75),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            HeroBar(
              fraction: t.seats == 0 ? 0 : t.occupied / t.seats,
              over: false,
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: HeroBox(
                    count: t.seated,
                    text: SeatingTexts.heroSeated,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HeroBox(
                    count: t.unseated,
                    text: SeatingTexts.heroUnseated,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HeroBox(count: t.free, text: SeatingTexts.heroFree),
                ),
              ],
            ),
            if (t.hasPending) ...[
              const SizedBox(height: 8),
              const PendingTag(),
            ],
          ],
        ),
      ),
    );
  }
}

/// Plan ve Liste seçici (P-8.5).
class ViewToggle extends StatelessWidget {
  const ViewToggle({super.key, required this.list, required this.onChanged});

  /// true: Liste seçili.
  final bool list;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: Palette.soonBox,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _ToggleHalf(
            icon: Icons.table_restaurant_outlined,
            text: SeatingTexts.plan,
            label: SeatingTexts.planView,
            selected: !list,
            onTap: () => onChanged(false),
          ),
        ),
        Expanded(
          child: _ToggleHalf(
            icon: Icons.view_list_outlined,
            text: SeatingTexts.list,
            label: SeatingTexts.listView,
            selected: list,
            onTap: () => onChanged(true),
          ),
        ),
      ],
    ),
  );
}

class _ToggleHalf extends StatelessWidget {
  const _ToggleHalf({
    required this.icon,
    required this.text,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Palette.burgundy : Palette.muted;
    final r = BorderRadius.circular(11);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? Palette.card : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: selected
              ? const BorderSide(color: Palette.cardLine)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: color,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Masasız şeridi (P-8.5).
class UnseatedStrip extends StatelessWidget {
  const UnseatedStrip({super.key, required this.count, required this.onPlace});

  final int count;

  /// null: arşiv; düğme yok.
  final VoidCallback? onPlace;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 48),
    padding: EdgeInsets.only(left: 12, right: onPlace == null ? 12 : 4),
    decoration: BoxDecoration(
      color: Palette.noteBox,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        const ExcludeSemantics(
          child: Icon(
            Icons.person_search_outlined,
            size: 20,
            color: Palette.noteText,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Semantics(
              label: SeatingTexts.unseatedLine(count),
              excludeSemantics: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: SeatingTexts.unseatedCount(count),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const TextSpan(text: SeatingTexts.unseatedRest),
                  ],
                ),
                style: const TextStyle(fontSize: 13, color: Palette.noteText),
              ),
            ),
          ),
        ),
        if (onPlace != null)
          TextButton(
            onPressed: onPlace,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: Palette.burgundy,
              textStyle: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            child: const Text(SeatingTexts.place),
          ),
      ],
    ),
  );
}

/// "Dolu" etiketi (P-8.5).
class FullTag extends StatelessWidget {
  const FullTag({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 7),
      decoration: BoxDecoration(
        color: Palette.chipBox,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Text(
        SeatingTexts.full,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Palette.dueText,
        ),
      ),
    ),
  );
}

String _tableSemantics(TableView v) => SeatingTexts.tableLabel(
  v.table.value.label,
  v.occupied,
  v.capacity,
  full: v.full,
  pending: v.table.hasPendingWrites,
);

/// Ad satırı (P-8.5): masa adı ve doluluk. Önizlemede de kullanılır.
class TableNameLine extends StatelessWidget {
  const TableNameLine({super.key, required this.name, required this.count});

  final String name;
  final String count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      if (name.isNotEmpty) ...[
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: _serif,
              fontSize: 15,
              color: Palette.burgundy,
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
      Text(count, style: const TextStyle(fontSize: 12.5, color: Palette.muted)),
    ],
  );
}

/// Plan görünümündeki masa kartı (P-8.5).
class TableTile extends StatelessWidget {
  const TableTile({
    super.key,
    required this.view,
    required this.drawingSize,
    required this.onTap,
  });

  final TableView view;

  /// min(132, kartın iç genişliği); ızgara hesaplar.
  final double drawingSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = view;
    final r = BorderRadius.circular(16);
    return Semantics(
      button: true,
      label: _tableSemantics(v),
      excludeSemantics: true,
      child: Material(
        color: v.full ? Palette.nextTint : Palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(color: v.full ? Palette.nextLine : Palette.cardLine),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: GrowOnce(
                        builder: (context, grow) => TableDrawing(
                          capacity: v.capacity,
                          filled: v.occupied,
                          size: drawingSize,
                          fill: grow,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TableNameLine(
                      name: v.table.value.label,
                      count: seatCountLabel(v.occupied, v.capacity),
                    ),
                    if (v.table.hasPendingWrites) ...[
                      const SizedBox(height: 4),
                      const Center(child: PendingTag()),
                    ],
                  ],
                ),
              ),
              if (v.full) const Positioned(top: 9, right: 10, child: FullTag()),
            ],
          ),
        ),
      ),
    );
  }
}

/// İki sütunlu masa ızgarası (P-8.5).
class TableGrid extends StatelessWidget {
  const TableGrid({super.key, required this.views, required this.onOpen});

  final List<TableView> views;
  final ValueChanged<TableView> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final inner = (box.maxWidth - 10) / 2 - 20;
      return _rows(inner.clamp(0.0, 132.0));
    },
  );

  Widget _rows(double s) {
    final rows = <Widget>[];
    for (var i = 0; i < views.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 10));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: TableTile(
                  view: views[i],
                  drawingSize: s,
                  onTap: () => onOpen(views[i]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < views.length
                    ? TableTile(
                        view: views[i + 1],
                        drawingSize: s,
                        onTap: () => onOpen(views[i + 1]),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Liste görünümündeki satır (P-8.5).
class TableListRow extends StatelessWidget {
  const TableListRow({super.key, required this.view, required this.onTap});

  final TableView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = view;
    final fraction = v.capacity == 0 ? 0.0 : v.occupied / v.capacity;
    return Semantics(
      button: true,
      label: _tableSemantics(v),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    TableDrawing(
                      capacity: v.capacity,
                      filled: v.occupied,
                      size: 56,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  v.table.value.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    color: Palette.ink,
                                  ),
                                ),
                              ),
                              if (v.full) ...[
                                const SizedBox(width: 6),
                                const FullTag(),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          ExcludeSemantics(
                            child: SizedBox(
                              height: 6,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Palette.soonBox,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: GrowOnce(
                                  builder: (context, grow) => Align(
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor:
                                          fraction.clamp(0.0, 1.0) * grow,
                                      heightFactor: 1,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: Palette.burgundy,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${v.occupied}',
                            style: const TextStyle(
                              fontFamily: _serif,
                              fontSize: 17,
                              color: Palette.ink,
                            ),
                          ),
                          TextSpan(
                            text: ' / ${v.capacity}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: Palette.softIcon,
                      ),
                    ),
                  ],
                ),
                if (v.table.hasPendingWrites) ...[
                  const SizedBox(height: 4),
                  const PendingTag(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Liste görünümünün kartı (P-8.5).
class TableListCard extends StatelessWidget {
  const TableListCard({super.key, required this.views, required this.onOpen});

  final List<TableView> views;
  final ValueChanged<TableView> onOpen;

  @override
  Widget build(BuildContext context) => BudgetCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < views.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, thickness: 1, color: Palette.divider),
          TableListRow(view: views[i], onTap: () => onOpen(views[i])),
        ],
      ],
    ),
  );
}

/// Kişi ekleme penceresindeki seçim satırı (P-8.5).
class SeatPickRow extends StatelessWidget {
  const SeatPickRow({
    super.key,
    required this.row,
    required this.selected,
    required this.onChanged,
  });

  final GuestRow row;
  final bool selected;

  /// null: devre dışı.
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final g = row.guest.value;
    final side = g.side == null ? null : sideLabel(g.side!);
    final color = onChanged == null && !selected
        ? Palette.lockedLine
        : selected
        ? Palette.burgundy
        : Palette.softIcon;
    return Semantics(
      checked: selected,
      enabled: onChanged != null,
      label: [g.name, ?side].join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onChanged,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 24,
                  color: color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g.name,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Palette.ink,
                        ),
                      ),
                      if (side != null)
                        Text(
                          side,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Palette.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Masa seçme penceresindeki satır (P-8.5).
class TablePickRow extends StatelessWidget {
  const TablePickRow({
    super.key,
    required this.view,
    required this.selected,
    required this.onTap,
  });

  final TableView view;
  final bool selected;

  /// null: devre dışı (dolu masa veya işlem sürüyor).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final v = view;
    final status = v.full ? SeatingTexts.full : freeLabel(v.free);
    final IconData icon;
    final Color color;
    if (v.full) {
      icon = Icons.radio_button_unchecked;
      color = Palette.lockedLine;
    } else if (selected) {
      icon = Icons.radio_button_checked;
      color = Palette.burgundy;
    } else {
      icon = Icons.radio_button_unchecked;
      color = Palette.softIcon;
    }
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: onTap != null,
      label: '${v.table.value.label}, $status',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 12),
                TableDrawing(
                  capacity: v.capacity,
                  filled: v.occupied,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.table.value.label,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Palette.ink,
                        ),
                      ),
                      Text(
                        status,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
