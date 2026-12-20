// P-2.1, P-2.2
final class WeddingEvent {
  final String id;
  final String ownerUid;
  final String? organizerUid;
  final String title;
  final String dateKey;
  final String city;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WeddingEvent({
    required this.id,
    required this.ownerUid,
    required this.organizerUid,
    required this.title,
    required this.dateKey,
    required this.city,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class WeddingEventRepository {
  Stream<WeddingEvent?> watch(String id);
  Future<void> create(WeddingEvent event);
  Future<void> archive(String id);
}
