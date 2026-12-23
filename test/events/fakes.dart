import 'dart:async';

import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/domain/organizer_code.dart';
import 'package:dugunplan/features/events/domain/organizer_code_repository.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';

/// P-4.12: sahte düğün ve kod depoları yalnız testlerde bulunur; Firebase'e
/// bağlanmaz. Sunucu, önbellek, bekleyen yazma, hata ve geciken yanıt
/// durumlarını üretebilir.

/// Sabit saat: Türkiye'de 10 Ocak 2027, 12.00.
DateTime fixedNow() => DateTime.utc(2027, 1, 10, 9);

WeddingEvent wedding({
  String id = 'd1',
  String owner = 'u1',
  String title = 'Ayşe ile Mert',
  String dateKey = '2027-06-12',
  String city = 'İzmir',
  bool archived = false,
  OrganizerCode? organizer,
}) {
  final event = WeddingEvent(
    id: id,
    ownerUid: owner,
    title: title,
    dateKey: dateKey,
    city: city,
    archived: archived,
  );
  return organizer == null ? event : event.withOrganizer(organizer);
}

EventItem itemOf(WeddingEvent event, {bool pending = false}) =>
    EventItem(event: event, hasPendingWrites: pending);

EventListSnapshot listOf(
  List<WeddingEvent> events, {
  bool cache = false,
  Set<String> pending = const {},
}) => EventListSnapshot(
  items: [for (final e in events) itemOf(e, pending: pending.contains(e.id))],
  isFromCache: cache,
);

EventSnapshot docOf(
  WeddingEvent? event, {
  bool cache = false,
  bool pending = false,
}) => EventSnapshot(
  item: event == null ? null : itemOf(event, pending: pending),
  isFromCache: cache,
);

const selin = OrganizerCode(
  code: '7K3Q9XMP',
  uid: 'uid2',
  displayName: 'Selin Kaya',
);

class FakeEventRepository implements EventRepository {
  FakeEventRepository({
    EventListSnapshot? owned,
    EventListSnapshot? assigned,
    Map<String, EventSnapshot>? docs,
  }) : owned = owned ?? listOf(const []),
       assigned = assigned ?? listOf(const []),
       docs = docs ?? {};

  /// Abonelikte hemen gönderilecek görüntüler; null ise hiçbir şey gelmez.
  EventListSnapshot? owned;
  EventListSnapshot? assigned;
  final Map<String, EventSnapshot> docs;

  /// Her anahtarın açık aboneleri (P-5.10): aynı belge iki sayfada
  /// dinlenebilir; emit ve fail bütün açık abonelere gider.
  final lists = <String, List<StreamController<EventListSnapshot>>>{};
  final singles = <String, List<StreamController<EventSnapshot>>>{};
  final watched = <String>[];

  /// Her anahtar için iptal sayısı.
  final cancels = <String, int>{};
  final calls = <String>[];
  final args = <String, List<Object?>>{};
  final errors = <String, EventException>{};
  final gates = <String, Completer<void>>{};
  int _ids = 0;

  int count(String name) => calls.where((c) => c == name).length;

  Stream<T> _stream<T>(
    Map<String, List<StreamController<T>>> store,
    String key,
    T? initial,
  ) {
    watched.add(key);
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        if (initial != null) controller.add(initial);
      },
      onCancel: () {
        store[key]?.remove(controller);
        cancels[key] = (cancels[key] ?? 0) + 1;
      },
    );
    (store[key] ??= []).add(controller);
    return controller.stream;
  }

  static void _each<T>(
    Map<String, List<StreamController<T>>> store,
    String key,
    void Function(StreamController<T> c) action,
  ) {
    // Hiç dinlenmemiş anahtar P04'teki gibi hata verir; iptal edilmiş
    // abonelere gönderilen görüntü kaybolur.
    final open = store[key];
    if (open == null) throw StateError('$key dinlenmedi');
    for (final c in [...open]) {
      action(c);
    }
  }

  void emitOwned(EventListSnapshot s, {String uid = 'u1'}) =>
      _each(lists, 'owned:$uid', (c) => c.add(s));

  void emitAssigned(EventListSnapshot s, {String uid = 'u1'}) =>
      _each(lists, 'assigned:$uid', (c) => c.add(s));

  void emitDoc(EventSnapshot s, {String id = 'd1'}) =>
      _each(singles, 'event:$id', (c) => c.add(s));

  void failOwned(EventException e, {String uid = 'u1'}) =>
      _each(lists, 'owned:$uid', (c) => c.addError(e));

  void failAssigned(EventException e, {String uid = 'u1'}) =>
      _each(lists, 'assigned:$uid', (c) => c.addError(e));

  void failDoc(EventException e, {String id = 'd1'}) =>
      _each(singles, 'event:$id', (c) => c.addError(e));

  @override
  Stream<EventListSnapshot> watchOwned(String uid) =>
      _stream(lists, 'owned:$uid', owned);

  @override
  Stream<EventListSnapshot> watchAssigned(String uid) =>
      _stream(lists, 'assigned:$uid', assigned);

  @override
  Stream<EventSnapshot> watch(String eventId) =>
      _stream(singles, 'event:$eventId', docs[eventId]);

  Future<void> _call(String name, List<Object?> values) async {
    calls.add(name);
    args[name] = values;
    final gate = gates[name];
    if (gate != null) await gate.future;
    final error = errors[name];
    if (error != null) throw error;
  }

  @override
  String newId() => 'yeni${++_ids}';

  @override
  Future<void> create(WeddingEvent event) => _call('create', [event]);

  @override
  Future<void> updateDetails(String eventId, String title, String city) =>
      _call('updateDetails', [eventId, title, city]);

  @override
  Future<void> assignOrganizer(String eventId, OrganizerCode code) =>
      _call('assignOrganizer', [eventId, code]);

  @override
  Future<void> removeOrganizer(String eventId) =>
      _call('removeOrganizer', [eventId]);

  @override
  Future<void> archive(String eventId) => _call('archive', [eventId]);
}

class FakeOrganizerCodeRepository implements OrganizerCodeRepository {
  FakeOrganizerCodeRepository({OwnCodeSnapshot? own, this.next = 'K7Q3M9XP'})
    : own =
          own ??
          const OwnCodeSnapshot(
            codes: [
              OrganizerCode(
                code: '7K3Q9XMP',
                uid: 'u1',
                displayName: 'Ayşe Yılmaz',
              ),
            ],
            isFromCache: false,
          );

  /// Abonelikte hemen gönderilecek görüntü; null ise hiçbir şey gelmez.
  OwnCodeSnapshot? own;

  /// create ve regenerate'in üreteceği kod.
  String next;

  final watchers = <String, StreamController<OwnCodeSnapshot>>{};
  final watched = <String>[];
  final calls = <String>[];
  final args = <String, List<Object?>>{};
  final errors = <String, EventException>{};
  final gates = <String, Completer<void>>{};

  /// lookup sonuçları; listede olmayan kod için null.
  final lookups = <String, OrganizerCode>{};

  /// shareTextProvider ikamesine gelen metinler.
  final shared = <String>[];

  int count(String name) => calls.where((c) => c == name).length;

  void emit(OwnCodeSnapshot s, {String uid = 'u1'}) => watchers[uid]!.add(s);

  void fail(EventException e, {String uid = 'u1'}) =>
      watchers[uid]!.addError(e);

  Future<void> _call(String name, List<Object?> values) async {
    calls.add(name);
    args[name] = values;
    final gate = gates[name];
    if (gate != null) await gate.future;
    final error = errors[name];
    if (error != null) throw error;
  }

  @override
  Stream<OwnCodeSnapshot> watchOwn(String uid) {
    watched.add(uid);
    late final StreamController<OwnCodeSnapshot> controller;
    controller = StreamController<OwnCodeSnapshot>(
      onListen: () {
        if (own != null) controller.add(own!);
      },
    );
    watchers[uid] = controller;
    return controller.stream;
  }

  @override
  Future<OrganizerCode?> lookup(String code) async {
    await _call('lookup', [code]);
    return lookups[code];
  }

  Future<OrganizerCode> _issue(
    String name,
    String uid,
    String displayName,
  ) async {
    await _call(name, [uid, displayName]);
    final code = OrganizerCode(code: next, uid: uid, displayName: displayName);
    final watcher = watchers[uid];
    if (watcher != null && !watcher.isClosed) {
      watcher.add(OwnCodeSnapshot(codes: [code], isFromCache: false));
    }
    return code;
  }

  @override
  Future<OrganizerCode> create(String uid, String displayName) =>
      _issue('create', uid, displayName);

  @override
  Future<OrganizerCode> regenerate(String uid, String displayName) =>
      _issue('regenerate', uid, displayName);

  @override
  Future<void> syncName(String code, String displayName) =>
      _call('syncName', [code, displayName]);
}
