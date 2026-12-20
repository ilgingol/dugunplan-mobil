// P-2.1, P-2.2
final class SeatingTable {
  final String id;
  final String eventId;
  final String name;
  final int capacity;
  final List<String> guestIds;
  final String? lastChangedGuestId;
  final DateTime createdAt;
  final DateTime updatedAt;
  SeatingTable({
    required this.id,
    required this.eventId,
    required this.name,
    required this.capacity,
    required List<String> guestIds,
    required this.lastChangedGuestId,
    required this.createdAt,
    required this.updatedAt,
  }) : guestIds = List.unmodifiable(guestIds);
}

abstract interface class SeatingTableRepository {
  Stream<SeatingTable?> watch(String id);
  Future<void> assign(String tableId, String guestId);
  Future<void> remove(String tableId, String guestId);
  Future<void> deleteEmpty(String id);
}
