// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/budgets.dart';

final class BudgetDto implements RecordCodec<Budget> {
  const BudgetDto();
  @override
  String get collection => Collections.budgets;
  @override
  Budget decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'category',
      'limitMinor',
      'createdAt',
      'updatedAt',
    });
    final v = Budget(
      id: id,
      eventId: r.text('eventId', max: 120),
      category: r.text(
        'category',
        values: const {'venue', 'photo', 'catering', 'music', 'decor', 'other'},
      ),
      limitMinor: r.number('limitMinor', 0, 1000000000),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );
    if (id != '${v.eventId}_${v.category}') r.invalid('category');
    return v;
  }

  @override
  Fields encode(Budget v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'category': v.category,
      'limitMinor': v.limitMinor,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
