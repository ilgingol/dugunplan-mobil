// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/quotes.dart';

final class QuoteDto implements RecordCodec<Quote> {
  const QuoteDto();
  @override
  String get collection => Collections.quotes;
  @override
  Quote decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'vendorUid',
      'serviceId',
      'dateKey',
      'message',
      'status',
      'offeredPriceMinor',
      'offeredAt',
      'createdAt',
      'updatedAt',
    });
    final v = Quote(
      id: id,
      eventId: r.text('eventId', max: 120),
      vendorUid: r.text('vendorUid', max: 120),
      serviceId: r.text('serviceId', max: 120),
      dateKey: r.day('dateKey'),
      message: r.text('message', max: 1000),
      status: r.text(
        'status',
        values: const {'requested', 'offered', 'rejected', 'accepted'},
      ),
      offeredPriceMinor: map['offeredPriceMinor'] == null
          ? null
          : r.number('offeredPriceMinor', 0, 1000000000),
      offeredAt: map['offeredAt'] == null ? null : r.instant('offeredAt'),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );
    if (id != '${v.eventId}_${v.serviceId}_${v.dateKey}' ||
        (v.offeredAt == null) != (v.offeredPriceMinor == null) ||
        (v.status == 'requested' && v.offeredAt != null) ||
        ({'accepted', 'offered'}.contains(v.status) && v.offeredAt == null)) {
      r.invalid('status');
    }
    return v;
  }

  @override
  Fields encode(Quote v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'vendorUid': v.vendorUid,
      'serviceId': v.serviceId,
      'dateKey': v.dateKey,
      'message': v.message,
      'status': v.status,
      'offeredPriceMinor': v.offeredPriceMinor,
      'offeredAt': v.offeredAt?.toUtc(),
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
