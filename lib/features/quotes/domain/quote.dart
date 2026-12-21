import '../../../core/firebase/collections.dart';
import '../../../core/model/enums.dart';
import '../../../core/model/map_reader.dart';

/// Talep → fiyat verildi → kabul veya ret. Tedarikçi talebi reddedebilir.
enum QuoteStatus { requested, priced, accepted, rejected, declined }

/// quotes koleksiyonu. Hedef bir mekân veya hizmettir.
class Quote {
  const Quote({
    required this.id,
    required this.eventId,
    required this.vendorUid,
    required this.itemType,
    required this.itemId,
    required this.status,
    this.priceKurus,
  });

  factory Quote.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'eventId',
      'vendorUid',
      'itemType',
      'itemId',
      'status',
      'priceKurus',
    });
    final status = r.choice('status', QuoteStatus.values);
    final priceKurus = r.optionalKurus('priceKurus');
    if (priceKurus == null &&
        (status == QuoteStatus.priced || status == QuoteStatus.accepted)) {
      throw r.error('priceKurus', '${status.name} durumunda zorunlu');
    }
    return Quote(
      id: r.documentId(id),
      eventId: r.id('eventId'),
      vendorUid: r.id('vendorUid'),
      itemType: r.choice('itemType', ItemType.values),
      itemId: r.listingId('itemId'),
      status: status,
      priceKurus: priceKurus,
    );
  }

  static const collection = Collections.quotes;

  final String id;
  final String eventId;
  final String vendorUid;
  final ItemType itemType;
  final String itemId;
  final QuoteStatus status;
  final int? priceKurus;

  Map<String, Object?> _fields() => {
    'eventId': eventId,
    'vendorUid': vendorUid,
    'itemType': itemType.name,
    'itemId': itemId,
    'status': status.name,
    'priceKurus': ?priceKurus,
  };

  Map<String, Object?> toMap() => Quote.fromMap(id, _fields())._fields();

  Quote copyWith({QuoteStatus? status, int? priceKurus}) => Quote(
    id: id,
    eventId: eventId,
    vendorUid: vendorUid,
    itemType: itemType,
    itemId: itemId,
    status: status ?? this.status,
    priceKurus: priceKurus ?? this.priceKurus,
  );

  @override
  bool operator ==(Object other) =>
      other is Quote &&
      other.id == id &&
      other.eventId == eventId &&
      other.vendorUid == vendorUid &&
      other.itemType == itemType &&
      other.itemId == itemId &&
      other.status == status &&
      other.priceKurus == priceKurus;

  @override
  int get hashCode =>
      Object.hash(id, eventId, vendorUid, itemType, itemId, status, priceKurus);
}
