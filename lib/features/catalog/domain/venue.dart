import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

/// venues koleksiyonu. Fiyat isteğe bağlıdır; yoksa teklif istenir.
class Venue {
  const Venue({
    required this.id,
    required this.vendorUid,
    required this.name,
    required this.city,
    required this.capacity,
    this.priceKurus,
    required this.active,
  });

  factory Venue.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'vendorUid',
      'name',
      'city',
      'capacity',
      'priceKurus',
      'active',
    });
    return Venue(
      id: r.listingDocumentId(id),
      vendorUid: r.id('vendorUid'),
      name: r.text('name', min: 2, max: 80),
      city: r.text('city', min: 2, max: 40),
      capacity: r.integer('capacity', min: 1, max: 5000),
      priceKurus: r.optionalKurus('priceKurus'),
      active: r.boolean('active'),
    );
  }

  static const collection = Collections.venues;

  final String id;
  final String vendorUid;
  final String name;
  final String city;
  final int capacity;
  final int? priceKurus;
  final bool active;

  Map<String, Object?> _fields() => {
    'vendorUid': vendorUid,
    'name': name,
    'city': city,
    'capacity': capacity,
    'priceKurus': ?priceKurus,
    'active': active,
  };

  Map<String, Object?> toMap() => Venue.fromMap(id, _fields())._fields();

  Venue copyWith({
    String? name,
    String? city,
    int? capacity,
    int? priceKurus,
    bool clearPriceKurus = false,
    bool? active,
  }) => Venue(
    id: id,
    vendorUid: vendorUid,
    name: name ?? this.name,
    city: city ?? this.city,
    capacity: capacity ?? this.capacity,
    priceKurus: clearPriceKurus ? null : priceKurus ?? this.priceKurus,
    active: active ?? this.active,
  );

  @override
  bool operator ==(Object other) =>
      other is Venue &&
      other.id == id &&
      other.vendorUid == vendorUid &&
      other.name == name &&
      other.city == city &&
      other.capacity == capacity &&
      other.priceKurus == priceKurus &&
      other.active == active;

  @override
  int get hashCode =>
      Object.hash(id, vendorUid, name, city, capacity, priceKurus, active);
}
