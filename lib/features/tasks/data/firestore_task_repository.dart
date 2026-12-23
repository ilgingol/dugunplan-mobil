import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/synced_snapshots.dart';
import '../../../core/model/synced.dart';
import '../domain/plan_task.dart';
import '../domain/task_repository.dart';

/// Firestore ile TaskRepository (P-5.4).
class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<SyncedList<PlanTask>> watchTasks(String eventId) =>
      watchByEvent(_db, PlanTask.collection, eventId, PlanTask.fromMap);
}
