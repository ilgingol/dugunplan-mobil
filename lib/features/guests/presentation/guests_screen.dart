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
import '../../plan/domain/plan_rules.dart';
import '../../plan/presentation/plan_links.dart';
import '../../plan/presentation/plan_view_model.dart';
import '../../plan/presentation/widgets/plan_widgets.dart';
import '../../seating/domain/seating_rules.dart';
import '../../seating/presentation/seating_texts.dart';
import '../../seating/presentation/seating_view_model.dart';
import '../domain/guest_rules.dart';
import '../domain/rsvp.dart';
import 'guests_texts.dart';
import 'guests_view_model.dart';
import 'widgets/envelope.dart';
import 'widgets/guest_widgets.dart';
import 'widgets/status_sheet.dart';

const _muted13 = TextStyle(fontSize: 13, color: Palette.muted);

/// S10 Davetliler (P-7.6): /dugunler/:id/davetliler ve
/// /organizator/:id/davetliler.
class GuestsScreen extends ConsumerStatefulWidget {
  const GuestsScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<GuestsScreen> createState() => _GuestsScreenState();
}

class _GuestsScreenState extends ConsumerState<GuestsScreen>
    with TickerProviderStateMixin {
  late final EventViewModel _event = EventViewModel(
    () => ref.read(eventRepositoryProvider).watch(widget.eventId),
  );

  /// Davetli verisi P-5.8'deki Katılım bölümünün kuralıyla hazır olur.
  late final PlanViewModel _data = PlanViewModel(
    sections: const {PlanSection.guests},
    eventId: widget.eventId,
    budgets: () => ref.read(budgetRepositoryProvider),
    guests: () => ref.read(guestRepositoryProvider),
    tables: () => ref.read(tableRepositoryProvider),
    tasks: () => ref.read(taskRepositoryProvider),
  );

  /// P-8.8: masa adları ve koltuk bırakma; ekranın hazır olmasını beklemez.
  late final GuestTablesFeed _tables = GuestTablesFeed(
    () => ref.read(tableRepositoryProvider).watchTables(widget.eventId),
  );
  final _filter = GuestsFilter();
  final _search = TextEditingController();
  final _envelopePlayed = ValueNotifier(false);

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
        ? Paths.organizerNewGuest(widget.eventId)
        : Paths.newGuest(widget.eventId),
  );

  void _openGuest(String guestId) => context.push(
    _organizer
        ? Paths.organizerGuest(widget.eventId, guestId)
        : Paths.guest(widget.eventId, guestId),
  );

  List<GuestRow> _rows() {
    final data = _data.stateOf(PlanSection.guests)?.data;
    if (data == null) return const [];
    return guestRowsOf(data.guestItems, data.rsvpItems);
  }

  bool get _archived => _event.item?.event.archived ?? false;

  String? _tableNameOf(GuestRow row) =>
      tableOf(row.guest.value, _tables.tables)?.label;

  void _openSheet(GuestRow row) {
    final id = row.guest.value.id;
    GuestRow? current() =>
        _rows().where((r) => r.guest.value.id == id).firstOrNull;
    // Koltuk yalnız Geliyor yanıtlı davetliye aittir (P-8.3).
    bool frees(RsvpStatus status) =>
        status != RsvpStatus.attending &&
        current()?.guest.value.tableId != null;
    showStatusSheet(
      context,
      changes: Listenable.merge([_data, _event]),
      rowOf: current,
      archived: () => _archived || _event.closed || _event.failure != null,
      blockReason: (status) =>
          frees(status) && !_tables.usable ? SeatingTexts.tablesMissing : null,
      confirm: (status) async {
        final r = current();
        if (r == null || !frees(status)) return true;
        return confirmDialog(
          context,
          title: SeatingTexts.unseatTitle,
          text: SeatingTexts.unseatText(r.guest.value.name, _tableNameOf(r)),
          confirm: SeatingTexts.unseatConfirm(statusLabel(status)),
        );
      },
      save: (status) {
        final guest = current()?.guest.value;
        final seat = guest != null && frees(status)
            ? seatReleaseOf(guest, _tables.tables)
            : null;
        return ref
            .read(guestRepositoryProvider)
            .setStatus(widget.eventId, id, status, seat: seat);
      },
      onEdit: () => _openGuest(id),
    );
  }

  @override
  void dispose() {
    _event.removeListener(_onEvent);
    _event.dispose();
    _data.dispose();
    _tables.dispose();
    _filter.dispose();
    _search.dispose();
    _envelopePlayed.dispose();
    _entrance.dispose();
    _bars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_event, _data, _tables, _filter, _search]),
    builder: (context, _) {
      final view = _view();
      return AccountScaffold(
        title: GuestsTexts.title,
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
      icon: const Icon(Icons.person_add_alt_outlined),
      label: const Text(GuestsTexts.addGuest),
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
    final state = _data.stateOf(PlanSection.guests);
    if (state != null && state.phase == SectionPhase.error) {
      return (
        content: EntrySlot(
          slot: 1,
          child: GuestsErrorCard(
            name: GuestsTexts.name,
            failure: state.failure!,
            onRetry: () => _data.retry(PlanSection.guests),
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
            label: GuestsTexts.loading,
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
    final data = state.data!;
    final rows = guestRowsOf(data.guestItems, data.rsvpItems);

    final children = <Widget>[
      if (archived) ...[
        const EntrySlot(
          slot: 0,
          child: InfoNote(
            GuestsTexts.archivedNote,
            live: false,
            icon: Icons.archive_outlined,
          ),
        ),
        const SizedBox(height: 10),
      ],
    ];

    if (rows.isEmpty) {
      children.addAll(_empty(writable));
      return (content: _column(children), fab: false);
    }

    final query = _search.text;
    final searched = rows
        .where((r) => matchesSearch(r.guest.value.name, query))
        .toList();
    final selected = _filter.value;
    final shown = selected == null
        ? searched
        : searched.where((r) => r.status == selected).toList();

    children.addAll([
      EntrySlot(
        slot: 1,
        child: GuestSummaryHero(
          summary: attendanceOf(data.guestItems, data.rsvpItems),
        ),
      ),
      const SizedBox(height: 14),
      EntrySlot(
        slot: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GuestSearchField(controller: _search),
            const SizedBox(height: 11),
            StatusFilterRow(
              counts: statusCounts(searched),
              selected: selected,
              onSelect: _filter.select,
            ),
          ],
        ),
      ),
      const SizedBox(height: 15),
      EntrySlot(
        slot: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _listHeader(shown.length, collapse(query)),
            const SizedBox(height: 8),
            GuestListCard(
              rows: shown,
              onOpen: writable ? (r) => _openGuest(r.guest.value.id) : null,
              onStatus: writable ? _openSheet : null,
              tableNameOf: _tableNameOf,
            ),
          ],
        ),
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
      // P-6.12'deki hale zarfın arkasında; yerleşimi değiştirmez.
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
          Envelope(played: _envelopePlayed),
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
            GuestsTexts.emptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 22,
              color: Palette.burgundy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            writable ? GuestsTexts.emptyText : GuestsTexts.emptyArchived,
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
              label: GuestsTexts.addGuest,
              icon: Icons.person_add_alt_outlined,
              onPressed: _openNew,
            ),
          ],
        ),
      ),
  ];

  Widget _listHeader(int count, String query) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      const Text(
        GuestsTexts.list,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Palette.ink,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          query.isEmpty
              ? GuestsTexts.people(count)
              : GuestsTexts.results(query, count),
          textAlign: TextAlign.right,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _muted13,
        ),
      ),
    ],
  );
}
