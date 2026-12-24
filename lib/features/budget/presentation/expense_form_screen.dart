import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/model/enums.dart';
import '../../../core/model/money.dart';
import '../../../core/model/synced.dart';
import '../../../core/theme.dart';
import '../../account/domain/app_user.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../../events/presentation/event_texts.dart';
import '../../events/presentation/event_view_model.dart';
import '../../events/presentation/widgets/event_widgets.dart';
import '../domain/budget_rules.dart';
import '../domain/expense.dart';
import 'budget_texts.dart';
import 'budget_view_model.dart';
import 'expense_form_view_model.dart';
import 'widgets/budget_widgets.dart';

enum _Action { none, save, delete }

/// S09 Gider formu (P-6.8). [expenseId] null ise yeni giderdir.
class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, required this.eventId, this.expenseId});

  final String eventId;
  final String? expenseId;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  late final EventViewModel _event = EventViewModel(
    () => ref.read(eventRepositoryProvider).watch(widget.eventId),
  );
  late final ExpenseLookup? _lookup = widget.expenseId == null
      ? null
      : ExpenseLookup(
          () =>
              ref.read(budgetRepositoryProvider).watchExpenses(widget.eventId),
          widget.expenseId!,
        );
  final _write = WriteViewModel();
  final _amount = TextEditingController();
  final _note = TextEditingController();

  /// Yeni giderin kimliği; form açılınca bir kez alınır.
  late final String _id =
      widget.expenseId ?? ref.read(budgetRepositoryProvider).newExpenseId();
  ServiceCategory? _category;
  bool _filled = false;
  bool _submitted = false;
  bool _left = false;
  _Action _action = _Action.none;

  bool get _editing => widget.expenseId != null;

  @override
  void initState() {
    super.initState();
    _event.addListener(_onEvent);
    _lookup?.addListener(_onLookup);
    _write.addListener(_onWrite);
  }

  void _onEvent() {
    if (_event.closed) {
      _goStart();
      return;
    }
    if (_event.item?.event.archived ?? false) _leave();
  }

  void _onLookup() {
    final lookup = _lookup!;
    if (lookup.gone) {
      _leave();
      return;
    }
    final found = lookup.found;
    if (found != null && !_filled) {
      _filled = true;
      _category = found.category;
      _amount.text = moneyInput(found.amountKurus);
      _note.text = found.note ?? '';
    }
  }

  void _onWrite() {
    if (_write.done) _leave();
    if (!_write.busy && _write.error != null) {
      _lookup?.holdGone = false;
    }
  }

  void _goStart() {
    if (_left || !mounted) return;
    _left = true;
    final role = ref.read(sessionProvider).state.shown?.role;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(startPathOf(role));
    });
  }

  /// S08'e döner.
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
              ? Paths.organizerBudget(widget.eventId)
              : Paths.budget(widget.eventId),
        );
      }
    });
  }

  @override
  void dispose() {
    _event.removeListener(_onEvent);
    _event.dispose();
    _lookup?.removeListener(_onLookup);
    _lookup?.dispose();
    _write.removeListener(_onWrite);
    _write.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  String? get _trimmedNote {
    final note = _note.text.trim();
    return note.isEmpty ? null : note;
  }

  bool get _changed {
    final latest = _lookup?.latest;
    if (latest == null) return true;
    return _category != latest.category ||
        parseMoney(_amount.text).kurus != latest.amountKurus ||
        _trimmedNote != latest.note;
  }

  void _save() {
    if (_write.busy) return;
    setState(() => _submitted = true);
    final kurus = parseMoney(_amount.text).kurus;
    final category = _category;
    if (kurus == null || category == null) return;
    final expense = Expense(
      id: _id,
      eventId: widget.eventId,
      category: category,
      amountKurus: kurus,
      note: _trimmedNote,
    );
    _action = _Action.save;
    _write.run(() => ref.read(budgetRepositoryProvider).saveExpense(expense));
  }

  Future<void> _delete() async {
    if (_write.busy) return;
    final latest = _lookup?.latest;
    if (latest == null) return;
    final ok = await confirmDialog(
      context,
      title: BudgetTexts.deleteTitle,
      text: BudgetTexts.deleteText(
        expenseTitle(latest),
        formatMoney(latest.amountKurus),
      ),
      confirm: BudgetTexts.deleteConfirm,
      confirmColor: Palette.error,
    );
    if (!ok || !mounted || _write.busy) return;
    _action = _Action.delete;
    _lookup?.holdGone = true;
    _write.run(
      () => ref.read(budgetRepositoryProvider).deleteExpense(latest.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[_event, _write, _amount, _note];
    if (_lookup != null) listenables.add(_lookup);
    return ListenableBuilder(
      listenable: Listenable.merge(listenables),
      builder: (context, _) {
        final busy = _write.busy;
        return PopScope(
          canPop: !busy,
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: IconButton(
                tooltip: BudgetTexts.close,
                onPressed: busy ? null : () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close),
              ),
              title: Text(
                _editing ? BudgetTexts.editExpense : BudgetTexts.newExpense,
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.manual,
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
  }

  Widget _body(bool busy) {
    final failure = _event.failure;
    if (failure != null) {
      return LoadErrorView(
        title: EventTexts.eventError,
        failure: failure,
        onRetry: () {
          _event.retry();
          _lookup?.retry();
        },
      );
    }
    final lookup = _lookup;
    if (lookup != null && lookup.found == null) {
      final readFailure = lookup.failure;
      if (readFailure != null) {
        return PlanLikeError(
          text: readErrorText(BudgetTexts.expenseName, readFailure),
          network: readFailure == DataFailure.network,
          onRetry: lookup.retry,
        );
      }
      return Semantics(
        label: BudgetTexts.expenseLoading,
        container: true,
        child: const SkeletonBox(height: 200, radius: 16),
      );
    }
    final amountError = parseMoney(_amount.text).error;
    final canSave = !busy && (!_editing || _changed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_write.error != null) ...[
          ErrorBox(_write.error!),
          const SizedBox(height: 14),
        ],
        const Text(
          BudgetTexts.category,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Palette.burgundy,
          ),
        ),
        const SizedBox(height: 6),
        CategoryGrid(
          selected: _category,
          onSelect: (c) {
            _write.clearError();
            setState(() => _category = c);
          },
        ),
        if (_submitted && _category == null) ...[
          const SizedBox(height: 4),
          const Text(
            BudgetTexts.pickCategory,
            style: TextStyle(fontSize: 12, color: Palette.error),
          ),
        ],
        const SizedBox(height: 14),
        AccountField(
          label: BudgetTexts.amount,
          controller: _amount,
          icon: Icons.payments_outlined,
          suffixText: '₺',
          // P-6.12: tutar büyük serif rakamla yazılır.
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 24,
            color: Palette.ink,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _submitted && amountError != null
              ? moneyErrorText(amountError)
              : null,
          onChanged: (_) => _write.clearError(),
        ),
        const SizedBox(height: 14),
        AccountField(
          label: BudgetTexts.note,
          controller: _note,
          icon: Icons.notes_outlined,
          maxLines: 3,
          maxLength: 200,
          showCounter: true,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _write.clearError(),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: BudgetTexts.save,
          busyLabel: BudgetTexts.saving,
          busy: busy && _action == _Action.save,
          onPressed: canSave ? _save : null,
        ),
        const SizedBox(height: 10),
        const Text(
          BudgetTexts.formHelp,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Palette.muted),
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
                    ? BudgetTexts.deleting
                    : BudgetTexts.delete,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Okuma hatası kartı (O-4): simge, metin ve Tekrar dene.
class PlanLikeError extends StatelessWidget {
  const PlanLikeError({
    super.key,
    required this.text,
    required this.network,
    required this.onRetry,
  });

  final String text;
  final bool network;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => BudgetCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              network ? Icons.wifi_off : Icons.error_outline,
              size: 16,
              color: Palette.muted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 13, color: Palette.muted),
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

/// 4 sütunlu kategori ızgarası (P-6.8); tek seçimli grup.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ServiceCategory? selected;
  final ValueChanged<ServiceCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    const all = ServiceCategory.values;
    Widget row(int from) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = from; i < from + 4; i++) ...[
          if (i > from) const SizedBox(width: 6),
          Expanded(
            child: _Tile(
              category: all[i],
              selected: all[i] == selected,
              onTap: () => onSelect(all[i]),
            ),
          ),
        ],
      ],
    );
    return Column(children: [row(0), const SizedBox(height: 6), row(4)]);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ServiceCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: categoryLabel(category),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            // P-6.12: seçili kutu açık zeminde 2 dp burgundy çerçeve.
            color: selected ? Palette.selectedBox : Palette.card,
            borderRadius: radius,
            border: selected
                ? Border.all(color: Palette.burgundy, width: 2)
                : Border.all(color: Palette.cardLine),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CategoryIconBox(category: category, box: 32, icon: 18),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        categoryLabel(category),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11.5,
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
