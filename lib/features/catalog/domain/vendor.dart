import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

/// vendors koleksiyonu. Belge kimliği tedarikçinin uid değeridir.
class Vendor {
  const Vendor({
    required this.id,
    required this.businessName,
    required this.city,
    required this.active,
  });

  factory Vendor.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'businessName',
      'city',
      'active',
    });
    return Vendor(
      id: r.documentId(id),
      businessName: r.text('businessName', min: 2, max: 80),
      city: r.text('city', min: 2, max: 40),
      active: r.boolean('active'),
    );
  }

  static const collection = Collections.vendors;

  /// Tedarikçi hesabının uid değeri.
  final String id;
  final String businessName;
  final String city;
  final bool active;

  String get uid => id;

  Map<String, Object?> _fields() => {
    'businessName': businessName,
    'city': city,
    'active': active,
  };

  Map<String, Object?> toMap() => Vendor.fromMap(id, _fields())._fields();

  Vendor copyWith({String? businessName, String? city, bool? active}) => Vendor(
    id: id,
    businessName: businessName ?? this.businessName,
    city: city ?? this.city,
    active: active ?? this.active,
  );

  @override
  bool operator ==(Object other) =>
      other is Vendor &&
      other.id == id &&
      other.businessName == businessName &&
      other.city == city &&
      other.active == active;

  @override
  int get hashCode => Object.hash(id, businessName, city, active);
}
