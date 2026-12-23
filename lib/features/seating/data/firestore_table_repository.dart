import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/synced_snapshots.dart';
import '../../../core/model/synced.dart';
import '../domain/seating_table.dart';
import '../domain/table_repository.dart';

/// Firestore ile TableRepository (P-5.4).
class FirestoreTableRepository implements TableRepository {
  FirestoreTableRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<SyncedList<SeatingTable>> watchTables(String eventId) =>
      watchByEvent(_db, SeatingTable.collection, eventId, SeatingTable.fromMap);
}
