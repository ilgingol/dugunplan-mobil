import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/synced_snapshots.dart';
import '../../../core/model/synced.dart';
import '../../guests/domain/guest.dart';
import '../domain/seating_rules.dart';
import '../domain/seating_table.dart';
import '../domain/table_repository.dart';

/// Firestore ile TableRepository (P-5.4, P-8.2).
class FirestoreTableRepository implements TableRepository {
  FirestoreTableRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<SyncedList<SeatingTable>> watchTables(String eventId) =>
      watchByEvent(_db, SeatingTable.collection, eventId, SeatingTable.fromMap);

  @override
  String newTableId() => _db.collection(SeatingTable.collection).doc().id;

  DocumentReference<Map<String, dynamic>> _table(String id) =>
      _db.collection(SeatingTable.collection).doc(id);

  DocumentReference<Map<String, dynamic>> _guest(String id) =>
      _db.collection(Guest.collection).doc(id);

  Future<void> _run(Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      throw mapDataError(SeatingTable.collection, e);
    }
  }

  @override
  Future<void> createTable(SeatingTable table) {
    if (table.guestIds.isNotEmpty) {
      throw ArgumentError.value(table.guestIds, 'guestIds', 'boş olmalı');
    }
    return _run(() {
      // Model doğrulaması: geçersiz değer Firestore'a gönderilmez.
      final map = table.toMap();
      return _table(table.id).set(map);
    });
  }

  @override
  Future<void> updateTable(
    String tableId, {
    required String label,
    required int capacity,
  }) => _run(() {
    // Aynı sınırlar SeatingTable doğrulamasından geçer.
    SeatingTable(
      id: tableId,
      eventId: 'e',
      label: label,
      capacity: capacity,
      guestIds: const [],
    ).toMap();
    return _table(tableId).update({'label': label, 'capacity': capacity});
  });

  @override
  Future<void> seatGuests(String tableId, List<String> guestIds) {
    if (guestIds.isEmpty || guestIds.length > seatBatchLimit) {
      throw ArgumentError.value(guestIds.length, 'guestIds', '1–5 kişi');
    }
    return _run(() {
      final batch = _db.batch()
        ..update(_table(tableId), {
          'guestIds': FieldValue.arrayUnion(guestIds),
        });
      for (final id in guestIds) {
        batch.update(_guest(id), {'tableId': tableId});
      }
      return batch.commit();
    });
  }

  @override
  Future<void> moveGuest(
    String guestId, {
    required String fromTableId,
    required String toTableId,
  }) => _run(
    () =>
        (_db.batch()
              ..update(_table(fromTableId), {
                'guestIds': FieldValue.arrayRemove([guestId]),
              })
              ..update(_table(toTableId), {
                'guestIds': FieldValue.arrayUnion([guestId]),
              })
              ..update(_guest(guestId), {'tableId': toTableId}))
            .commit(),
  );

  @override
  Future<void> unseatGuest(String guestId, String tableId) => _run(
    () =>
        (_db.batch()
              ..update(_table(tableId), {
                'guestIds': FieldValue.arrayRemove([guestId]),
              })
              ..update(_guest(guestId), {'tableId': FieldValue.delete()}))
            .commit(),
  );

  @override
  Future<void> deleteTable(String tableId, List<String> guestIds) => _run(() {
    final batch = _db.batch()..delete(_table(tableId));
    for (final id in guestIds) {
      batch.update(_guest(id), {'tableId': FieldValue.delete()});
    }
    return batch.commit();
  });
}
