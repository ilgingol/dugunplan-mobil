import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../account/presentation/widgets/account_widgets.dart';
import '../../../budget/presentation/budget_view_model.dart';
import '../../../budget/presentation/widgets/budget_widgets.dart';
import '../../../guests/domain/guest_rules.dart';
import '../../../guests/presentation/widgets/guest_widgets.dart';
import '../../domain/seating_rules.dart';
import '../../domain/table_repository.dart';
import '../seating_texts.dart';
import '../seating_view_model.dart';
import 'seating_widgets.dart';
import 'table_drawing.dart';

/// Pencerelerin ortak verisi (P-8.7): canlı anlık görüntü ve depo.
class SeatingSheetContext {
  const SeatingSheetContext({
    required this.changes,
    required this.snapshot,
    required this.repository,
    required this.onEditTable,
  });

  /// Görüntü değişince uyarır.
  final Listenable changes;

  /// null: sayfa kapanıyor veya hata; pencere kapanır.
  final SeatingSnapshot? Function() snapshot;
  final TableRepository Function() repository;

  /// Masa formunu düzenleme için açar.
  final void Function(String tableId) onEditTable;
}

const _title = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w500,
  color: Palette.ink,
);
const _muted13 = TextStyle(fontSize: 13, color: Palette.muted);

Future<void> _showSheet(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      showDragHandle: false,
      backgroundColor: Palette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
      ),
      builder: builder,
    );

Widget _sheetBody({required bool busy, required List<Widget> children}) =>
    PopScope(
      canPop: !busy,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );

/// Pencere durumunun ortak kapanışı: PopScope'a bakmadan bir kez kapanır.
mixin _Closing<T extends StatefulWidget> on State<T> {
  bool _closed = false;

  void close() {
    if (_closed || !mounted) return;
    _closed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }
}

Future<void> showTableSheet(
  BuildContext context, {
  required SeatingSheetContext data,
  required String tableId,
}) => _showSheet(context, (_) => TableSheet(data: data, tableId: tableId));

/// Masa penceresi (P-8.7).
class TableSheet extends StatefulWidget {
  const TableSheet({super.key, required this.data, required this.tableId});

  final SeatingSheetContext data;
  final String tableId;

  @override
  State<TableSheet> createState() => _TableSheetState();
}

class _TableSheetState extends State<TableSheet> with _Closing {
  late SeatingSnapshot? _snap = widget.data.snapshot();
  late final bool _writableAtOpen = _snap?.writable ?? false;
  WriteViewModel? _write;

  /// Biten yazmalar; bildirim sırasında atılamadıkları için pencere
  /// kapanınca atılır.
  final _oldWrites = <WriteViewModel>[];
  String? _busyGuest;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.data.changes.addListener(_onChanges);
  }

  void _onChanges() {
    final snap = widget.data.snapshot();
    if (snap == null ||
        snap.viewOf(widget.tableId) == null ||
        (_writableAtOpen && !snap.writable)) {
      close();
      return;
    }
    setState(() => _snap = snap);
  }

  void _onWrite() {
    final w = _write;
    if (w == null) return;
    if (w.busy) return;
    setState(() {
      _error = w.error;
      _busyGuest = null;
      _write = null;
    });
    w.removeListener(_onWrite);
    _oldWrites.add(w);
  }

  bool get _busy => _write != null;

  void _unseat(String guestId) {
    if (_busy) return;
    final w = WriteViewModel()..addListener(_onWrite);
    setState(() {
      _write = w;
      _busyGuest = guestId;
      _error = null;
    });
    w.run(() => widget.data.repository().unseatGuest(guestId, widget.tableId));
  }

  void _move(GuestRow row) {
    if (_busy) return;
    setState(() => _error = null);
    showTablePickerSheet(
      context,
      data: widget.data,
      moveGuestId: row.guest.value.id,
    );
  }

  void _addPeople() {
    if (_busy) return;
    setState(() => _error = null);
    showSeatPickerSheet(context, data: widget.data, tableId: widget.tableId);
  }

  void _edit() {
    if (_busy || _closed) return;
    // Önce pencere kapanır, sonra masa formu açılır.
    _closed = true;
    Navigator.of(context).pop();
    widget.data.onEditTable(widget.tableId);
  }

  @override
  void dispose() {
    widget.data.changes.removeListener(_onChanges);
    _write
      ?..removeListener(_onWrite)
      ..dispose();
    for (final w in _oldWrites) {
      w.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = _snap;
    final view = snap?.viewOf(widget.tableId);
    if (snap == null || view == null) return const SizedBox.shrink();
    final writable = snap.writable;
    final busy = _busy;
    final status = view.full ? SeatingTexts.full : freeLabel(view.free);
    return _sheetBody(
      busy: busy,
      children: [
        if (_error != null) ...[ErrorBox(_error!), const SizedBox(height: 12)],
        Row(
          children: [
            TableDrawing(
              capacity: view.capacity,
              filled: view.occupied,
              size: 64,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(view.table.value.label, style: _title),
                  const SizedBox(height: 3),
                  Text(
                    SeatingTexts.sheetLine(
                      view.occupied,
                      view.capacity,
                      status,
                    ),
                    style: _muted13,
                  ),
                ],
              ),
            ),
            if (writable)
              IconButton(
                tooltip: SeatingTexts.editTable,
                onPressed: busy ? null : _edit,
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: Palette.burgundy,
                  disabledForegroundColor: Palette.burgundy,
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (view.seated.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(SeatingTexts.nobody, style: _muted13),
          )
        else
          for (var i = 0; i < view.seated.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: Palette.divider),
            _SeatedRow(
              row: view.seated[i],
              writable: writable,
              busy: busy,
              unseating: _busyGuest == view.seated[i].guest.value.id,
              onMove: () => _move(view.seated[i]),
              onUnseat: () => _unseat(view.seated[i].guest.value.id),
            ),
          ],
        if (writable && view.free > 0) ...[
          const SizedBox(height: 12),
          if (snap.unseated.isNotEmpty)
            SecondaryButton(
              label: SeatingTexts.addPeople,
              icon: Icons.person_add_alt_outlined,
              onPressed: busy ? null : _addPeople,
            )
          else
            const Text(SeatingTexts.noCandidates, style: _muted13),
        ],
      ],
    );
  }
}

class _SeatedRow extends StatelessWidget {
  const _SeatedRow({
    required this.row,
    required this.writable,
    required this.busy,
    required this.unseating,
    required this.onMove,
    required this.onUnseat,
  });

  final GuestRow row;
  final bool writable;
  final bool busy;
  final bool unseating;
  final VoidCallback onMove;
  final VoidCallback onUnseat;

  @override
  Widget build(BuildContext context) {
    final g = row.guest.value;
    final side = g.side == null ? null : sideLabel(g.side!);
    final iconStyle = IconButton.styleFrom(
      minimumSize: const Size(48, 48),
      foregroundColor: Palette.fieldIcon,
      disabledForegroundColor: Palette.fieldIcon,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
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
                  if (side != null)
                    Text(
                      side,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Palette.muted,
                      ),
                    ),
                  if (row.pending) ...[
                    const SizedBox(height: 4),
                    const PendingTag(),
                  ],
                ],
              ),
            ),
            if (writable) ...[
              IconButton(
                tooltip: SeatingTexts.moveGuest(g.name),
                onPressed: busy ? null : onMove,
                style: iconStyle,
                icon: const Icon(Icons.swap_horiz),
              ),
              IconButton(
                tooltip: SeatingTexts.unseatGuest(g.name),
                onPressed: busy ? null : onUnseat,
                style: iconStyle,
                icon: unseating
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Palette.fieldIcon,
                        ),
                      )
                    : const Icon(Icons.close),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> showSeatPickerSheet(
  BuildContext context, {
  required SeatingSheetContext data,
  required String tableId,
}) => _showSheet(context, (_) => SeatPickerSheet(data: data, tableId: tableId));

/// Kişi ekleme penceresi (P-8.7).
class SeatPickerSheet extends StatefulWidget {
  const SeatPickerSheet({super.key, required this.data, required this.tableId});

  final SeatingSheetContext data;
  final String tableId;

  @override
  State<SeatPickerSheet> createState() => _SeatPickerSheetState();
}

class _SeatPickerSheetState extends State<SeatPickerSheet> with _Closing {
  late SeatingSnapshot? _snap = widget.data.snapshot();
  final _search = TextEditingController();
  final _selected = <String>{};
  final _write = WriteViewModel(errorText: placeErrorText);

  @override
  void initState() {
    super.initState();
    widget.data.changes.addListener(_onChanges);
    _write.addListener(_onWrite);
    _search.addListener(_onSearch);
  }

  void _onSearch() => setState(() {});

  void _onChanges() {
    // Kendi yazması sürerken yerel görüntü masayı dolu gösterebilir;
    // pencere onayı veya hatayı bekler.
    if (_write.busy) return;
    _apply();
  }

  void _apply() {
    final snap = widget.data.snapshot();
    final view = snap?.viewOf(widget.tableId);
    if (snap == null || view == null || view.free <= 0 || !snap.writable) {
      close();
      return;
    }
    final ids = {for (final r in snap.unseated) r.guest.value.id};
    setState(() {
      _snap = snap;
      _selected.retainAll(ids);
    });
  }

  void _onWrite() {
    if (_write.done) {
      close();
      return;
    }
    if (!_write.busy) {
      _apply();
      return;
    }
    setState(() {});
  }

  void _toggle(String id, int max) {
    if (_write.busy) return;
    setState(() {
      if (!_selected.remove(id) && _selected.length < max) _selected.add(id);
    });
    _write.clearError();
  }

  void _place(List<GuestRow> shown) {
    final snap = _snap;
    if (snap == null || _selected.isEmpty || _write.busy) return;
    // Seçilenler ekrandaki sırayla; aramayla gizlenenler sonda.
    final order = [
      for (final r in shown)
        if (_selected.contains(r.guest.value.id)) r.guest.value.id,
      for (final r in snap.unseated)
        if (_selected.contains(r.guest.value.id) &&
            !shown.any((s) => s.guest.value.id == r.guest.value.id))
          r.guest.value.id,
    ];
    _write.run(
      () => widget.data.repository().seatGuests(widget.tableId, order),
    );
  }

  @override
  void dispose() {
    widget.data.changes.removeListener(_onChanges);
    _write
      ..removeListener(_onWrite)
      ..dispose();
    _search
      ..removeListener(_onSearch)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = _snap;
    final view = snap?.viewOf(widget.tableId);
    if (snap == null || view == null) return const SizedBox.shrink();
    final busy = _write.busy;
    final free = view.free < 0 ? 0 : view.free;
    final max = free < seatBatchLimit ? free : seatBatchLimit;
    final shown = snap.unseated
        .where((r) => matchesSearch(r.guest.value.name, _search.text))
        .toList();
    final k = _selected.length;
    final String info;
    if (k == 0) {
      info = free > seatBatchLimit ? SeatingTexts.batchLimit : '';
    } else {
      info = SeatingTexts.selected(k, free - k);
    }
    return _sheetBody(
      busy: busy,
      children: [
        if (_write.error != null) ...[
          ErrorBox(_write.error!),
          const SizedBox(height: 12),
        ],
        const Text(SeatingTexts.addPeople, style: _title),
        const SizedBox(height: 3),
        Text(
          SeatingTexts.pickerLine(view.table.value.label, freeLabel(free)),
          style: _muted13,
        ),
        const SizedBox(height: 12),
        GuestSearchField(controller: _search),
        const SizedBox(height: 8),
        if (snap.unseated.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              SeatingTexts.noCandidatesLong,
              textAlign: TextAlign.center,
              style: _muted13,
            ),
          )
        else if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              SeatingTexts.noMatch,
              textAlign: TextAlign.center,
              style: _muted13,
            ),
          )
        else
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: Palette.divider),
            () {
              final id = shown[i].guest.value.id;
              final selected = _selected.contains(id);
              final enabled = !busy && (selected || k < max);
              return SeatPickRow(
                row: shown[i],
                selected: selected,
                onChanged: enabled ? () => _toggle(id, max) : null,
              );
            }(),
          ],
        const SizedBox(height: 12),
        Text(
          info,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, color: Palette.muted),
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: SeatingTexts.placeCount(k),
          busyLabel: SeatingTexts.placing,
          busy: busy,
          onPressed: k == 0 ? null : () => _place(shown),
        ),
      ],
    );
  }
}

/// Masa seçme penceresi (P-8.7). [moveGuestId] verilirse taşıma kipidir;
/// verilmezse yerleştirme kipidir ve [onContinue] seçilen masayla çağrılır.
Future<void> showTablePickerSheet(
  BuildContext context, {
  required SeatingSheetContext data,
  String? moveGuestId,
  void Function(String tableId)? onContinue,
}) => _showSheet(
  context,
  (_) => TablePickerSheet(
    data: data,
    moveGuestId: moveGuestId,
    onContinue: onContinue,
  ),
);

class TablePickerSheet extends StatefulWidget {
  const TablePickerSheet({
    super.key,
    required this.data,
    this.moveGuestId,
    this.onContinue,
  });

  final SeatingSheetContext data;
  final String? moveGuestId;
  final void Function(String tableId)? onContinue;

  @override
  State<TablePickerSheet> createState() => _TablePickerSheetState();
}

class _TablePickerSheetState extends State<TablePickerSheet> with _Closing {
  late SeatingSnapshot? _snap = widget.data.snapshot();
  late final String? _from = widget.moveGuestId == null
      ? null
      : _snap?.viewOfGuest(widget.moveGuestId!)?.table.value.id;
  String? _choice;
  final _write = WriteViewModel(errorText: placeErrorText);

  bool get _moving => widget.moveGuestId != null;

  @override
  void initState() {
    super.initState();
    widget.data.changes.addListener(_onChanges);
    _write.addListener(_onWrite);
    if (_moving && _from == null) close();
  }

  void _onChanges() {
    if (_write.busy) return;
    _apply();
  }

  void _apply() {
    final snap = widget.data.snapshot();
    if (snap == null || !snap.writable) {
      close();
      return;
    }
    if (_moving &&
        snap.viewOfGuest(widget.moveGuestId!)?.table.value.id != _from) {
      close();
      return;
    }
    setState(() {
      _snap = snap;
      final choice = _choice == null ? null : snap.viewOf(_choice!);
      if (choice == null || choice.full) _choice = null;
    });
  }

  void _onWrite() {
    if (_write.done) {
      close();
      return;
    }
    if (!_write.busy) {
      _apply();
      return;
    }
    setState(() {});
  }

  void _submit() {
    final choice = _choice;
    if (choice == null || _write.busy) return;
    if (!_moving) {
      close();
      widget.onContinue?.call(choice);
      return;
    }
    final from = _from;
    if (from == null) return;
    _write.run(
      () => widget.data.repository().moveGuest(
        widget.moveGuestId!,
        fromTableId: from,
        toTableId: choice,
      ),
    );
  }

  @override
  void dispose() {
    widget.data.changes.removeListener(_onChanges);
    _write
      ..removeListener(_onWrite)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = _snap;
    if (snap == null) return const SizedBox.shrink();
    final busy = _write.busy;
    final String subtitle;
    final List<TableView> views;
    if (_moving) {
      final from = snap.viewOf(_from ?? '');
      final guest = from?.seated
          .where((r) => r.guest.value.id == widget.moveGuestId)
          .firstOrNull;
      subtitle = SeatingTexts.moveLine(
        guest?.guest.value.name ?? '',
        from?.table.value.label ?? '',
      );
      views = snap.views.where((v) => v.table.value.id != _from).toList();
    } else {
      subtitle = SeatingTexts.unseatedLine(snap.unseated.length);
      views = snap.views;
    }
    final anyFree = views.any((v) => !v.full);
    return _sheetBody(
      busy: busy,
      children: [
        if (_write.error != null) ...[
          ErrorBox(_write.error!),
          const SizedBox(height: 12),
        ],
        Text(
          _moving ? SeatingTexts.moveTitle : SeatingTexts.pickTitle,
          style: _title,
        ),
        const SizedBox(height: 3),
        Text(subtitle, style: _muted13),
        const SizedBox(height: 8),
        for (var i = 0; i < views.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, thickness: 1, color: Palette.divider),
          TablePickRow(
            view: views[i],
            selected: _choice == views[i].table.value.id,
            onTap: busy || views[i].full
                ? null
                : () {
                    _write.clearError();
                    setState(() => _choice = views[i].table.value.id);
                  },
          ),
        ],
        if (!anyFree)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(SeatingTexts.noFreeSeat, style: _muted13),
          ),
        const SizedBox(height: 12),
        PrimaryButton(
          label: _moving ? SeatingTexts.move : SeatingTexts.next,
          busyLabel: SeatingTexts.moving,
          busy: busy,
          onPressed: _choice == null ? null : _submit,
        ),
      ],
    );
  }
}
