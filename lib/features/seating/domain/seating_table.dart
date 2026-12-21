import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';
import '../../../core/model/values.dart';

/// tables koleksiyonu. Koltuk atamaları tekrarsızdır ve kapasiteyi aşmaz.
class SeatingTable {
  SeatingTable({
    required this.id,
    required this.eventId,
    required this.label,
    required this.capacity,
    required List<String> guestIds,
  }) : guestIds = List.unmodifiable(guestIds);

  factory SeatingTable.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'eventId',
      'label',
      'capacity',
      'guestIds',
    });
    final capacity = r.integer('capacity', min: 1, max: 30);
    final guestIds = r.idList('guestIds');
    if (guestIds.length > capacity) {
      throw r.error('guestIds', 'kapasite aşıldı');
    }
    return SeatingTable(
      id: r.documentId(id),
      eventId: r.id('eventId'),
      label: r.text('label', min: 1, max: 30),
      capacity: capacity,
      guestIds: guestIds,
    );
  }

  static const collection = Collections.tables;

  final String id;
  final String eventId;
  final String label;
  final int capacity;
  final List<String> guestIds;

  Map<String, Object?> _fields() => {
    'eventId': eventId,
    'label': label,
    'capacity': capacity,
    'guestIds': List<String>.of(guestIds),
  };

  Map<String, Object?> toMap() => SeatingTable.fromMap(id, _fields())._fields();

  SeatingTable copyWith({
    String? label,
    int? capacity,
    List<String>? guestIds,
  }) => SeatingTable(
    id: id,
    eventId: eventId,
    label: label ?? this.label,
    capacity: capacity ?? this.capacity,
    guestIds: guestIds ?? this.guestIds,
  );

  @override
  bool operator ==(Object other) =>
      other is SeatingTable &&
      other.id == id &&
      other.eventId == eventId &&
      other.label == label &&
      other.capacity == capacity &&
      sameList(other.guestIds, guestIds);

  @override
  int get hashCode =>
      Object.hash(id, eventId, label, capacity, Object.hashAll(guestIds));
}
