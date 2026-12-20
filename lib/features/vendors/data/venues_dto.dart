// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/venues.dart';

final class VenueDto implements RecordCodec<Venue> {
  const VenueDto();
  @override
  String get collection => Collections.venues;
  @override
  Venue decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'vendorUid',
      'name',
      'city',
      'address',
      'capacity',
      'active',
      'createdAt',
      'updatedAt',
    });
    final v = Venue(
      id: id,
      vendorUid: r.text('vendorUid', max: 120),
      name: r.text('name', max: 120),
      city: r.text('city', max: 120),
      address: r.text('address', max: 120),
      capacity: r.number('capacity', 1, 10000),
      active: r.flag('active'),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );

    return v;
  }

  @override
  Fields encode(Venue v) {
    final result = <String, Object?>{
      'vendorUid': v.vendorUid,
      'name': v.name,
      'city': v.city,
      'address': v.address,
      'capacity': v.capacity,
      'active': v.active,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
