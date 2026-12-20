// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/guests.dart';

final class GuestDto implements RecordCodec<Guest> {
  const GuestDto();
  @override
  String get collection => Collections.guests;
  @override
  Guest decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'name',
      'phone',
      'tableId',
      'rsvpStatus',
      'createdAt',
      'updatedAt',
    });
    final v = Guest(
      id: id,
      eventId: r.text('eventId', max: 120),
      name: r.text('name', max: 120),
      phone: map['phone'] == null ? null : r.text('phone', max: 25),
      tableId: map['tableId'] == null ? null : r.text('tableId', max: 120),
      rsvpStatus: r.text(
        'rsvpStatus',
        values: const {'pending', 'accepted', 'declined'},
      ),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );
    if (v.tableId != null && v.rsvpStatus != 'accepted') r.invalid('tableId');
    return v;
  }

  @override
  Fields encode(Guest v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'name': v.name,
      'phone': v.phone,
      'tableId': v.tableId,
      'rsvpStatus': v.rsvpStatus,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
