// P-2.1, P-2.2
final class Budget {
  final String id;
  final String eventId;
  final String category;
  final int limitMinor;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Budget({
    required this.id,
    required this.eventId,
    required this.category,
    required this.limitMinor,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class BudgetRepository {
  Stream<Budget?> watch(String id);
  Future<void> save(Budget budget);
}
