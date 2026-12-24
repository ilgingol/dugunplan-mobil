import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/domain/app_user.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../../budget/presentation/budget_texts.dart';
import '../../budget/presentation/budget_view_model.dart';
import '../../events/presentation/event_texts.dart';
import '../../events/presentation/event_view_model.dart';
import '../../events/presentation/widgets/event_widgets.dart';
import '../../guests/domain/guest_rules.dart';
import '../../guests/presentation/widgets/guest_widgets.dart';
import '../domain/seating_rules.dart';
import '../domain/seating_table.dart';
import 'seating_texts.dart';
import 'seating_view_model.dart';
import 'widgets/seating_widgets.dart';
import 'widgets/table_drawing.dart';

enum _Action { none, save, delete }

/// S12 masa formu (P-8.8). [tableId] null ise yeni masadır.
class TableFormScreen extends ConsumerStatefulWidget {
  const TableFormScreen({super.key, required this.eventId, this.tableId});

  final String eventId;
  final String? tableId;

  @override
  ConsumerState<TableFormScreen> createState() => _TableFormScreenState();
}

class _TableFormScreenState extends ConsumerState<TableFormScreen> {
  late final EventViewModel _event = EventViewModel(
    () => ref.read(eventRepositoryProvider).watch(widget.eventId),
  );
  late final TableFormData _data = TableFormData(
    watchTables: () =>
        ref.read(tableRepositoryProvider).watchTables(widget.eventId),
    tableId: widget.tableId,
  );
  late final WriteViewModel _write = WriteViewModel(
    errorText: _editing ? editErrorText : writeErrorText,
  );
  final _label = TextEditingController(text: 'Masa 1');

  /// Yeni masanın kimliği; sayfa açılınca bir kez alınır.
  late final String _id =
      widget.tableId ?? ref.read(tableRepositoryProvider).newTableId();
  int _capacity = 10;
  bool _filled = false;
  bool _labelTouched = false;
  bool _labelRefreshed = false;
  bool _submitted = false;
  bool _left = false;
  _Action _action = _Action.none;

  bool get _editing => widget.tableId != null;

  @override
  void initState() {
    super.initState();
    _event.addListener(_onEvent);
    _data.addListener(_onData);
    _write.addListener(_onWrite);
  }

  void _onEvent() {
    if (_event.closed) {
      _goStart();
      return;
    }
    if (_event.item?.event.archived ?? false) _leave();
  }

  /// Oturan sayısı; yeni masada 0.
  int get _seated => _data.latest?.guestIds.length ?? 0;
  int get _min => _seated > 1 ? _seated : 1;

  void _onData() {
    if (_editing) {
      if (_data.gone) {
        _leave();
        return;
      }
      final found = _data.found;
      if (found != null && !_filled) {
        _filled = true;
        _label.text = found.label;
        _capacity = found.capacity;
      }
    } else if (_data.settled && !_labelRefreshed) {
      _labelRefreshed = true;
      if (!_labelTouched) _label.text = defaultTableLabel(_data.tables);
    }
    if (_capacity < _min) _capacity = _min;
  }

  void _onWrite() {
    if (_write.done) _leave();
    if (!_write.busy && _write.error != null) _data.holdGone = false;
  }

  void _goStart() {
    if (_left || !mounted) return;
    _left = true;
    final role = ref.read(sessionProvider).state.shown?.role;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(startPathOf(role));
    });
  }

  /// S12'ye döner.
  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        final organizer =
            ref.read(sessionProvider).state.shown?.role == UserRole.organizer;
        context.go(
          organizer
              ? Paths.organizerSeating(widget.eventId)
              : Paths.seating(widget.eventId),
        );
      }
    });
  }

  @override
  void dispose() {
    _event.removeListener(_onEvent);
    _event.dispose();
    _data.removeListener(_onData);
    _data.dispose();
    _write.removeListener(_onWrite);
    _write.dispose();
    _label.dispose();
    super.dispose();
  }

  bool get _changed {
    final latest = _data.latest;
    if (latest == null) return true;
    return collapse(_label.text) != latest.label ||
        _capacity != latest.capacity;
  }

  String? get _labelError {
    final label = collapse(_label.text);
    if (label.isEmpty) return SeatingTexts.labelEmpty;
    if (tableNameTaken(label, _data.tables, exceptId: widget.tableId)) {
      return SeatingTexts.labelTaken;
    }
    return null;
  }

  void _save() {
    if (_write.busy) return;
    setState(() => _submitted = true);
    if (_labelError != null) return;
    final label = collapse(_label.text);
    final repo = ref.read(tableRepositoryProvider);
    _action = _Action.save;
    if (_editing) {
      final id = widget.tableId!;
      final capacity = _capacity;
      _write.run(() => repo.updateTable(id, label: label, capacity: capacity));
    } else {
      final table = SeatingTable(
        id: _id,
        eventId: widget.eventId,
        label: label,
        capacity: _capacity,
        guestIds: const [],
      );
      _write.run(() => repo.createTable(table));
    }
  }

  Future<void> _delete() async {
    if (_write.busy) return;
    final latest = _data.latest;
    if (latest == null) return;
    final ok = await confirmDialog(
      context,
      title: SeatingTexts.deleteTitle,
      text: SeatingTexts.deleteText(latest.label, latest.guestIds.length),
      confirm: SeatingTexts.deleteConfirm,
      confirmColor: Palette.error,
    );
    if (!ok || !mounted || _write.busy) return;
    // Onay penceresi açıkken gelen son liste kullanılır.
    final ids = List<String>.of(_data.latest?.guestIds ?? latest.guestIds);
    _action = _Action.delete;
    _data.holdGone = true;
    _write.run(
      () => ref.read(tableRepositoryProvider).deleteTable(latest.id, ids),
    );
  }

  void _setCapacity(int value) {
    if (_write.busy) return;
    _write.clearError();
    setState(() => _capacity = value.clamp(_min, 30));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_event, _data, _write, _label]),
    builder: (context, _) {
      final busy = _write.busy;
      return PopScope(
        canPop: !busy,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: IconButton(
              tooltip: SeatingTexts.close,
              onPressed: busy ? null : () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close),
            ),
            title: Text(
              _editing ? SeatingTexts.editTable : SeatingTexts.newTable,
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _body(busy),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _body(bool busy) {
    final failure = _event.failure;
    if (failure != null) {
      return LoadErrorView(
        title: EventTexts.eventError,
        failure: failure,
        onRetry: () {
          _event.retry();
          _data.retry();
        },
      );
    }
    if (_editing && !_data.ready) {
      final readFailure = _data.failure;
      if (readFailure != null) {
        return GuestsErrorCard(
          name: SeatingTexts.tableName,
          failure: readFailure,
          onRetry: _data.retry,
        );
      }
      return Semantics(
        label: SeatingTexts.tableLoading,
        container: true,
        child: const SkeletonBox(height: 200, radius: 16),
      );
    }
    final canSave = !busy && (!_editing || _changed);
    final previewName = collapse(_label.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_write.error != null) ...[
          ErrorBox(_write.error!),
          const SizedBox(height: 14),
        ],
        AccountField(
          label: SeatingTexts.labelField,
          controller: _label,
          icon: Icons.table_restaurant_outlined,
          maxLength: 30,
          showCounter: true,
          textCapitalization: TextCapitalization.sentences,
          errorText: _submitted ? _labelError : null,
          onChanged: (_) {
            _labelTouched = true;
            _write.clearError();
          },
        ),
        const SizedBox(height: 14),
        const GroupLabel(SeatingTexts.capacity),
        const SizedBox(height: 4),
        CapacityStepper(
          value: _capacity,
          min: _min,
          max: 30,
          busy: busy,
          onChanged: _setCapacity,
        ),
        const SizedBox(height: 6),
        const Text(
          SeatingTexts.capacityHelp,
          style: TextStyle(fontSize: 12.5, color: Palette.muted),
        ),
        const SizedBox(height: 18),
        ExcludeSemantics(
          child: Column(
            children: [
              TableDrawing(capacity: _capacity, filled: _seated, size: 150),
              const SizedBox(height: 4),
              TableNameLine(
                name: previewName,
                count: seatCountLabel(_seated, _capacity),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: SeatingTexts.save,
          busyLabel: SeatingTexts.saving,
          busy: busy && _action == _Action.save,
          onPressed: canSave ? _save : null,
        ),
        if (_editing) ...[
          const SizedBox(height: 6),
          Center(
            child: TextButton.icon(
              onPressed: busy ? null : _delete,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: Palette.error,
              ),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(
                busy && _action == _Action.delete
                    ? SeatingTexts.deleting
                    : SeatingTexts.delete,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Kişi sayısı seçici (P-8.8).
class CapacityStepper extends StatelessWidget {
  const CapacityStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.busy = false,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  /// İşlem sürüyor: dokunma kapanır, görünüm değişmez (O-6).
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final canDown = value > min;
    final canUp = value < max;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Palette.fieldFill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _StepButton(
            icon: Icons.remove,
            label: SeatingTexts.decrease,
            locked: !canDown,
            onTap: canDown && !busy ? () => onChanged(value - 1) : null,
          ),
          Expanded(
            child: Semantics(
              label: SeatingTexts.capacityValue(value),
              excludeSemantics: true,
              onIncrease: canUp && !busy ? () => onChanged(value + 1) : null,
              onDecrease: canDown && !busy ? () => onChanged(value - 1) : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$value',
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 24,
                      color: Palette.ink,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    SeatingTexts.peopleWord,
                    style: TextStyle(fontSize: 13, color: Palette.muted),
                  ),
                ],
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add,
            label: SeatingTexts.increase,
            locked: !canUp,
            onTap: canUp && !busy ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.locked,
    this.onTap,
  });

  final IconData icon;
  final String label;

  /// Sınırda: simge lockedLine.
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: 48,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: Center(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Palette.card,
              shape: BoxShape.circle,
              border: Border.all(color: Palette.cardLine),
            ),
            child: Icon(
              icon,
              size: 22,
              color: locked ? Palette.lockedLine : Palette.burgundy,
            ),
          ),
        ),
      ),
    ),
  );
}
