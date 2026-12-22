import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/model/model_exception.dart';
import '../domain/account_rules.dart';
import '../domain/app_user.dart';
import '../domain/profile_repository.dart';

/// Firestore ile ProfileRepository (P-3.4).
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection(AppUser.collection).doc(uid);

  static ProfileException _map(Object error) {
    if (error is ProfileException) return error;
    if (error is FirebaseException) {
      debugPrint('Profil işlemi başarısız: ${error.code}');
      return ProfileException(profileFailureOf(error.code));
    }
    if (error is ModelException) {
      debugPrint('Profil belgesi okunamadı: ${error.field}');
      return const ProfileException(ProfileFailure.unknown);
    }
    debugPrint('Profil işlemi başarısız: ${error.runtimeType}');
    return const ProfileException(ProfileFailure.unknown);
  }

  @override
  Stream<ProfileSnapshot> watch(String uid) =>
      _doc(uid)
          .snapshots(includeMetadataChanges: true)
          .map((snapshot) {
            final data = snapshot.data();
            return ProfileSnapshot(
              profile: data == null ? null : AppUser.fromMap(snapshot.id, data),
              hasPendingWrites: snapshot.metadata.hasPendingWrites,
              isFromCache: snapshot.metadata.isFromCache,
            );
          })
          .handleError((Object error) => throw _map(error));

  @override
  Future<void> create(AppUser profile) async {
    try {
      await _doc(profile.id).set(profile.toMap());
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> updateDisplayName(String uid, String name) async {
    if (nameError(name) != null) {
      throw const ProfileException(ProfileFailure.unknown);
    }
    try {
      await _doc(uid).update({'displayName': name.trim()});
    } catch (e) {
      throw _map(e);
    }
  }
}
