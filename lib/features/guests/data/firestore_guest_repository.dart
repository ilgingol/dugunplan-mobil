import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/synced_snapshots.dart';
import '../../../core/model/synced.dart';
import '../domain/guest.dart';
import '../domain/guest_repository.dart';
import '../domain/rsvp.dart';

/// Firestore ile GuestRepository (P-5.4).
class FirestoreGuestRepository implements GuestRepository {
  FirestoreGuestRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<SyncedList<Guest>> watchGuests(String eventId) =>
      watchByEvent(_db, Guest.collection, eventId, Guest.fromMap);

  @override
  Stream<SyncedList<Rsvp>> watchRsvps(String eventId) =>
      watchByEvent(_db, Rsvp.collection, eventId, Rsvp.fromMap);
}
