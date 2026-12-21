import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

enum RsvpStatus { pending, attending, declined }

/// rsvps koleksiyonu. Belge kimliği guestId; kişi başına tek yanıt.
class Rsvp {
  const Rsvp({required this.id, required this.eventId, required this.status});

  factory Rsvp.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {'eventId', 'status'});
    return Rsvp(
      id: r.documentId(id),
      eventId: r.id('eventId'),
      status: r.choice('status', RsvpStatus.values),
    );
  }

  static const collection = Collections.rsvps;

  /// Yanıtın ait olduğu davetlinin kimliği.
  final String id;
  final String eventId;
  final RsvpStatus status;

  String get guestId => id;

  Map<String, Object?> _fields() => {'eventId': eventId, 'status': status.name};

  Map<String, Object?> toMap() => Rsvp.fromMap(id, _fields())._fields();

  Rsvp copyWith({RsvpStatus? status}) =>
      Rsvp(id: id, eventId: eventId, status: status ?? this.status);

  @override
  bool operator ==(Object other) =>
      other is Rsvp &&
      other.id == id &&
      other.eventId == eventId &&
      other.status == status;

  @override
  int get hashCode => Object.hash(id, eventId, status);
}
