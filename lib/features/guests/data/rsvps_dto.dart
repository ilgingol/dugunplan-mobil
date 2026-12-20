// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/rsvps.dart';

final class RsvpDto implements RecordCodec<Rsvp> {
  const RsvpDto();
  @override
  String get collection => Collections.rsvps;
  @override
  Rsvp decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'guestId',
      'status',
      'respondedAt',
      'createdAt',
      'updatedAt',
    });
    final v = Rsvp(
      id: id,
      eventId: r.text('eventId', max: 120),
      guestId: r.text('guestId', max: 120),
      status: r.text(
        'status',
        values: const {'pending', 'accepted', 'declined'},
      ),
      respondedAt: map['respondedAt'] == null ? null : r.instant('respondedAt'),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );
    if (id != v.guestId) r.invalid('guestId');
    return v;
  }

  @override
  Fields encode(Rsvp v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'guestId': v.guestId,
      'status': v.status,
      'respondedAt': v.respondedAt?.toUtc(),
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
