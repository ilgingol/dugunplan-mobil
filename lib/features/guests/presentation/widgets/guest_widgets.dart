import 'package:flutter/material.dart';

import '../../../../core/model/synced.dart';
import '../../../../core/theme.dart';
import '../../../account/presentation/widgets/account_widgets.dart';
import '../../../budget/presentation/budget_texts.dart';
import '../../../budget/presentation/widgets/budget_widgets.dart';
import '../../../plan/domain/plan_rules.dart';
import '../../../plan/presentation/widgets/plan_widgets.dart';
import '../../domain/guest.dart';
import '../../domain/guest_rules.dart';
import '../../domain/rsvp.dart';
import '../guests_texts.dart';

/// Baş harf dairesinin rengi (P-7.1): kimliğin kod birimleri toplamı % 6.
Color avatarColorOf(String guestId) {
  const colors = [
    Palette.burgundy,
    Palette.gold,
    Palette.catPhoto,
    Palette.catMusic,
    Palette.declined,
    Palette.catFlowers,
  ];
  final sum = guestId.codeUnits.fold<int>(0, (a, b) => a + b);
  return colors[sum % colors.length];
}

/// Yanıt renkleri ve simgesi (P-7.5).
({Color box, Color fore, IconData icon}) responseStyle(RsvpStatus s) =>
    switch (s) {
      RsvpStatus.attending => (
        box: Palette.yesBox,
        fore: Palette.success,
        icon: Icons.check_circle_outline,
      ),
      RsvpStatus.pending => (
        box: Palette.soonBox,
        fore: Palette.muted,
        icon: Icons.schedule,
      ),
      RsvpStatus.declined => (
        box: Palette.errorBox,
        fore: Palette.errorText,
        icon: Icons.cancel_outlined,
      ),
    };

const _serif = 'serif';
final _white85 = Palette.card.withValues(alpha: .85);
final _white75 = Palette.card.withValues(alpha: .75);

/// S10 özet kartı (P-7.5): SummaryHero zemininde toplam, çubuk ve kutular.
class GuestSummaryHero extends StatelessWidget {
  const GuestSummaryHero({super.key, required this.summary});

  final AttendanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final label = GuestsTexts.summaryLabel(
      s.total,
      s.attending,
      s.pending,
      s.declined,
    );
    return Semantics(
      container: true,
      label: s.hasPending ? '$label, ${GuestsTexts.pendingLabel}' : label,
      excludeSemantics: true,
      child: SummaryHero(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              GuestsTexts.total,
              style: TextStyle(fontSize: 13, color: _white85),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${s.total}',
                    style: const TextStyle(
                      fontFamily: _serif,
                      fontSize: 28,
                      color: Palette.card,
                    ),
                  ),
                  TextSpan(
                    text: ' ${GuestsTexts.guestsWord}',
                    style: TextStyle(fontSize: 13, color: _white75),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            HeroAttendanceBar(summary: s),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: HeroBox(
                    count: s.attending,
                    color: Palette.heroYes,
                    text: GuestsTexts.heroAttending,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HeroBox(
                    count: s.pending,
                    color: Palette.card.withValues(alpha: .55),
                    text: GuestsTexts.heroPending,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HeroBox(
                    count: s.declined,
                    color: Palette.heroNo,
                    text: GuestsTexts.heroDeclined,
                  ),
                ),
              ],
            ),
            if (s.hasPending) ...[
              const SizedBox(height: 8),
              const PendingTag(),
            ],
          ],
        ),
      ),
    );
  }
}

/// Özet kartı kutusu (P-7.5); renk kutusu isteğe bağlıdır (P-8.5).
class HeroBox extends StatelessWidget {
  const HeroBox({
    super.key,
    required this.count,
    this.color,
    required this.text,
  });

  final int count;
  final Color? color;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palette.card.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontFamily: _serif,
                fontSize: 20,
                color: Palette.card,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (color != null) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                Text(text, style: TextStyle(fontSize: 12, color: _white85)),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Özet kartının yanıt çubuğu (P-7.5): beyaz %18 zemin, parçalar arası
/// 2 dp; GrowOnce ile soldan sağa açılır. Süstür.
class HeroAttendanceBar extends StatelessWidget {
  const HeroAttendanceBar({super.key, required this.summary});

  final AttendanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final parts = [
      (s.attending, Palette.heroYes),
      (s.pending, Palette.card.withValues(alpha: .55)),
      (s.declined, Palette.heroNo),
    ].where((p) => p.$1 > 0).toList();
    return ExcludeSemantics(
      child: SizedBox(
        height: 8,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Palette.card.withValues(alpha: .18),
            ),
            child: s.total == 0
                ? const SizedBox.expand()
                : GrowOnce(
                    builder: (context, grow) => ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: grow,
                        // Parçalar çubuğun 8 dp yüksekliğini doldurur.
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < parts.length; i++) ...[
                              if (i > 0) const SizedBox(width: 2),
                              Expanded(
                                flex: parts[i].$1,
                                child: ColoredBox(color: parts[i].$2),
                              ),
                            ],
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
}

/// Arama alanı (P-7.5).
class GuestSearchField extends StatefulWidget {
  const GuestSearchField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<GuestSearchField> createState() => _GuestSearchFieldState();
}

class _GuestSearchFieldState extends State<GuestSearchField> {
  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => SizedBox(
        height: 48,
        child: Semantics(
          label: GuestsTexts.search,
          textField: true,
          child: TextField(
            controller: widget.controller,
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 14.5, color: Palette.ink),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: Palette.fieldFill,
              hintText: GuestsTexts.search,
              hintStyle: const TextStyle(fontSize: 14.5, color: Palette.muted),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              prefixIcon: const Icon(
                Icons.search,
                size: 22,
                color: Palette.fieldIcon,
              ),
              suffixIcon: widget.controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: GuestsTexts.clearSearch,
                      onPressed: widget.controller.clear,
                      icon: const Icon(
                        Icons.close,
                        size: 20,
                        color: Palette.fieldIcon,
                      ),
                    ),
              border: border,
              enabledBorder: border,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Palette.burgundy,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Süzgeç satırı (P-7.5): yatay kaydırılan dört çip.
class StatusFilterRow extends StatelessWidget {
  const StatusFilterRow({
    super.key,
    required this.counts,
    required this.selected,
    required this.onSelect,
  });

  final StatusCounts counts;

  /// null: Tümü.
  final RsvpStatus? selected;
  final ValueChanged<RsvpStatus?> onSelect;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      FilterPill(
        name: GuestsTexts.all,
        count: counts.total,
        selected: selected == null,
        onTap: () => onSelect(null),
      ),
      for (final s in statusOrder)
        FilterPill(
          name: statusLabel(s),
          count: counts.of(s),
          selected: selected == s,
          onTap: () => onSelect(s),
        ),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: 7),
            chips[i],
          ],
        ],
      ),
    );
  }
}

/// Süzgeç çipi: görünür 34 dp, dokunma alanı 48 dp.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.name,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Semantics(
      button: true,
      selected: selected,
      label: GuestsTexts.chipLabel(name, count),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? Palette.burgundy : Palette.card,
                borderRadius: radius,
                border: selected ? null : Border.all(color: Palette.cardLine),
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$name ',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: selected ? Palette.card : Palette.ink,
                      ),
                    ),
                    TextSpan(
                      text: '$count',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: selected ? Palette.card : Palette.muted,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Yanıt etiketi (P-7.5): görünür 28 dp; yazılabiliyorsa dokunma alanı
/// 48 dp ve expand_more.
class ResponseChip extends StatelessWidget {
  const ResponseChip({
    super.key,
    required this.status,
    required this.guestName,
    this.onTap,
  });

  final RsvpStatus status;
  final String guestName;

  /// null: arşivde dokunulamaz ve anlamsal ağaçtan çıkarılır.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = responseStyle(status);
    final chip = Container(
      height: 28,
      padding: EdgeInsets.only(left: 9, right: onTap == null ? 9 : 6),
      decoration: BoxDecoration(
        color: style.box,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 15, color: style.fore),
          const SizedBox(width: 4),
          Text(
            statusLabel(status),
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: style.fore,
            ),
          ),
          if (onTap != null)
            Icon(Icons.expand_more, size: 16, color: style.fore),
        ],
      ),
    );
    if (onTap == null) return ExcludeSemantics(child: chip);
    return Semantics(
      button: true,
      label: GuestsTexts.changeStatus(guestName, statusLabel(status)),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(widthFactor: 1, child: chip),
        ),
      ),
    );
  }
}

/// Baş harf dairesi (P-7.5); süstür.
class GuestAvatar extends StatelessWidget {
  const GuestAvatar({super.key, required this.guest});

  final Guest guest;

  @override
  Widget build(BuildContext context) {
    final color = avatarColorOf(guest.id);
    return ExcludeSemantics(
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          shape: BoxShape.circle,
        ),
        child: Text(
          initialsOf(guest.name),
          maxLines: 1,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Davetli satırı (P-7.5): en az 58 dp.
class GuestRowTile extends StatelessWidget {
  const GuestRowTile({
    super.key,
    required this.row,
    required this.onOpen,
    required this.onStatus,
    this.tableName,
  });

  final GuestRow row;

  /// Davetlinin masasının adı (P-8.8); masasızsa null.
  final String? tableName;

  /// null: yazılamaz.
  final VoidCallback? onOpen;
  final VoidCallback? onStatus;

  @override
  Widget build(BuildContext context) {
    final g = row.guest.value;
    final side = g.side == null ? null : sideLabel(g.side!);
    final phone = g.phone == null ? null : formatPhone(g.phone!);
    final detail = [?side, ?tableName, ?phone].join(' · ');
    final status = statusLabel(row.status);
    final label = [
      g.name,
      ?side,
      ?tableName,
      status,
      if (row.pending) GuestsTexts.pendingLabel,
    ].join(', ');
    final info = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          GuestAvatar(guest: g),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  g.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: Palette.ink),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Palette.muted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 58),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: onOpen != null,
                  label: label,
                  excludeSemantics: true,
                  child: onOpen == null
                      ? info
                      : InkWell(onTap: onOpen, child: info),
                ),
              ),
              const SizedBox(width: 8),
              // Yanıt etiketi ayrı düğmedir.
              ResponseChip(
                status: row.status,
                guestName: g.name,
                onTap: onStatus,
              ),
            ],
          ),
          if (row.pending)
            const Padding(
              padding: EdgeInsets.only(left: 50, bottom: 6),
              child: ExcludeSemantics(child: PendingTag()),
            ),
        ],
      ),
    );
  }
}

/// Harf başlığı (P-7.5).
class LetterHeader extends StatelessWidget {
  const LetterHeader({super.key, required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Palette.dueText,
        ),
      ),
    ),
  );
}

/// Liste kartı (P-7.5): harf başlıkları ve satırlar; görünen satır yoksa
/// eşleşme yok metni.
class GuestListCard extends StatelessWidget {
  const GuestListCard({
    super.key,
    required this.rows,
    required this.onOpen,
    required this.onStatus,
    this.tableNameOf,
  });

  final List<GuestRow> rows;

  /// Satırın masa adı (P-8.8).
  final String? Function(GuestRow row)? tableNameOf;

  /// null: yazılamaz.
  final ValueChanged<GuestRow>? onOpen;
  final ValueChanged<GuestRow>? onStatus;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const BudgetCard(
        padding: EdgeInsets.all(16),
        child: Text(
          GuestsTexts.noMatch,
          style: TextStyle(fontSize: 13, color: Palette.muted),
        ),
      );
    }
    final children = <Widget>[];
    String? letter;
    for (final r in rows) {
      final l = letterOf(r.guest.value.name);
      if (l != letter) {
        if (letter != null) {
          children.add(
            const Divider(height: 1, thickness: 1, color: Palette.divider),
          );
        }
        children.add(LetterHeader(letter: l));
        letter = l;
      } else {
        children.add(
          const Divider(height: 1, thickness: 1, color: Palette.divider),
        );
      }
      children.add(
        GuestRowTile(
          key: ValueKey(r.guest.value.id),
          row: r,
          onOpen: onOpen == null ? null : () => onOpen!(r),
          onStatus: onStatus == null ? null : () => onStatus!(r),
          tableName: tableNameOf?.call(r),
        ),
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          color: Palette.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Palette.cardLine),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// S10 hata kartı (P-7.5): "Davetliler" adlı O-4 metni ve Tekrar dene.
class GuestsErrorCard extends StatelessWidget {
  const GuestsErrorCard({
    super.key,
    required this.name,
    required this.failure,
    required this.onRetry,
  });

  final String name;
  final DataFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => BudgetCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                failure == DataFailure.network
                    ? Icons.wifi_off
                    : Icons.error_outline,
                size: 20,
                color: Palette.fieldIcon,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                readErrorText(name, failure),
                style: const TextStyle(fontSize: 13, color: Palette.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: SecondaryButton(
            label: 'Tekrar dene',
            icon: Icons.refresh,
            onPressed: onRetry,
          ),
        ),
      ],
    ),
  );
}

/// S11 grup etiketi (P-7.5): AccountField etiketiyle aynı biçim.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, color: Palette.burgundy),
    ),
  );
}

/// Seçenek zemini ve çerçevesi (P-7.5): çerçeve kutunun içine, içeriğin
/// üstüne çizilir; seçili ve seçili olmayan kutunun boyu aynıdır.
class _ChoiceInk extends StatelessWidget {
  const _ChoiceInk({
    required this.selected,
    required this.radius,
    required this.child,
  });

  final bool selected;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: r,
        border: Border.all(
          color: selected ? Palette.burgundy : Palette.cardLine,
          width: selected ? 2 : 1,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? Palette.selectedBox : Palette.card,
          borderRadius: r,
        ),
        child: child,
      ),
    );
  }
}

/// S11 yanıt seçeneği (P-7.5): en az 72 dp.
class ResponseTile extends StatelessWidget {
  const ResponseTile({
    super.key,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final RsvpStatus status;
  final bool selected;

  /// null: işlem sürerken dokunulamaz (görünüm değişmez).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = responseStyle(status);
    final radius = BorderRadius.circular(16);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: statusLabel(status),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: _ChoiceInk(
          selected: selected,
          radius: 16,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 4,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: style.box,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(style.icon, size: 20, color: style.fore),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        statusLabel(status),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13,
                          color: Palette.ink,
                          fontWeight: selected
                              ? FontWeight.w500
                              : FontWeight.w400,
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
    );
  }
}

/// S11 taraf çipi (P-7.5): 48 dp.
class SideChip extends StatelessWidget {
  const SideChip({
    super.key,
    required this.side,
    required this.selected,
    required this.onTap,
  });

  final GuestSide side;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: sideLabel(side),
    excludeSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: _ChoiceInk(
        selected: selected,
        radius: 14,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    sideLabel(side),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      color: Palette.ink,
                      fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Yanıt penceresindeki seçenek (P-7.7): 56 dp.
class SheetOption extends StatelessWidget {
  const SheetOption({
    super.key,
    required this.status,
    required this.selected,
    required this.busy,
    required this.onTap,
  });

  final RsvpStatus status;
  final bool selected;

  /// Bu seçenekte işlem sürüyor: radyo yerine gösterge.
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = responseStyle(status);
    final radius = BorderRadius.circular(16);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: statusLabel(status),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: _ChoiceInk(
          selected: selected,
          radius: 16,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: style.box,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(style.icon, size: 20, color: style.fore),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        statusLabel(status),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          color: Palette.ink,
                          fontWeight: selected
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (busy)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Palette.burgundy,
                        ),
                      )
                    else
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 22,
                        color: selected ? Palette.burgundy : Palette.softIcon,
                      ),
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
