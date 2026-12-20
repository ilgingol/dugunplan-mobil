// P-3.4 — Oturuma bağlı okuma.
// P-3.2, P-3.3 — İzlenebilirlik eşleştirmesi (20.12.2026).
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/collections.dart';
import '../../../core/data/firestore_records.dart';
import '../domain/users.dart';
import '../domain/account.dart';
import 'users_dto.dart';

class FirebaseProfiles implements UserProfileRepository {
  FirebaseProfiles(this.db);
  final FirebaseFirestore db;
  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      db.collection(Collections.users).doc(uid);
  @override
  Stream<UserProfile?> watch(String id) async* {
    try {
      await for (final s in _doc(id).sessionSnapshots()) {
        if (s.metadata.hasPendingWrites) continue;
        if (s.metadata.isFromCache) {
          yield* Stream<UserProfile?>.error(
            const AccountFailure('Sunucu bağlantısı bekleniyor.'),
          );
          continue;
        }
        yield s.exists ? decodeSnapshot(s, const UserProfileDto()) : null;
      }
    } on FirebaseException catch (e) {
      throw AccountFailure(
        e.code == 'permission-denied'
            ? 'Profil erişimi kapalı. Hesabın devre dışı olabilir veya erişim kuralları henüz yayımlanmamış olabilir.'
            : 'Profil yüklenemedi. Bağlantını kontrol et.',
      );
    }
  }

  @override
  Future<void> create(
    String uid,
    String email,
    String name,
    String desiredRole,
  ) async {
    if (!roles.containsKey(desiredRole) || validateName(name) != null) {
      throw const AccountFailure('Ad ve rol seçimini kontrol et.');
    }
    await _doc(uid).set({
      'email': email,
      'displayName': name.trim(),
      'desiredRole': desiredRole,
      'role': 'couple',
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateDisplayName(String uid, String name) async {
    if (validateName(name) != null) {
      throw const AccountFailure('Geçerli bir ad gir.');
    }
    await _doc(uid).update({
      'displayName': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
