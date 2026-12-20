// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/tables.dart';

final class SeatingTableDto implements RecordCodec<SeatingTable> {
  const SeatingTableDto();
  @override
  String get collection => Collections.tables;
  @override
  SeatingTable decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'name',
      'capacity',
      'guestIds',
      'lastChangedGuestId',
      'createdAt',
      'updatedAt',
    });
    final v = SeatingTable(
      id: id,
      eventId: r.text('eventId', max: 120),
      name: r.text('name', max: 120),
      capacity: r.number('capacity', 1, 12),
      guestIds: r.seats('guestIds'),
      lastChangedGuestId: map['lastChangedGuestId'] == null
          ? null
          : r.text('lastChangedGuestId', max: 120),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );

    return v;
  }

  @override
  Fields encode(SeatingTable v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'name': v.name,
      'capacity': v.capacity,
      'guestIds': v.guestIds,
      'lastChangedGuestId': v.lastChangedGuestId,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
