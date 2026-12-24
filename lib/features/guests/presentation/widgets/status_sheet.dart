import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../account/presentation/widgets/account_widgets.dart';
import '../../../budget/presentation/budget_view_model.dart';
import '../../domain/guest_rules.dart';
import '../../domain/rsvp.dart';
import '../guests_texts.dart';
import 'guest_widgets.dart';

/// Yanıt penceresi (P-7.7). [rowOf] davetlinin güncel satırını verir;
/// satır kalkarsa (silinirse) veya [archived] true olursa pencere kapanır.
/// [changes] bu değerler değişince uyarır.
///
/// P-8.8: [blockReason] yazmayı engelleyen hata metnini verir (masa bilgisi
/// yok); [confirm] koltuk boşalacaksa onay ister ve false dönerse hiçbir şey
/// yazılmaz.
Future<void> showStatusSheet(
  BuildContext context, {
  required Listenable changes,
  required GuestRow? Function() rowOf,
  required bool Function() archived,
  required Future<void> Function(RsvpStatus status) save,
  required VoidCallback onEdit,
  String? Function(RsvpStatus status)? blockReason,
  Future<bool> Function(RsvpStatus status)? confirm,
}) => showModalBottomSheet<void>(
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
  builder: (context) => StatusSheet(
    changes: changes,
    rowOf: rowOf,
    archived: archived,
    save: save,
    onEdit: onEdit,
    blockReason: blockReason,
    confirm: confirm,
  ),
);

class StatusSheet extends StatefulWidget {
  const StatusSheet({
    super.key,
    required this.changes,
    required this.rowOf,
    required this.archived,
    required this.save,
    required this.onEdit,
    this.blockReason,
    this.confirm,
  });

  final Listenable changes;
  final GuestRow? Function() rowOf;
  final bool Function() archived;
  final Future<void> Function(RsvpStatus status) save;
  final VoidCallback onEdit;
  final String? Function(RsvpStatus status)? blockReason;
  final Future<bool> Function(RsvpStatus status)? confirm;

  @override
  State<StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends State<StatusSheet> {
  final _write = WriteViewModel();
  RsvpStatus? _target;
  bool _closed = false;
  bool _asking = false;
  String? _blocked;
  late GuestRow? _row = widget.rowOf();

  @override
  void initState() {
    super.initState();
    widget.changes.addListener(_onChanges);
    _write.addListener(_onWrite);
  }

  void _onChanges() {
    final row = widget.rowOf();
    if (row == null || widget.archived()) {
      _close();
      return;
    }
    setState(() => _row = row);
  }

  void _onWrite() {
    if (_write.done) {
      _close();
      return;
    }
    setState(() {});
  }

  /// Pencereyi PopScope'a bakmadan kapatır.
  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _select(RsvpStatus status) async {
    final row = _row;
    if (row == null || _write.busy || _asking) return;
    if (status == row.status) {
      _close();
      return;
    }
    final blocked = widget.blockReason?.call(status);
    setState(() => _blocked = blocked);
    if (blocked != null) return;
    final ask = widget.confirm;
    if (ask != null) {
      _asking = true;
      final ok = await ask(status);
      _asking = false;
      if (!ok || !mounted || _closed || _write.busy) return;
    }
    _target = status;
    _write.run(() => widget.save(status));
  }

  @override
  void dispose() {
    widget.changes.removeListener(_onChanges);
    _write.removeListener(_onWrite);
    _write.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final row = _row;
    if (row == null) return const SizedBox.shrink();
    final busy = _write.busy;
    return PopScope(
      canPop: !busy,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                row.guest.value.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Palette.ink,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                GuestsTexts.sheetHint,
                style: TextStyle(fontSize: 13, color: Palette.muted),
              ),
              if ((_blocked ?? _write.error) != null) ...[
                const SizedBox(height: 12),
                ErrorBox((_blocked ?? _write.error)!),
              ],
              const SizedBox(height: 16),
              for (var i = 0; i < statusOrder.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                SheetOption(
                  status: statusOrder[i],
                  selected: statusOrder[i] == row.status,
                  busy: busy && _target == statusOrder[i],
                  onTap: busy ? null : () => _select(statusOrder[i]),
                ),
              ],
              const SizedBox(height: 16),
              Center(
                child: TextButton.icon(
                  onPressed: busy
                      ? null
                      : () {
                          // Önce pencere kapanır, sonra S11 açılır.
                          _closed = true;
                          Navigator.of(context).pop();
                          widget.onEdit();
                        },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: Palette.burgundy,
                    disabledForegroundColor: Palette.burgundy,
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text(GuestsTexts.editInfo),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
