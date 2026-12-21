import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

/// reviews koleksiyonu. Belge kimliği bookingId; rezervasyon başına tek yorum.
class Review {
  const Review({
    required this.id,
    required this.vendorUid,
    required this.eventId,
    required this.rating,
    required this.text,
    required this.visible,
  });

  factory Review.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'vendorUid',
      'eventId',
      'rating',
      'text',
      'visible',
    });
    return Review(
      id: r.documentId(id),
      vendorUid: r.id('vendorUid'),
      eventId: r.id('eventId'),
      rating: r.integer('rating', min: 1, max: 5),
      text: r.text('text', min: 1, max: 1000),
      visible: r.boolean('visible'),
    );
  }

  static const collection = Collections.reviews;

  /// Yorumun ait olduğu rezervasyonun kimliği.
  final String id;
  final String vendorUid;
  final String eventId;
  final int rating;
  final String text;
  final bool visible;

  String get bookingId => id;

  Map<String, Object?> _fields() => {
    'vendorUid': vendorUid,
    'eventId': eventId,
    'rating': rating,
    'text': text,
    'visible': visible,
  };

  Map<String, Object?> toMap() => Review.fromMap(id, _fields())._fields();

  Review copyWith({bool? visible}) => Review(
    id: id,
    vendorUid: vendorUid,
    eventId: eventId,
    rating: rating,
    text: text,
    visible: visible ?? this.visible,
  );

  @override
  bool operator ==(Object other) =>
      other is Review &&
      other.id == id &&
      other.vendorUid == vendorUid &&
      other.eventId == eventId &&
      other.rating == rating &&
      other.text == text &&
      other.visible == visible;

  @override
  int get hashCode =>
      Object.hash(id, vendorUid, eventId, rating, text, visible);
}
