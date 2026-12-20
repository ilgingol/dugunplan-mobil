// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/vendors.dart';

final class VendorDto implements RecordCodec<Vendor> {
  const VendorDto();
  @override
  String get collection => Collections.vendors;
  @override
  Vendor decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'name',
      'nameNormalized',
      'city',
      'category',
      'description',
      'active',
      'createdAt',
      'updatedAt',
    });
    final v = Vendor(
      id: id,
      name: r.text('name', max: 120),
      nameNormalized: r.text('nameNormalized', max: 120),
      city: r.text('city', max: 120),
      category: r.text(
        'category',
        values: const {'venue', 'photo', 'catering', 'music', 'decor'},
      ),
      description: r.text('description', max: 1000),
      active: r.flag('active'),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );

    return v;
  }

  @override
  Fields encode(Vendor v) {
    final result = <String, Object?>{
      'name': v.name,
      'nameNormalized': v.nameNormalized,
      'city': v.city,
      'category': v.category,
      'description': v.description,
      'active': v.active,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
