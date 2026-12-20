// P-2.1, P-2.2
final class Expense {
  final String id;
  final String eventId;
  final String budgetId;
  final String category;
  final String title;
  final int amountMinor;
  final DateTime expenseDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Expense({
    required this.id,
    required this.eventId,
    required this.budgetId,
    required this.category,
    required this.title,
    required this.amountMinor,
    required this.expenseDate,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class ExpenseRepository {
  Stream<Expense?> watch(String id);
  Future<void> save(Expense expense);
  Future<void> delete(String id);
}
