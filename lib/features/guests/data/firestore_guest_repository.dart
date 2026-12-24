import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/synced_snapshots.dart';
import '../../../core/model/synced.dart';
import '../domain/guest.dart';
import '../domain/guest_repository.dart';
import '../domain/rsvp.dart';

/// Firestore ile GuestRepository (P-5.4, P-7.2).
class FirestoreGuestRepository implements GuestRepository {
  FirestoreGuestRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<SyncedList<Guest>> watchGuests(String eventId) =>
      watchByEvent(_db, Guest.collection, eventId, Guest.fromMap);

  @override
  Stream<SyncedList<Rsvp>> watchRsvps(String eventId) =>
      watchByEvent(_db, Rsvp.collection, eventId, Rsvp.fromMap);

  @override
  String newGuestId() => _db.collection(Guest.collection).doc().id;

  DocumentReference<Map<String, dynamic>> _guest(String id) =>
      _db.collection(Guest.collection).doc(id);

  DocumentReference<Map<String, dynamic>> _rsvp(String id) =>
      _db.collection(Rsvp.collection).doc(id);

  Future<void> _run(String collection, Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      throw mapDataError(collection, e);
    }
  }

  @override
  Future<void> saveGuest(Guest guest, {RsvpStatus? status}) =>
      _run(Guest.collection, () {
        // Model doğrulaması: geçersiz değer Firestore'a gönderilmez.
        final map = guest.toMap();
        final batch = _db.batch()..set(_guest(guest.id), map);
        if (status != null) {
          final rsvp = Rsvp(
            id: guest.id,
            eventId: guest.eventId,
            status: status,
          ).toMap();
          batch.set(_rsvp(guest.id), rsvp);
        }
        return batch.commit();
      });

  @override
  Future<void> setStatus(String eventId, String guestId, RsvpStatus status) =>
      _run(Rsvp.collection, () {
        final map = Rsvp(id: guestId, eventId: eventId, status: status).toMap();
        return _rsvp(guestId).set(map);
      });

  @override
  Future<void> deleteGuest(String guestId, {required bool hasRsvp}) =>
      _run(Guest.collection, () {
        final batch = _db.batch()..delete(_guest(guestId));
        if (hasRsvp) batch.delete(_rsvp(guestId));
        return batch.commit();
      });
}
