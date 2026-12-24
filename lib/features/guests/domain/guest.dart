import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

/// Davetlinin tarafı (P-7.1); isteğe bağlıdır.
enum GuestSide { bride, groom, both }

/// guests koleksiyonu. Kişi bir düğüne ve en fazla bir masaya bağlıdır.
class Guest {
  const Guest({
    required this.id,
    required this.eventId,
    required this.name,
    this.phone,
    this.side,
    this.tableId,
  });

  factory Guest.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'eventId',
      'name',
      'phone',
      'side',
      'tableId',
    });
    return Guest(
      id: r.documentId(id),
      eventId: r.id('eventId'),
      name: r.text('name', min: 1, max: 80),
      phone: r.optionalPhone('phone'),
      side: r.optionalChoice('side', GuestSide.values),
      tableId: r.optionalId('tableId'),
    );
  }

  static const collection = Collections.guests;

  final String id;
  final String eventId;
  final String name;
  final String? phone;
  final GuestSide? side;
  final String? tableId;

  Map<String, Object?> _fields() => {
    'eventId': eventId,
    'name': name,
    'phone': ?phone,
    'side': ?side?.name,
    'tableId': ?tableId,
  };

  Map<String, Object?> toMap() => Guest.fromMap(id, _fields())._fields();

  Guest copyWith({
    String? name,
    String? phone,
    bool clearPhone = false,
    GuestSide? side,
    bool clearSide = false,
    String? tableId,
    bool clearTableId = false,
  }) => Guest(
    id: id,
    eventId: eventId,
    name: name ?? this.name,
    phone: clearPhone ? null : phone ?? this.phone,
    side: clearSide ? null : side ?? this.side,
    tableId: clearTableId ? null : tableId ?? this.tableId,
  );

  @override
  bool operator ==(Object other) =>
      other is Guest &&
      other.id == id &&
      other.eventId == eventId &&
      other.name == name &&
      other.phone == phone &&
      other.side == side &&
      other.tableId == tableId;

  @override
  int get hashCode => Object.hash(id, eventId, name, phone, side, tableId);
}
