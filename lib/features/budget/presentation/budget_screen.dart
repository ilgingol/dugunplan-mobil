import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/model/enums.dart';
import '../../../core/theme.dart';
import '../../account/domain/app_user.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../../account/presentation/widgets/motion.dart';
import '../../events/domain/event_rules.dart';
import '../../events/presentation/event_texts.dart';
import '../../events/presentation/event_view_model.dart';
import '../../events/presentation/widgets/event_widgets.dart';
import '../../plan/domain/plan_rules.dart';
import '../../plan/presentation/plan_links.dart';
import '../../plan/presentation/plan_view_model.dart';
import '../../plan/presentation/widgets/plan_sections.dart';
import '../../plan/presentation/widgets/plan_widgets.dart';
import '../domain/budget_rules.dart';
import '../domain/expense.dart';
import 'budget_texts.dart';
import 'budget_view_model.dart';
import 'widgets/budget_widgets.dart';
import 'widgets/piggy_bank.dart';
import 'widgets/target_dialog.dart';

const _muted13 = TextStyle(fontSize: 13, color: Palette.muted);

/// S08 Bütçe (P-6.6): /dugunler/:id/butce ve /organizator/:id/butce.
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen>
    with TickerProviderStateMixin {
  late final EventViewModel _event = EventViewModel(
    () => ref.read(eventRepositoryProvider).watch(widget.eventId),
  );

  /// Bütçe verisi P-5.8'deki Bütçe bölümünün kuralıyla hazır olur.
  late final PlanViewModel _data = PlanViewModel(
    sections: const {PlanSection.budget},
    eventId: widget.eventId,
    budgets: () => ref.read(budgetRepositoryProvider),
    guests: () => ref.read(guestRepositoryProvider),
    tables: () => ref.read(tableRepositoryProvider),
    tasks: () => ref.read(taskRepositoryProvider),
  );
  final _filter = BudgetFilter();
  final _piggyPlayed = ValueNotifier(false);

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _bars = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  bool _started = false;
  bool _still = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _event.addListener(_onEvent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _entrance.value = 1;
      _bars.value = 1;
    } else {
      afterFirstFrames().then((_) {
        if (!mounted) return;
        _entrance.forward();
        _bars.forward();
      });
    }
  }

  void _onEvent() {
    if (_event.failure != null || _event.closed) _data.stop();
    if (!_event.closed || _left || !mounted) return;
    _left = true;
    final role = ref.read(sessionProvider).state.shown?.role;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(startPathOf(role));
    });
  }

  void _retryPage() {
    _event.retry();
    _data.restart();
  }

  bool get _organizer =>
      ref.read(sessionProvider).state.shown?.role == UserRole.organizer;

  void _openNew() => context.push(
    _organizer
        ? Paths.organizerNewExpense(widget.eventId)
        : Paths.newExpense(widget.eventId),
  );

  void _openExpense(Expense e) => context.push(
    _organizer
        ? Paths.organizerExpense(widget.eventId, e.id)
        : Paths.expense(widget.eventId, e.id),
  );

  void _openTarget(int? current) => showTargetDialog(
    context,
    current: current,
    save: (kurus) =>
        ref.read(budgetRepositoryProvider).setTarget(widget.eventId, kurus),
  );

  @override
  void dispose() {
    _event.removeListener(_onEvent);
    _event.dispose();
    _data.dispose();
    _filter.dispose();
    _piggyPlayed.dispose();
    _entrance.dispose();
    _bars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_event, _data, _filter]),
    builder: (context, _) {
      final view = _view();
      return AccountScaffold(
        title: BudgetTexts.title,
        showBack: true,
        animate: false,
        floatingActionButton: view.fab ? _fab() : null,
        children: [
          PlanMotion(
            entrance: _entrance,
            bars: _bars,
            still: _still,
            child: view.content,
          ),
        ],
      );
    },
  );

  Widget _fab() => Rise(
    animation: _entrance,
    distance: 8,
    curve: const Interval(180 / 600, 480 / 600, curve: Curves.easeOut),
    child: FloatingActionButton.extended(
      onPressed: _openNew,
      backgroundColor: Palette.burgundy,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      icon: const Icon(Icons.add),
      label: const Text(BudgetTexts.addExpense),
    ),
  );

  ({Widget content, bool fab}) _view() {
    final failure = _event.failure;
    if (failure != null) {
      return (
        content: LoadErrorView(
          title: EventTexts.eventError,
          failure: failure,
          onRetry: _retryPage,
        ),
        fab: false,
      );
    }
    final item = _event.item;
    final state = _data.stateOf(PlanSection.budget);
    if (state != null && state.phase == SectionPhase.error) {
      return (
        content: EntrySlot(
          slot: 1,
          child: PlanSectionCard(
            section: PlanSection.budget,
            state: state,
            opener: () {},
            today: turkeyToday(ref.read(nowProvider)()),
            archived: item?.event.archived ?? false,
            onRetry: () => _data.retry(PlanSection.budget),
          ),
        ),
        fab: false,
      );
    }
    if (item == null || state == null || state.phase != SectionPhase.shown) {
      return (
        content: EntrySlot(
          slot: 1,
          child: Semantics(
            label: BudgetTexts.loading,
            container: true,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonBox(height: 110, radius: 16),
                SizedBox(height: 10),
                SkeletonBox(height: 150, radius: 16),
              ],
            ),
          ),
        ),
        fab: false,
      );
    }
    final archived = item.event.archived;
    final writable = !archived;
    final data = state.data!;
    final s = budgetSummaryOf(data.budget, data.expenseItems);
    final k = categoryBreakdownOf(data.expenseItems);
    final g = sortedExpenses(data.expenseItems);

    // Seçili kategorinin onaylı gideri kalmadıysa süzgeç kalkar.
    var selected = _filter.value;
    if (selected != null && !k.any((c) => c.category == selected)) {
      selected = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _filter.clear();
      });
    }

    final children = <Widget>[
      if (archived) ...[
        const EntrySlot(
          slot: 0,
          child: InfoNote(
            BudgetTexts.archivedNote,
            live: false,
            icon: Icons.archive_outlined,
          ),
        ),
        const SizedBox(height: 10),
      ],
    ];

    if (g.isEmpty && s.target == null) {
      children.addAll(_empty(writable));
      return (content: _column(children), fab: false);
    }

    children.add(EntrySlot(slot: 1, child: _summary(s, data, writable)));
    if (g.isEmpty) {
      children.addAll([
        const SizedBox(height: 10),
        EntrySlot(
          slot: 2,
          child: BudgetCard(
            child: Text(
              archived
                  ? BudgetTexts.noExpensesArchived
                  : BudgetTexts.noExpenses,
              style: _muted13,
            ),
          ),
        ),
      ]);
    } else {
      if (k.isNotEmpty) {
        children.addAll([
          const SizedBox(height: 10),
          EntrySlot(
            slot: 2,
            child: CategoryCard(
              shares: k,
              selected: selected,
              onSelect: _filter.toggle,
            ),
          ),
        ]);
      }
      final shown = selected == null
          ? g
          : g.where((e) => e.value.category == selected).toList();
      children.addAll([
        const SizedBox(height: 14),
        EntrySlot(
          slot: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _listHeader(g.length, selected),
              const SizedBox(height: 6),
              ExpenseCard(items: shown, onOpen: writable ? _openExpense : null),
            ],
          ),
        ),
      ]);
    }
    if (writable) children.add(const SizedBox(height: 88));
    return (content: _column(children), fab: writable);
  }

  Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  );

  List<Widget> _empty(bool writable) => [
    const SizedBox(height: 16),
    EntrySlot(
      slot: 1,
      // P-6.12: kumbaranın arkasında altın hale; yerleşimi değiştirmez.
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            child: OverflowBox(
              minWidth: PiggyHalo.size,
              minHeight: PiggyHalo.size,
              maxWidth: PiggyHalo.size,
              maxHeight: PiggyHalo.size,
              child: PiggyHalo(),
            ),
          ),
          PiggyBank(played: _piggyPlayed),
        ],
      ),
    ),
    EntrySlot(
      slot: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          const Text(
            BudgetTexts.emptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 19,
              color: Palette.burgundy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            writable ? BudgetTexts.emptyText : BudgetTexts.emptyArchived,
            textAlign: TextAlign.center,
            style: _muted13,
          ),
        ],
      ),
    ),
    if (writable)
      EntrySlot(
        slot: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            PrimaryButton(
              label: BudgetTexts.setTarget,
              icon: Icons.track_changes,
              onPressed: () => _openTarget(null),
            ),
            const SizedBox(height: 8),
            // İçerik genişliğinde ve ortalı (P-6.6); temanın tam genişlik
            // kuralı yalnız bu düğmede 48 dp'ye indirilir.
            Center(
              child: Builder(
                builder: (context) {
                  final theme = Theme.of(context);
                  final style =
                      theme.outlinedButtonTheme.style ?? const ButtonStyle();
                  return Theme(
                    data: theme.copyWith(
                      outlinedButtonTheme: OutlinedButtonThemeData(
                        style: style.copyWith(
                          minimumSize: const WidgetStatePropertyAll(
                            Size(48, 48),
                          ),
                        ),
                      ),
                    ),
                    child: SecondaryButton(
                      label: BudgetTexts.addExpense,
                      icon: Icons.add,
                      onPressed: _openNew,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
  ];

  Widget _summary(BudgetSummary s, SectionData data, bool writable) {
    final budgetPending = data.budget?.item?.hasPendingWrites ?? false;
    final label = budgetSummaryLabel(s, zeroWhenNoTarget: true);
    return SummaryHero(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  label: budgetPending
                      ? '$label, ${BudgetTexts.pendingLabel}'
                      : label,
                  excludeSemantics: true,
                  child: Text(
                    BudgetTexts.spentHeader,
                    style: TextStyle(
                      fontSize: 13,
                      color: HeroSummaryBody.white85,
                    ),
                  ),
                ),
              ),
              if (writable && s.target != null)
                // P-6.12: beyaz %16 zeminli hap; dokunma alanı 48 dp.
                TextButton.icon(
                  onPressed: () => _openTarget(s.target),
                  style: TextButton.styleFrom(
                    // Görünen hap küçüktür; dokunma alanı padded ile 48 dp.
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.padded,
                    visualDensity: VisualDensity.standard,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    backgroundColor: Palette.card.withValues(alpha: .16),
                    foregroundColor: Palette.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text(BudgetTexts.changeTarget),
                ),
            ],
          ),
          if (!(writable && s.target != null)) const SizedBox(height: 6),
          ExcludeSemantics(child: HeroSummaryBody(summary: s)),
          if (s.target == null && writable) ...[
            const SizedBox(height: 10),
            // P-6.12: koyu zeminde beyaz, burgundy yazılı hap düğme.
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => _openTarget(null),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  backgroundColor: Palette.card,
                  foregroundColor: Palette.burgundy,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                icon: const Icon(Icons.track_changes, size: 18),
                label: const Text(BudgetTexts.setTarget),
              ),
            ),
          ],
          if (budgetPending) ...[
            const SizedBox(height: 8),
            const ExcludeSemantics(child: PendingTag()),
          ],
        ],
      ),
    );
  }

  Widget _listHeader(int count, ServiceCategory? selected) => Row(
    children: [
      Text.rich(
        TextSpan(
          children: [
            const TextSpan(
              text: BudgetTexts.expenses,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Palette.ink,
              ),
            ),
            if (selected == null)
              TextSpan(
                text: ' · $count',
                style: const TextStyle(fontSize: 14, color: Palette.muted),
              ),
          ],
        ),
      ),
      if (selected != null) ...[
        const SizedBox(width: 6),
        Flexible(
          child: FilterTag(category: selected, onClear: _filter.clear),
        ),
      ],
    ],
  );
}
