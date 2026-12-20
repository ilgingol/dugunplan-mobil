// P-2.1, P-2.2
final class WeddingTask {
  final String id;
  final String eventId;
  final String title;
  final String description;
  final DateTime dueAt;
  final String? assigneeUid;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WeddingTask({
    required this.id,
    required this.eventId,
    required this.title,
    required this.description,
    required this.dueAt,
    required this.assigneeUid,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class WeddingTaskRepository {
  Stream<WeddingTask?> watch(String id);
  Future<void> save(WeddingTask task);
  Future<void> delete(String id);
}
