import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/model/confirmed_hold.dart';
import '../../../core/model/synced.dart';
import '../../budget/domain/budget.dart';
import '../../budget/domain/budget_repository.dart';
import '../../budget/domain/expense.dart';
import '../../guests/domain/guest.dart';
import '../../guests/domain/guest_repository.dart';
import '../../guests/domain/rsvp.dart';
import '../../seating/domain/seating_table.dart';
import '../../seating/domain/table_repository.dart';
import '../../tasks/domain/plan_task.dart';
import '../../tasks/domain/task_repository.dart';
import 'plan_links.dart';

enum SectionPhase { loading, shown, error }

/// Bir bölümün son görüntüleri. Henüz görüntü vermemiş akış boş sayılır.
class SectionData {
  SyncedList<PlanTask>? tasks;
  SyncedDoc<Budget>? budget;
  SyncedList<Expense>? expenses;
  SyncedList<Guest>? guests;
  SyncedList<Rsvp>? rsvps;
  SyncedList<SeatingTable>? tables;

  List<Synced<PlanTask>> get taskItems => tasks?.items ?? const [];
  List<Synced<Expense>> get expenseItems => expenses?.items ?? const [];
  List<Synced<Guest>> get guestItems => guests?.items ?? const [];
  List<Synced<Rsvp>> get rsvpItems => rsvps?.items ?? const [];
  List<Synced<SeatingTable>> get tableItems => tables?.items ?? const [];

  final _seating = ConfirmedHold<SeatingLists>();

  /// Masa, davetli veya yanıt listesinde bekleyen yazma var.
  bool get seatingPending =>
      tableItems.any((t) => t.hasPendingWrites) ||
      guestItems.any((g) => g.hasPendingWrites) ||
      rsvpItems.any((r) => r.hasPendingWrites);

  /// Saklanan listelerdeki bir masa listeden çıkmış, ama onaylı bir davetli
  /// hâlâ onu gösteriyor: masa silme yazmasının davetli kısmı henüz gelmedi
  /// (masa ve davetli akışları ayrı görüntü verir). Silinen masa listede
  /// bekleme işareti bırakmadığı için bu ara durum ayrıca tanınır.
  bool get _tableLeftEarly {
    final held = _seating.value;
    if (held == null) return false;
    final ids = {for (final t in tableItems) t.value.id};
    final gone = {
      for (final t in held.tables)
        if (!ids.contains(t.value.id)) t.value.id,
    };
    if (gone.isEmpty) return false;
    return guestItems.any(
      (g) => !g.hasPendingWrites && gone.contains(g.value.tableId),
    );
  }

  bool get _seatingUnsettled => seatingPending || _tableLeftEarly;

  /// Masa özetlerinin hesaplandığı listeler (P-8.12): bekleyen yazma varken
  /// son onaylı listeler, saklanan yoksa veya bekleyen yoksa güncel listeler.
  SeatingLists get seatingBasis {
    final held = _seating.value;
    if (held != null && _seatingUnsettled) return held;
    return (tables: tableItems, guests: guestItems, rsvps: rsvpItems);
  }

  /// Masa, davetli ve yanıt akışları birer görüntü verdiyse güncel listeleri
  /// saklamayı dener; bekleyen yazma varsa saklanan değişmez.
  void holdSeating() {
    if (tables == null || guests == null || rsvps == null) return;
    _seating.update((
      tables: List.of(tableItems),
      guests: List.of(guestItems),
      rsvps: List.of(rsvpItems),
    ), pending: _seatingUnsettled);
  }
}

/// Masa özetlerinin girdisi.
typedef SeatingLists = ({
  List<Synced<SeatingTable>> tables,
  List<Synced<Guest>> guests,
  List<Synced<Rsvp>> rsvps,
});

class SectionState {
  const SectionState(this.phase, {this.failure, this.data});

  final SectionPhase phase;

  /// error durumunda hatanın türü.
  final DataFailure? failure;

  /// shown durumunda bölümün verisi.
  final SectionData? data;
}

/// Bir akış: görüntüyü bölümün verisine yazar.
class _Feed {
  _Feed(this.open, this.store, {this.main = false});

  final Stream<Object> Function() open;
  final void Function(SectionData data, Object value) store;
  final bool main;
  bool server = false;
}

class _Run {
  _Run(this.feeds);

  final List<_Feed> feeds;
  SectionPhase phase = SectionPhase.loading;
  DataFailure? failure;
  SectionData data = SectionData();
  final subs = <StreamSubscription<Object>>[];
  Timer? timer;
  int generation = 0;

  void cancel() {
    timer?.cancel();
    timer = null;
    for (final s in subs) {
      s.cancel();
    }
    subs.clear();
  }
}

/// S07 bölümlerinin abonelikleri ve durumları (P-5.8).
///
/// Yalnız bölüm haritasındaki bölümler abonelik kurar. Bir bölüm, kullandığı
/// her akıştan sunucu görüntüsü gelince ya da ana akışından önbellekten
/// belge içeren görüntü gelince gösterilir. Önbellekten gelen boş görüntü
/// bölümü göstermez. 10 saniyede gösterilemeyen bölüm network hatası verir;
/// sonradan gelen görüntü bu kurala göre hatanın yerini alır. Akış hatası
/// yalnız o bölümü etkiler.
class PlanViewModel extends ChangeNotifier {
  PlanViewModel({
    required this._sections,
    required this._eventId,
    required this._budgets,
    required this._guests,
    required this._tables,
    required this._tasks,
    this.timeout = const Duration(seconds: 10),
  }) {
    _startAll();
  }

  final Set<PlanSection> _sections;
  final String _eventId;
  final BudgetRepository Function() _budgets;
  final GuestRepository Function() _guests;
  final TableRepository Function() _tables;
  final TaskRepository Function() _tasks;
  final Duration timeout;

  final _runs = <PlanSection, _Run>{};
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Haritada olmayan bölüm için null ("Yakında").
  SectionState? stateOf(PlanSection section) {
    if (!_sections.contains(section)) return null;
    final run = _runs[section];
    if (run == null) return const SectionState(SectionPhase.loading);
    return SectionState(
      run.phase,
      failure: run.failure,
      data: run.phase == SectionPhase.shown ? run.data : null,
    );
  }

  List<_Feed> _feedsOf(PlanSection section) {
    final id = _eventId;
    _Feed guestsFeed({bool main = false}) => _Feed(
      () => _guests().watchGuests(id),
      (d, v) => d.guests = v as SyncedList<Guest>,
      main: main,
    );
    _Feed rsvpsFeed() => _Feed(
      () => _guests().watchRsvps(id),
      (d, v) => d.rsvps = v as SyncedList<Rsvp>,
    );
    return switch (section) {
      PlanSection.tasks => [
        _Feed(
          () => _tasks().watchTasks(id),
          (d, v) => d.tasks = v as SyncedList<PlanTask>,
          main: true,
        ),
      ],
      PlanSection.budget => [
        _Feed(
          () => _budgets().watchBudget(id),
          (d, v) => d.budget = v as SyncedDoc<Budget>,
          main: true,
        ),
        _Feed(
          () => _budgets().watchExpenses(id),
          (d, v) => d.expenses = v as SyncedList<Expense>,
          main: true,
        ),
      ],
      PlanSection.guests => [guestsFeed(main: true), rsvpsFeed()],
      PlanSection.tables => [
        _Feed(
          () => _tables().watchTables(id),
          (d, v) => d.tables = v as SyncedList<SeatingTable>,
          main: true,
        ),
        guestsFeed(),
        rsvpsFeed(),
      ],
    };
  }

  void _startAll() {
    for (final section in PlanSection.values) {
      if (_sections.contains(section)) _start(section);
    }
  }

  void _start(PlanSection section) {
    final run = _Run(_feedsOf(section));
    final previous = _runs[section];
    if (previous != null) {
      previous.cancel();
      run.generation = previous.generation + 1;
    }
    _runs[section] = run;
    final generation = run.generation;
    bool current() => !_disposed && _runs[section] == run;
    run.timer = Timer(timeout, () {
      if (!current() || run.phase != SectionPhase.loading) return;
      run.phase = SectionPhase.error;
      run.failure = DataFailure.network;
      _notify();
    });
    for (final feed in run.feeds) {
      run.subs.add(
        feed.open().listen(
          (value) {
            if (!current() || run.generation != generation) return;
            _onValue(run, feed, value);
          },
          onError: (Object error) {
            if (!current() || run.generation != generation) return;
            run.cancel();
            run.phase = SectionPhase.error;
            run.failure = error is DataException
                ? error.failure
                : DataFailure.unknown;
            run.data = SectionData();
            _notify();
          },
        ),
      );
    }
  }

  static bool _fromCache(Object value) => switch (value) {
    SyncedList(:final isFromCache) => isFromCache,
    SyncedDoc(:final isFromCache) => isFromCache,
    _ => true,
  };

  static bool _hasDocs(Object value) => switch (value) {
    SyncedList(:final items) => items.isNotEmpty,
    SyncedDoc(:final item) => item != null,
    _ => false,
  };

  void _onValue(_Run run, _Feed feed, Object value) {
    feed.store(run.data, value);
    // P-8.12: yalnız tables bölümünde üç akış da bulunur.
    run.data.holdSeating();
    final cache = _fromCache(value);
    if (!cache) feed.server = true;
    if (run.phase != SectionPhase.shown) {
      final ready =
          run.feeds.every((f) => f.server) ||
          (feed.main && cache && _hasDocs(value));
      if (!ready) return;
      run.timer?.cancel();
      run.phase = SectionPhase.shown;
      run.failure = null;
    }
    _notify();
  }

  /// Bölüm hatasındaki "Tekrar dene": yalnız o bölüm yeniden başlar.
  void retry(PlanSection section) {
    if (!_runs.containsKey(section)) return;
    _start(section);
    _notify();
  }

  /// Bütün abonelikler kapanır ve veriler bırakılır.
  void stop() {
    for (final run in _runs.values) {
      run.cancel();
    }
    _runs.clear();
    _notify();
  }

  /// Bütün bölümler 10 saniyelik süreleriyle yeniden başlar.
  void restart() {
    for (final run in _runs.values) {
      run.cancel();
    }
    _runs.clear();
    _startAll();
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final run in _runs.values) {
      run.cancel();
    }
    _runs.clear();
    super.dispose();
  }
}
