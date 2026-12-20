// P-2.1, P-2.2
final class Guest {
  final String id;
  final String eventId;
  final String name;
  final String? phone;
  final String? tableId;
  final String rsvpStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Guest({
    required this.id,
    required this.eventId,
    required this.name,
    required this.phone,
    required this.tableId,
    required this.rsvpStatus,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class GuestRepository {
  Stream<Guest?> watch(String id);
  Future<void> saveWithRsvp(Guest guest);
  Future<void> deleteWithRsvp(String id);
}
