// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/bookings.dart';

final class BookingDto implements RecordCodec<Booking> {
  const BookingDto();
  @override
  String get collection => Collections.bookings;
  @override
  Booking decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'vendorUid',
      'serviceId',
      'quoteId',
      'dateKey',
      'venueId',
      'priceMinor',
      'status',
      'createdAt',
      'updatedAt',
    });
    final v = Booking(
      id: id,
      eventId: r.text('eventId', max: 120),
      vendorUid: r.text('vendorUid', max: 120),
      serviceId: r.text('serviceId', max: 120),
      quoteId: r.text('quoteId', max: 120),
      dateKey: r.day('dateKey'),
      venueId: map['venueId'] == null ? null : r.text('venueId', max: 120),
      priceMinor: r.number('priceMinor', 0, 1000000000),
      status: r.text(
        'status',
        values: const {'confirmed', 'cancelled', 'completed'},
      ),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );
    final prefix = v.venueId == null ? 's_${v.serviceId}' : 'v_${v.venueId}';
    if (id != '${prefix}_${v.dateKey}' ||
        v.quoteId != '${v.eventId}_${v.serviceId}_${v.dateKey}') {
      r.invalid('quoteId');
    }
    return v;
  }

  @override
  Fields encode(Booking v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'vendorUid': v.vendorUid,
      'serviceId': v.serviceId,
      'quoteId': v.quoteId,
      'dateKey': v.dateKey,
      'venueId': v.venueId,
      'priceMinor': v.priceMinor,
      'status': v.status,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
