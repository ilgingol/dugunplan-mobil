// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/vendor_services.dart';

final class VendorServiceDto implements RecordCodec<VendorService> {
  const VendorServiceDto();
  @override
  String get collection => Collections.vendorServices;
  @override
  VendorService decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'vendorUid',
      'venueId',
      'name',
      'category',
      'priceMinor',
      'active',
      'description',
      'createdAt',
      'updatedAt',
    });
    final v = VendorService(
      id: id,
      vendorUid: r.text('vendorUid', max: 120),
      venueId: map['venueId'] == null ? null : r.text('venueId', max: 120),
      name: r.text('name', max: 120),
      category: r.text(
        'category',
        values: const {'venue', 'photo', 'catering', 'music', 'decor'},
      ),
      priceMinor: r.number('priceMinor', 0, 1000000000),
      active: r.flag('active'),
      description: r.text('description', max: 1000),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );

    return v;
  }

  @override
  Fields encode(VendorService v) {
    final result = <String, Object?>{
      'vendorUid': v.vendorUid,
      'venueId': v.venueId,
      'name': v.name,
      'category': v.category,
      'priceMinor': v.priceMinor,
      'active': v.active,
      'description': v.description,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
