// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/events.dart';

final class WeddingEventDto implements RecordCodec<WeddingEvent> {
  const WeddingEventDto();
  @override
  String get collection => Collections.events;
  @override
  WeddingEvent decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'ownerUid',
      'organizerUid',
      'title',
      'dateKey',
      'city',
      'archived',
      'createdAt',
      'updatedAt',
    });
    final v = WeddingEvent(
      id: id,
      ownerUid: r.text('ownerUid', max: 120),
      organizerUid: map['organizerUid'] == null
          ? null
          : r.text('organizerUid', max: 120),
      title: r.text('title', max: 120),
      dateKey: r.day('dateKey'),
      city: r.text('city', max: 120),
      archived: r.flag('archived'),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );

    return v;
  }

  @override
  Fields encode(WeddingEvent v) {
    final result = <String, Object?>{
      'ownerUid': v.ownerUid,
      'organizerUid': v.organizerUid,
      'title': v.title,
      'dateKey': v.dateKey,
      'city': v.city,
      'archived': v.archived,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
