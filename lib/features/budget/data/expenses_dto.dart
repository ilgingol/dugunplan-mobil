// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/expenses.dart';

final class ExpenseDto implements RecordCodec<Expense> {
  const ExpenseDto();
  @override
  String get collection => Collections.expenses;
  @override
  Expense decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'budgetId',
      'category',
      'title',
      'amountMinor',
      'expenseDate',
      'createdAt',
      'updatedAt',
    });
    final v = Expense(
      id: id,
      eventId: r.text('eventId', max: 120),
      budgetId: r.text('budgetId', max: 120),
      category: r.text(
        'category',
        values: const {'venue', 'photo', 'catering', 'music', 'decor', 'other'},
      ),
      title: r.text('title', max: 120),
      amountMinor: r.number('amountMinor', 1, 1000000000),
      expenseDate: r.instant('expenseDate'),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );
    if (v.budgetId != '${v.eventId}_${v.category}') r.invalid('budgetId');
    return v;
  }

  @override
  Fields encode(Expense v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'budgetId': v.budgetId,
      'category': v.category,
      'title': v.title,
      'amountMinor': v.amountMinor,
      'expenseDate': v.expenseDate.toUtc(),
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
