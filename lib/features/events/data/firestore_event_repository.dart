import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/model/model_exception.dart';
import '../domain/event_repository.dart';
import '../domain/event_rules.dart';
import '../domain/organizer_code.dart';
import '../domain/wedding_event.dart';

/// Firebase hatasını düğün hatasına çevirir; günlüğe yalnız hata türü yazılır.
EventException mapEventError(Object error) {
  if (error is EventException) return error;
  if (error is FirebaseException) {
    debugPrint('Düğün işlemi başarısız: ${error.code}');
    return EventException(eventFailureOf(error.code));
  }
  if (error is ModelException) {
    debugPrint('Düğün belgesi okunamadı: ${error.field}');
    return const EventException(EventFailure.unknown);
  }
  debugPrint('Düğün işlemi başarısız: ${error.runtimeType}');
  return const EventException(EventFailure.unknown);
}

/// Firestore ile EventRepository (P-4.5).
class FirestoreEventRepository implements EventRepository {
  FirestoreEventRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection(WeddingEvent.collection);

  Stream<EventListSnapshot> _watchList(Query<Map<String, dynamic>> query) =>
      query
          .snapshots(includeMetadataChanges: true)
          .map((snapshot) {
            final items = <EventItem>[];
            for (final doc in snapshot.docs) {
              try {
                items.add(
                  EventItem(
                    event: WeddingEvent.fromMap(doc.id, doc.data()),
                    hasPendingWrites: doc.metadata.hasPendingWrites,
                  ),
                );
              } on ModelException catch (e) {
                // Geçersiz belge atlanır; liste hata vermez.
                debugPrint('Düğün belgesi atlandı: ${e.field}');
              }
            }
            return EventListSnapshot(
              items: List.unmodifiable(items),
              isFromCache: snapshot.metadata.isFromCache,
            );
          })
          .handleError((Object error) => throw mapEventError(error));

  @override
  Stream<EventListSnapshot> watchOwned(String uid) =>
      _watchList(_events.where('ownerUid', isEqualTo: uid));

  @override
  Stream<EventListSnapshot> watchAssigned(String uid) =>
      _watchList(_events.where('organizerUid', isEqualTo: uid));

  @override
  Stream<EventSnapshot> watch(String eventId) => _events
      .doc(eventId)
      .snapshots(includeMetadataChanges: true)
      .map((snapshot) {
        final data = snapshot.data();
        return EventSnapshot(
          item: data == null
              ? null
              : EventItem(
                  event: WeddingEvent.fromMap(snapshot.id, data),
                  hasPendingWrites: snapshot.metadata.hasPendingWrites,
                ),
          isFromCache: snapshot.metadata.isFromCache,
        );
      })
      .handleError((Object error) => throw mapEventError(error));

  @override
  String newId() => _events.doc().id;

  Future<void> _run(Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      throw mapEventError(e);
    }
  }

  @override
  Future<void> create(WeddingEvent event) =>
      _run(() => _events.doc(event.id).set(event.toMap()));

  @override
  Future<void> updateDetails(String eventId, String title, String city) {
    if (titleError(title) != null || cityError(city) != null) {
      return Future.error(const EventException(EventFailure.unknown));
    }
    return _run(
      () => _events.doc(eventId).update({
        'title': title.trim(),
        'city': city.trim(),
      }),
    );
  }

  @override
  Future<void> assignOrganizer(String eventId, OrganizerCode code) => _run(
    () => _events.doc(eventId).update({
      'organizerUid': code.uid,
      'organizerName': code.displayName,
      'organizerCode': code.code,
    }),
  );

  @override
  Future<void> removeOrganizer(String eventId) => _run(
    () => _events.doc(eventId).update({
      'organizerUid': FieldValue.delete(),
      'organizerName': FieldValue.delete(),
      'organizerCode': FieldValue.delete(),
    }),
  );

  @override
  Future<void> archive(String eventId) =>
      _run(() => _events.doc(eventId).update({'archived': true}));
}
