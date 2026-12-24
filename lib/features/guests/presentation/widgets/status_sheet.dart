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
Future<void> showStatusSheet(
  BuildContext context, {
  required Listenable changes,
  required GuestRow? Function() rowOf,
  required bool Function() archived,
  required Future<void> Function(RsvpStatus status) save,
  required VoidCallback onEdit,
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
  });

  final Listenable changes;
  final GuestRow? Function() rowOf;
  final bool Function() archived;
  final Future<void> Function(RsvpStatus status) save;
  final VoidCallback onEdit;

  @override
  State<StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends State<StatusSheet> {
  final _write = WriteViewModel();
  RsvpStatus? _target;
  bool _closed = false;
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

  void _select(RsvpStatus status) {
    final row = _row;
    if (row == null || _write.busy) return;
    if (status == row.status) {
      _close();
      return;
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
              if (_write.error != null) ...[
                const SizedBox(height: 12),
                ErrorBox(_write.error!),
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
