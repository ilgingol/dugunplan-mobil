import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/synced_snapshots.dart';
import '../../../core/model/synced.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';
import '../domain/expense.dart';

/// Firestore ile BudgetRepository (P-5.4, P-6.2).
class FirestoreBudgetRepository implements BudgetRepository {
  FirestoreBudgetRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<SyncedDoc<Budget>> watchBudget(String eventId) =>
      watchDoc(_db, Budget.collection, eventId, Budget.fromMap);

  @override
  Stream<SyncedList<Expense>> watchExpenses(String eventId) =>
      watchByEvent(_db, Expense.collection, eventId, Expense.fromMap);

  @override
  String newExpenseId() => _db.collection(Expense.collection).doc().id;

  Future<void> _run(String collection, Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      throw mapDataError(collection, e);
    }
  }

  @override
  Future<void> setTarget(String eventId, int targetKurus) =>
      _run(Budget.collection, () {
        // Model doğrulaması: geçersiz tutar Firestore'a gönderilmez.
        final map = Budget(id: eventId, targetKurus: targetKurus).toMap();
        return _db.collection(Budget.collection).doc(eventId).set(map);
      });

  @override
  Future<void> saveExpense(Expense expense) => _run(Expense.collection, () {
    final map = expense.toMap();
    return _db.collection(Expense.collection).doc(expense.id).set(map);
  });

  @override
  Future<void> deleteExpense(String expenseId) => _run(
    Expense.collection,
    () => _db.collection(Expense.collection).doc(expenseId).delete(),
  );
}
