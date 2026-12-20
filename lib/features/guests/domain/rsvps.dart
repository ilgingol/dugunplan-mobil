// P-2.1, P-2.2
final class Rsvp {
  final String id;
  final String eventId;
  final String guestId;
  final String status;
  final DateTime? respondedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Rsvp({
    required this.id,
    required this.eventId,
    required this.guestId,
    required this.status,
    required this.respondedAt,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class RsvpRepository {
  Stream<Rsvp?> watch(String id);
  Future<void> respondWithGuest(String guestId, String status);
}
