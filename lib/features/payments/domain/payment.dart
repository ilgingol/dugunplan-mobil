import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

/// payments koleksiyonu. Rezervasyona bağlı manuel ödeme kaydı.
class Payment {
  const Payment({
    required this.id,
    required this.bookingId,
    required this.eventId,
    required this.amountKurus,
    required this.paidOn,
  });

  factory Payment.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'bookingId',
      'eventId',
      'amountKurus',
      'paidOn',
    });
    return Payment(
      id: r.documentId(id),
      bookingId: r.id('bookingId'),
      eventId: r.id('eventId'),
      amountKurus: r.kurus('amountKurus'),
      paidOn: r.dateKey('paidOn'),
    );
  }

  static const collection = Collections.payments;

  final String id;
  final String bookingId;
  final String eventId;
  final int amountKurus;
  final String paidOn;

  Map<String, Object?> _fields() => {
    'bookingId': bookingId,
    'eventId': eventId,
    'amountKurus': amountKurus,
    'paidOn': paidOn,
  };

  Map<String, Object?> toMap() => Payment.fromMap(id, _fields())._fields();

  Payment copyWith({int? amountKurus, String? paidOn}) => Payment(
    id: id,
    bookingId: bookingId,
    eventId: eventId,
    amountKurus: amountKurus ?? this.amountKurus,
    paidOn: paidOn ?? this.paidOn,
  );

  @override
  bool operator ==(Object other) =>
      other is Payment &&
      other.id == id &&
      other.bookingId == bookingId &&
      other.eventId == eventId &&
      other.amountKurus == amountKurus &&
      other.paidOn == paidOn;

  @override
  int get hashCode => Object.hash(id, bookingId, eventId, amountKurus, paidOn);
}
