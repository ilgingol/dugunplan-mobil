// P-4.1, P-4.2, P-4.3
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

typedef EventPageKey = ({String uid, bool organizer, WeddingEvent? after});
typedef EventDraft = ({
  String title,
  String city,
  String dateKey,
  String? organizerUid,
});

abstract interface class WeddingEventRepository {
  Stream<List<WeddingEvent>> list(EventPageKey key);
  Stream<WeddingEvent?> watch(String id);
  Future<void> save(EventDraft draft, WeddingEvent? original);
  Future<void> archive(WeddingEvent event);
}

String? dateKeyOf(String input) {
  final parts = input.trim().split('.');
  if (!RegExp(r'^\d{2}\.\d{2}\.\d{4}$').hasMatch(input.trim())) return null;
  final key = parts.reversed.join('-');
  if (parts.last == '0000' ||
      DateTime.tryParse('${key}T00:00:00Z')
              ?.toIso8601String()
              .split('T')
              .first !=
          key) {
    return null;
  }
  return key;
}

class EventFailure implements Exception {
  final String message;
  const EventFailure(this.message);
}
