import '../../../core/model/synced.dart';
import 'budget.dart';
import 'expense.dart';

/// Bütçe hedefi ve giderlerin okuması (P-5.1). Yazma yöntemleri P06'da
/// eklenir. Hatalar akışta DataException olarak bildirilir.
abstract interface class BudgetRepository {
  Stream<SyncedDoc<Budget>> watchBudget(String eventId);

  Stream<SyncedList<Expense>> watchExpenses(String eventId);
}
