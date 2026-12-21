import '../../../core/firebase/collections.dart';
import '../../../core/model/enums.dart';
import '../../../core/model/map_reader.dart';
import '../../../core/model/model_exception.dart';
import '../../../core/model/values.dart';

enum BookingStatus { confirmed, cancelled, completed }

/// bookings koleksiyonu. Belge kimliği slotId = itemType_itemId_dateKey.
/// Aynı ilan ve gün için ikinci rezervasyon aynı kimliğe düşer.
class Booking {
  const Booking({
    required this.id,
    required this.quoteId,
    required this.eventId,
    required this.vendorUid,
    required this.dateKey,
    required this.status,
    required this.priceKurus,
  });

  factory Booking.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'quoteId',
      'eventId',
      'vendorUid',
      'dateKey',
      'status',
      'priceKurus',
    });
    final dateKey = r.dateKey('dateKey');
    final slot = _slot.firstMatch(r.documentId(id));
    if (slot == null || slot[3] != dateKey) {
      throw r.error(
        'id',
        'slotId ilan türü, ilan kimliği ve günle uyumlu değil',
      );
    }
    return Booking(
      id: id,
      quoteId: r.id('quoteId'),
      eventId: r.id('eventId'),
      vendorUid: r.id('vendorUid'),
      dateKey: dateKey,
      status: r.choice('status', BookingStatus.values),
      priceKurus: r.kurus('priceKurus'),
    );
  }

  static const collection = Collections.bookings;

  /// İlan kimliği sabit biçimlidir: harf ve rakam, alt çizgi içermez.
  static final _slot = RegExp(
    r'^(venue|service)_([A-Za-z0-9]+)_(\d{4}-\d{2}-\d{2})$',
  );

  /// slotId üretir ve parçalarını denetler.
  static String slotId(ItemType itemType, String itemId, String dateKey) {
    Values.listingId(collection, 'itemId', itemId);
    final id = '${itemType.name}_${itemId}_$dateKey';
    final slot = _slot.firstMatch(id);
    if (slot == null || slot[2] != itemId) {
      throw const ModelException(collection, 'id', 'geçersiz ilan kimliği');
    }
    Values.dateKey(collection, 'dateKey', dateKey);
    return id;
  }

  /// slotId değeri.
  final String id;
  final String quoteId;
  final String eventId;
  final String vendorUid;
  final String dateKey;
  final BookingStatus status;
  final int priceKurus;

  ItemType get itemType => ItemType.values.byName(_slot.firstMatch(id)![1]!);

  String get itemId => _slot.firstMatch(id)![2]!;

  Map<String, Object?> _fields() => {
    'quoteId': quoteId,
    'eventId': eventId,
    'vendorUid': vendorUid,
    'dateKey': dateKey,
    'status': status.name,
    'priceKurus': priceKurus,
  };

  Map<String, Object?> toMap() => Booking.fromMap(id, _fields())._fields();

  Booking copyWith({BookingStatus? status}) => Booking(
    id: id,
    quoteId: quoteId,
    eventId: eventId,
    vendorUid: vendorUid,
    dateKey: dateKey,
    status: status ?? this.status,
    priceKurus: priceKurus,
  );

  @override
  bool operator ==(Object other) =>
      other is Booking &&
      other.id == id &&
      other.quoteId == quoteId &&
      other.eventId == eventId &&
      other.vendorUid == vendorUid &&
      other.dateKey == dateKey &&
      other.status == status &&
      other.priceKurus == priceKurus;

  @override
  int get hashCode =>
      Object.hash(id, quoteId, eventId, vendorUid, dateKey, status, priceKurus);
}
