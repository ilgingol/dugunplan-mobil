// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/payments.dart';

final class PaymentDto implements RecordCodec<Payment> {
  const PaymentDto();
  @override
  String get collection => Collections.payments;
  @override
  Payment decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'bookingId',
      'amountMinor',
      'method',
      'paidAt',
      'note',
      'createdAt',
      'updatedAt',
    });
    final v = Payment(
      id: id,
      eventId: r.text('eventId', max: 120),
      bookingId: r.text('bookingId', max: 120),
      amountMinor: r.number('amountMinor', 1, 1000000000),
      method: r.text('method', values: const {'cash', 'transfer', 'card'}),
      paidAt: r.instant('paidAt'),
      note: r.text('note', max: 1000),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );

    return v;
  }

  @override
  Fields encode(Payment v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'bookingId': v.bookingId,
      'amountMinor': v.amountMinor,
      'method': v.method,
      'paidAt': v.paidAt.toUtc(),
      'note': v.note,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
