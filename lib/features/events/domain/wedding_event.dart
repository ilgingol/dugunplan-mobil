import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

/// events koleksiyonu. Tek sahip, en fazla bir organizatör.
class WeddingEvent {
  const WeddingEvent({
    required this.id,
    required this.ownerUid,
    this.organizerUid,
    required this.title,
    required this.dateKey,
    required this.city,
    required this.archived,
  });

  factory WeddingEvent.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'ownerUid',
      'organizerUid',
      'title',
      'dateKey',
      'city',
      'archived',
    });
    final ownerUid = r.id('ownerUid');
    final organizerUid = r.optionalId('organizerUid');
    if (organizerUid == ownerUid) {
      throw r.error('organizerUid', 'sahip organizatör olamaz');
    }
    return WeddingEvent(
      id: r.documentId(id),
      ownerUid: ownerUid,
      organizerUid: organizerUid,
      title: r.text('title', min: 2, max: 80),
      dateKey: r.dateKey('dateKey'),
      city: r.text('city', min: 2, max: 40),
      archived: r.boolean('archived'),
    );
  }

  static const collection = Collections.events;

  final String id;
  final String ownerUid;
  final String? organizerUid;
  final String title;
  final String dateKey;
  final String city;
  final bool archived;

  Map<String, Object?> _fields() => {
    'ownerUid': ownerUid,
    'organizerUid': ?organizerUid,
    'title': title,
    'dateKey': dateKey,
    'city': city,
    'archived': archived,
  };

  Map<String, Object?> toMap() => WeddingEvent.fromMap(id, _fields())._fields();

  WeddingEvent copyWith({
    String? organizerUid,
    bool clearOrganizerUid = false,
    String? title,
    String? city,
    bool? archived,
  }) => WeddingEvent(
    id: id,
    ownerUid: ownerUid,
    organizerUid: clearOrganizerUid ? null : organizerUid ?? this.organizerUid,
    title: title ?? this.title,
    dateKey: dateKey,
    city: city ?? this.city,
    archived: archived ?? this.archived,
  );

  @override
  bool operator ==(Object other) =>
      other is WeddingEvent &&
      other.id == id &&
      other.ownerUid == ownerUid &&
      other.organizerUid == organizerUid &&
      other.title == title &&
      other.dateKey == dateKey &&
      other.city == city &&
      other.archived == archived;

  @override
  int get hashCode =>
      Object.hash(id, ownerUid, organizerUid, title, dateKey, city, archived);
}
