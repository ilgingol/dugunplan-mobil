import '../../../core/model/synced.dart';
import 'budget.dart';
import 'expense.dart';

/// Bütçe hedefi ve giderler (P-5.1 okuma, P-6.2 yazma). Hatalar akışta ve
/// Future'da DataException olarak bildirilir. Yazmalar sunucu onayıyla
/// tamamlanır.
abstract interface class BudgetRepository {
  Stream<SyncedDoc<Budget>> watchBudget(String eventId);

  Stream<SyncedList<Expense>> watchExpenses(String eventId);

  /// Yeni gider kimliği.
  String newExpenseId();

  /// budgets/{eventId} belgesine hedefi yazar.
  Future<void> setTarget(String eventId, int targetKurus);

  /// Gideri oluşturur veya belgenin tamamını yeniden yazar.
  Future<void> saveExpense(Expense expense);

  Future<void> deleteExpense(String expenseId);
}
