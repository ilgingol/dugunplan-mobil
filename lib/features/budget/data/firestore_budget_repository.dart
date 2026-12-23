import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/synced_snapshots.dart';
import '../../../core/model/synced.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';
import '../domain/expense.dart';

/// Firestore ile BudgetRepository (P-5.4).
class FirestoreBudgetRepository implements BudgetRepository {
  FirestoreBudgetRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<SyncedDoc<Budget>> watchBudget(String eventId) =>
      watchDoc(_db, Budget.collection, eventId, Budget.fromMap);

  @override
  Stream<SyncedList<Expense>> watchExpenses(String eventId) =>
      watchByEvent(_db, Expense.collection, eventId, Expense.fromMap);
}
