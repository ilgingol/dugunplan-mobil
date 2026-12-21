import '../../../core/firebase/collections.dart';
import '../../../core/model/enums.dart';
import '../../../core/model/map_reader.dart';

/// vendor_services koleksiyonu. Fiyat isteğe bağlıdır; yoksa teklif istenir.
class VendorService {
  const VendorService({
    required this.id,
    required this.vendorUid,
    required this.name,
    required this.category,
    required this.city,
    this.priceKurus,
    required this.active,
  });

  factory VendorService.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'vendorUid',
      'name',
      'category',
      'city',
      'priceKurus',
      'active',
    });
    return VendorService(
      id: r.listingDocumentId(id),
      vendorUid: r.id('vendorUid'),
      name: r.text('name', min: 2, max: 80),
      category: r.choice('category', ServiceCategory.values),
      city: r.text('city', min: 2, max: 40),
      priceKurus: r.optionalKurus('priceKurus'),
      active: r.boolean('active'),
    );
  }

  static const collection = Collections.vendorServices;

  final String id;
  final String vendorUid;
  final String name;
  final ServiceCategory category;
  final String city;
  final int? priceKurus;
  final bool active;

  Map<String, Object?> _fields() => {
    'vendorUid': vendorUid,
    'name': name,
    'category': category.name,
    'city': city,
    'priceKurus': ?priceKurus,
    'active': active,
  };

  Map<String, Object?> toMap() =>
      VendorService.fromMap(id, _fields())._fields();

  VendorService copyWith({
    String? name,
    ServiceCategory? category,
    String? city,
    int? priceKurus,
    bool clearPriceKurus = false,
    bool? active,
  }) => VendorService(
    id: id,
    vendorUid: vendorUid,
    name: name ?? this.name,
    category: category ?? this.category,
    city: city ?? this.city,
    priceKurus: clearPriceKurus ? null : priceKurus ?? this.priceKurus,
    active: active ?? this.active,
  );

  @override
  bool operator ==(Object other) =>
      other is VendorService &&
      other.id == id &&
      other.vendorUid == vendorUid &&
      other.name == name &&
      other.category == category &&
      other.city == city &&
      other.priceKurus == priceKurus &&
      other.active == active;

  @override
  int get hashCode =>
      Object.hash(id, vendorUid, name, category, city, priceKurus, active);
}
