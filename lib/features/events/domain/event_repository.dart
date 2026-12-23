import 'organizer_code.dart';
import 'wedding_event.dart';

/// Düğün ve sunucuya henüz ulaşmamış yazma bilgisi (P-4.5).
class EventItem {
  const EventItem({required this.event, required this.hasPendingWrites});

  final WeddingEvent event;
  final bool hasPendingWrites;
}

class EventListSnapshot {
  const EventListSnapshot({required this.items, required this.isFromCache});

  final List<EventItem> items;
  final bool isFromCache;
}

class EventSnapshot {
  const EventSnapshot({required this.item, required this.isFromCache});

  /// Belge yoksa null.
  final EventItem? item;
  final bool isFromCache;
}

enum EventFailure { network, permissionDenied, unknown }

class EventException implements Exception {
  const EventException(this.failure);

  final EventFailure failure;

  @override
  String toString() => 'EventException($failure)';
}

/// Firestore hata kodunu düğün hatasına çevirir.
EventFailure eventFailureOf(String code) => switch (code) {
  'unavailable' || 'deadline-exceeded' => EventFailure.network,
  'permission-denied' => EventFailure.permissionDenied,
  _ => EventFailure.unknown,
};

abstract interface class EventRepository {
  Stream<EventListSnapshot> watchOwned(String uid);

  Stream<EventListSnapshot> watchAssigned(String uid);

  Stream<EventSnapshot> watch(String eventId);

  String newId();

  Future<void> create(WeddingEvent event);

  Future<void> updateDetails(String eventId, String title, String city);

  Future<void> assignOrganizer(String eventId, OrganizerCode code);

  Future<void> removeOrganizer(String eventId);

  Future<void> archive(String eventId);
}
