import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/domain/app_user.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../../account/presentation/widgets/motion.dart';
import '../../budget/presentation/widgets/piggy_bank.dart';
import '../../events/presentation/event_texts.dart';
import '../../events/presentation/event_view_model.dart';
import '../../events/presentation/widgets/event_widgets.dart';
import '../../guests/presentation/widgets/guest_widgets.dart';
import '../../plan/presentation/plan_links.dart';
import '../../plan/presentation/plan_view_model.dart';
import '../../plan/presentation/widgets/plan_widgets.dart';
import '../domain/seating_rules.dart';
import 'seating_texts.dart';
import 'seating_view_model.dart';
import 'widgets/seating_sheets.dart';
import 'widgets/seating_widgets.dart';
import 'widgets/table_drawing.dart';

/// S12 Masa düzeni (P-8.6): /dugunler/:id/masalar ve
/// /organizator/:id/masalar.
class SeatingScreen extends ConsumerStatefulWidget {
  const SeatingScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<SeatingScreen> createState() => _SeatingScreenState();
}

class _SeatingScreenState extends ConsumerState<SeatingScreen>
    with TickerProviderStateMixin {
  late final EventViewModel _event = EventViewModel(
    () => ref.read(eventRepositoryProvider).watch(widget.eventId),
  );

  /// Veri P-5.8'deki Masa düzeni bölümünün kuralıyla hazır olur.
  late final PlanViewModel _data = PlanViewModel(
    sections: const {PlanSection.tables},
    eventId: widget.eventId,
    budgets: () => ref.read(budgetRepositoryProvider),
    guests: () => ref.read(guestRepositoryProvider),
    tables: () => ref.read(tableRepositoryProvider),
    tasks: () => ref.read(taskRepositoryProvider),
  );
  final _choice = SeatingViewChoice();
  final _haloPlayed = ValueNotifier(false);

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

  late final SeatingSheetContext _sheets = SeatingSheetContext(
    changes: Listenable.merge([_data, _event]),
    snapshot: _snapshot,
    repository: () => ref.read(tableRepositoryProvider),
    onEditTable: _openTable,
  );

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
        ? Paths.organizerNewTable(widget.eventId)
        : Paths.newTable(widget.eventId),
  );

  void _openTable(String tableId) => context.push(
    _organizer
        ? Paths.organizerTable(widget.eventId, tableId)
        : Paths.table(widget.eventId, tableId),
  );

  /// Pencerelerin anlık görüntüsü; içerik gösterilmiyorsa null.
  /// Özet kartının sayıları (P-8.12): bekleyen yazma varken son onaylı
  /// listelerden; bekleme etiketi güncel veriden.
  static SeatingTotals _shownTotals(SectionData d) {
    final basis = d.seatingBasis;
    final t = seatingTotals(basis.tables, basis.guests, basis.rsvps);
    return SeatingTotals(
      seats: t.seats,
      occupied: t.occupied,
      seated: t.seated,
      unseated: t.unseated,
      hasPending: d.seatingPending,
    );
  }

  SeatingSnapshot? _snapshot() {
    if (_event.failure != null || _event.closed) return null;
    final item = _event.item;
    final state = _data.stateOf(PlanSection.tables);
    if (item == null || state == null || state.phase != SectionPhase.shown) {
      return null;
    }
    final d = state.data!;
    return SeatingSnapshot(
      views: tableViewsOf(d.tableItems, d.guestItems, d.rsvpItems),
      unseated: unseatedRows(d.guestItems, d.rsvpItems, d.tableItems),
      writable: !item.event.archived,
    );
  }

  void _openSheet(TableView view) =>
      showTableSheet(context, data: _sheets, tableId: view.table.value.id);

  void _openPlacing() => showTablePickerSheet(
    context,
    data: _sheets,
    onContinue: (tableId) => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showSeatPickerSheet(context, data: _sheets, tableId: tableId);
      }
    }),
  );

  @override
  void dispose() {
    _event.removeListener(_onEvent);
    _event.dispose();
    _data.dispose();
    _choice.dispose();
    _haloPlayed.dispose();
    _entrance.dispose();
    _bars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_event, _data, _choice]),
    builder: (context, _) {
      final view = _view();
      return AccountScaffold(
        title: SeatingTexts.title,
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
      label: const Text(SeatingTexts.addTable),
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
    final state = _data.stateOf(PlanSection.tables);
    if (state != null && state.phase == SectionPhase.error) {
      return (
        content: EntrySlot(
          slot: 1,
          child: GuestsErrorCard(
            name: SeatingTexts.name,
            failure: state.failure!,
            onRetry: () => _data.retry(PlanSection.tables),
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
            label: SeatingTexts.loading,
            container: true,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonBox(height: 150, radius: 16),
                SizedBox(height: 10),
                SkeletonBox(height: 220, radius: 16),
              ],
            ),
          ),
        ),
        fab: false,
      );
    }
    final archived = item.event.archived;
    final writable = !archived;
    final d = state.data!;
    final views = tableViewsOf(d.tableItems, d.guestItems, d.rsvpItems);

    final children = <Widget>[
      if (archived) ...[
        const EntrySlot(
          slot: 0,
          child: InfoNote(
            SeatingTexts.archivedNote,
            live: false,
            icon: Icons.archive_outlined,
          ),
        ),
        const SizedBox(height: 10),
      ],
    ];

    if (views.isEmpty) {
      children.addAll(_empty(writable));
      return (content: _column(children), fab: false);
    }

    final unseated = unseatedRows(d.guestItems, d.rsvpItems, d.tableItems);
    final list = _choice.list;
    children.addAll([
      EntrySlot(slot: 1, child: SeatingSummaryHero(totals: _shownTotals(d))),
      const SizedBox(height: 14),
      EntrySlot(
        slot: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ViewToggle(
              list: list,
              onChanged: (v) => _choice.select(list: v),
            ),
            if (unseated.isNotEmpty) ...[
              const SizedBox(height: 12),
              UnseatedStrip(
                count: unseated.length,
                onPlace: writable ? _openPlacing : null,
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      EntrySlot(
        slot: 3,
        child: list
            ? TableListCard(views: views, onOpen: _openSheet)
            : TableGrid(views: views, onOpen: _openSheet),
      ),
    ]);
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
      // P-6.12'deki hale çizimin arkasında; yerleşimi değiştirmez.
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
          TableHalo(played: _haloPlayed),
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
            SeatingTexts.emptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 22,
              color: Palette.burgundy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            writable ? SeatingTexts.emptyText : SeatingTexts.emptyArchived,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, color: Palette.muted),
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
            const SizedBox(height: 22),
            PrimaryButton(
              label: SeatingTexts.addTable,
              icon: Icons.add,
              onPressed: _openNew,
            ),
          ],
        ),
      ),
  ];
}
