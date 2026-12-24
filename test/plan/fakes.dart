import 'dart:async';

import 'package:dugunplan/core/model/enums.dart';
import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/budget/domain/budget.dart';
import 'package:dugunplan/features/budget/domain/budget_repository.dart';
import 'package:dugunplan/features/budget/domain/expense.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/guest_repository.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/plan/presentation/plan_links.dart';
import 'package:dugunplan/features/seating/domain/seat_release.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:dugunplan/features/seating/domain/table_repository.dart';
import 'package:dugunplan/features/tasks/domain/plan_task.dart';
import 'package:dugunplan/features/tasks/domain/task_repository.dart';

/// P-5.10: planlama depolarının sahteleri; Firebase'e bağlanmaz. Sunucu,
/// önbellek, bekleyen yazma, hata ve geciken yanıt üretebilir. Aynı akışın
/// birden çok abonesi olabilir; emit ve fail bütün açık abonelere gider.

Synced<T> s<T>(T value, {bool pending = false}) =>
    Synced(value, hasPendingWrites: pending);

SyncedList<T> slist<T>(List<Synced<T>> items, {bool cache = false}) =>
    SyncedList(items: items, isFromCache: cache);

SyncedList<T> values<T>(List<T> items, {bool cache = false}) =>
    slist([for (final i in items) s(i)], cache: cache);

SyncedDoc<T> sdoc<T>(T? value, {bool cache = false, bool pending = false}) =>
    SyncedDoc(
      item: value == null ? null : s(value, pending: pending),
      isFromCache: cache,
    );

PlanTask task(
  String id,
  String title, {
  String? due,
  bool done = false,
  String eventId = 'd1',
}) =>
    PlanTask(id: id, eventId: eventId, title: title, dueDate: due, done: done);

Expense expense(String id, int kurus, {String eventId = 'd1'}) => Expense(
  id: id,
  eventId: eventId,
  category: ServiceCategory.venue,
  amountKurus: kurus,
);

Budget budget(int kurus, {String id = 'd1'}) =>
    Budget(id: id, targetKurus: kurus);

Guest guest(String id, {String? table, String eventId = 'd1'}) =>
    Guest(id: id, eventId: eventId, name: 'Davetli $id', tableId: table);

Rsvp rsvp(String guestId, RsvpStatus status, {String eventId = 'd1'}) =>
    Rsvp(id: guestId, eventId: eventId, status: status);

SeatingTable table(String id, {String eventId = 'd1'}) => SeatingTable(
  id: id,
  eventId: eventId,
  label: 'Masa $id',
  capacity: 10,
  guestIds: const [],
);

/// Bir akış türünün sahte kaynağı; anahtar düğün kimliğidir.
class Feed<T> {
  Feed(this.initial);

  /// Abonelikte hemen gönderilir; null ise hiçbir şey gelmez.
  T? initial;

  final open = <String, List<StreamController<T>>>{};
  final listens = <String, int>{};
  final cancels = <String, int>{};

  int listenCount([String id = 'd1']) => listens[id] ?? 0;
  int cancelCount([String id = 'd1']) => cancels[id] ?? 0;
  int openCount([String id = 'd1']) => open[id]?.length ?? 0;

  Stream<T> watch(String id) {
    listens[id] = (listens[id] ?? 0) + 1;
    late final StreamController<T> controller;
    final first = initial;
    controller = StreamController<T>(
      onListen: () {
        if (first != null) controller.add(first);
      },
      onCancel: () {
        open[id]?.remove(controller);
        cancels[id] = (cancels[id] ?? 0) + 1;
      },
    );
    (open[id] ??= []).add(controller);
    return controller.stream;
  }

  void emit(T value, {String id = 'd1'}) {
    for (final c in [...?open[id]]) {
      c.add(value);
    }
  }

  void fail(DataFailure failure, {String id = 'd1'}) {
    for (final c in [...?open[id]]) {
      c.addError(DataException(failure));
    }
  }
}

class FakeBudgetRepository implements BudgetRepository {
  final budgets = Feed<SyncedDoc<Budget>>(sdoc<Budget>(null));
  final expenses = Feed<SyncedList<Expense>>(values<Expense>(const []));

  @override
  Stream<SyncedDoc<Budget>> watchBudget(String eventId) =>
      budgets.watch(eventId);

  @override
  Stream<SyncedList<Expense>> watchExpenses(String eventId) =>
      expenses.watch(eventId);

  // P-6.9: yazmalar ack() veya fail() çağrılana kadar bekler.
  final writes = <PendingWrite>[];
  int _ids = 0;

  PendingWrite get lastWrite => writes.last;

  @override
  String newExpenseId() => 'g${++_ids}';

  Future<void> _write(String kind, Object args) {
    final write = PendingWrite(kind, args);
    writes.add(write);
    return write.future;
  }

  @override
  Future<void> setTarget(String eventId, int targetKurus) =>
      _write('setTarget', (eventId, targetKurus));

  @override
  Future<void> saveExpense(Expense expense) => _write('save', expense);

  @override
  Future<void> deleteExpense(String expenseId) => _write('delete', expenseId);
}

/// Sahte depodaki bekleyen yazma (P-6.9).
class PendingWrite {
  PendingWrite(this.kind, this.args, {this.seat});

  final String kind;
  final Object args;

  /// P-8.9: davetli yazmalarındaki koltuk bırakma; args biçimi değişmez.
  final SeatRelease? seat;
  final _completer = Completer<void>();

  Future<void> get future => _completer.future;

  void ack() => _completer.complete();

  void fail(DataFailure failure) =>
      _completer.completeError(DataException(failure));
}

class FakeGuestRepository implements GuestRepository {
  final guests = Feed<SyncedList<Guest>>(values<Guest>(const []));
  final rsvps = Feed<SyncedList<Rsvp>>(values<Rsvp>(const []));

  @override
  Stream<SyncedList<Guest>> watchGuests(String eventId) =>
      guests.watch(eventId);

  @override
  Stream<SyncedList<Rsvp>> watchRsvps(String eventId) => rsvps.watch(eventId);

  // P-7.9: yazmalar ack() veya fail() çağrılana kadar bekler.
  final writes = <PendingWrite>[];
  int _ids = 0;

  PendingWrite get lastWrite => writes.last;

  @override
  String newGuestId() => 'n${++_ids}';

  Future<void> _write(String kind, Object args, [SeatRelease? seat]) {
    final write = PendingWrite(kind, args, seat: seat);
    writes.add(write);
    return write.future;
  }

  /// args: (Guest, RsvpStatus?)
  @override
  Future<void> saveGuest(
    Guest guest, {
    RsvpStatus? status,
    SeatRelease? seat,
  }) => _write('save', (guest, status), seat);

  /// args: (eventId, guestId, status)
  @override
  Future<void> setStatus(
    String eventId,
    String guestId,
    RsvpStatus status, {
    SeatRelease? seat,
  }) => _write('status', (eventId, guestId, status), seat);

  /// args: (guestId, hasRsvp)
  @override
  Future<void> deleteGuest(
    String guestId, {
    required bool hasRsvp,
    SeatRelease? seat,
  }) => _write('delete', (guestId, hasRsvp), seat);
}

class FakeTableRepository implements TableRepository {
  final tables = Feed<SyncedList<SeatingTable>>(values<SeatingTable>(const []));

  @override
  Stream<SyncedList<SeatingTable>> watchTables(String eventId) =>
      tables.watch(eventId);

  // P-8.9: yazmalar ack() veya fail() çağrılana kadar bekler.
  final writes = <PendingWrite>[];
  int _ids = 0;

  PendingWrite get lastWrite => writes.last;

  Future<void> _write(String kind, Object args) {
    final write = PendingWrite(kind, args);
    writes.add(write);
    return write.future;
  }

  @override
  String newTableId() => 't${++_ids}';

  /// args: SeatingTable
  @override
  Future<void> createTable(SeatingTable table) => _write('create', table);

  /// args: (tableId, label, capacity)
  @override
  Future<void> updateTable(
    String tableId, {
    required String label,
    required int capacity,
  }) => _write('update', (tableId, label, capacity));

  /// args: (tableId, guestIds)
  @override
  Future<void> seatGuests(String tableId, List<String> guestIds) =>
      _write('seat', (tableId, List<String>.of(guestIds)));

  /// args: (guestId, fromTableId, toTableId)
  @override
  Future<void> moveGuest(
    String guestId, {
    required String fromTableId,
    required String toTableId,
  }) => _write('move', (guestId, fromTableId, toTableId));

  /// args: (guestId, tableId)
  @override
  Future<void> unseatGuest(String guestId, String tableId) =>
      _write('unseat', (guestId, tableId));

  /// args: (tableId, guestIds)
  @override
  Future<void> deleteTable(String tableId, List<String> guestIds) =>
      _write('delete', (tableId, List<String>.of(guestIds)));
}

class FakeTaskRepository implements TaskRepository {
  final tasks = Feed<SyncedList<PlanTask>>(values<PlanTask>(const []));

  @override
  Stream<SyncedList<PlanTask>> watchTasks(String eventId) =>
      tasks.watch(eventId);
}

/// Bölüm haritası ikamesi: çağrılan açıcıları ve düğün kimliklerini kaydeder.
class FakeLinks {
  final opened = <(PlanSection, String)>[];

  Map<PlanSection, PlanOpener> of(Iterable<PlanSection> sections) => {
    for (final section in sections)
      section: (context, id) => opened.add((section, id)),
  };

  Map<PlanSection, PlanOpener> get all => of(PlanSection.values);
}
