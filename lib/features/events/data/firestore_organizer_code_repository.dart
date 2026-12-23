import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/model/model_exception.dart';
import '../domain/event_repository.dart';
import '../domain/event_rules.dart';
import '../domain/organizer_code.dart';
import '../domain/organizer_code_repository.dart';
import 'firestore_event_repository.dart';

/// Firestore ile OrganizerCodeRepository (P-4.5).
class FirestoreOrganizerCodeRepository implements OrganizerCodeRepository {
  FirestoreOrganizerCodeRepository(this._db);

  final FirebaseFirestore _db;

  static const _rounds = 5;

  CollectionReference<Map<String, dynamic>> get _codes =>
      _db.collection(OrganizerCode.collection);

  Query<Map<String, dynamic>> _own(String uid) =>
      _codes.where('uid', isEqualTo: uid);

  static List<OrganizerCode> _read(QuerySnapshot<Map<String, dynamic>> s) {
    final codes = <OrganizerCode>[];
    for (final doc in s.docs) {
      try {
        codes.add(OrganizerCode.fromMap(doc.id, doc.data()));
      } on ModelException catch (e) {
        debugPrint('Kod belgesi atlandı: ${e.field}');
      }
    }
    return List.unmodifiable(codes);
  }

  @override
  Stream<OwnCodeSnapshot> watchOwn(String uid) =>
      _own(uid)
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => OwnCodeSnapshot(
              codes: _read(snapshot),
              isFromCache: snapshot.metadata.isFromCache,
            ),
          )
          .handleError((Object error) => throw mapEventError(error));

  @override
  Future<OrganizerCode?> lookup(String code) async {
    try {
      final snapshot = await _codes
          .doc(code)
          .get(const GetOptions(source: Source.server));
      final data = snapshot.data();
      return data == null ? null : OrganizerCode.fromMap(snapshot.id, data);
    } catch (e) {
      throw mapEventError(e);
    }
  }

  /// En çok 5 tur: her turda yeni kod üretilir; kod belgesi varsa tur boşa
  /// gider, yoksa aynı işlemde yazılır ve [remove] içindeki kodlar silinir.
  Future<OrganizerCode> _createLoop(
    String uid,
    String displayName,
    List<OrganizerCode> remove,
  ) async {
    for (var round = 0; round < _rounds; round++) {
      final code = OrganizerCode(
        code: generateOrganizerCode(Random.secure()),
        uid: uid,
        displayName: displayName.trim(),
      );
      final data = code.toMap();
      final ref = _codes.doc(code.code);
      final written = await _db.runTransaction<bool>((tx) async {
        final existing = await tx.get(ref);
        if (existing.exists) return false;
        for (final old in remove) {
          tx.delete(_codes.doc(old.code));
        }
        tx.set(ref, data);
        return true;
      });
      if (written) return code;
    }
    throw const EventException(EventFailure.unknown);
  }

  @override
  Future<OrganizerCode> create(String uid, String displayName) async {
    try {
      return await _createLoop(uid, displayName, const []);
    } catch (e) {
      throw mapEventError(e);
    }
  }

  /// Kendi kodları sunucudan okunur (işlem içinde sorgu yapılamaz); yeni kodu
  /// yazan işlem eski kodların hepsini siler. Başarısızlıkta eski kod kalır.
  @override
  Future<OrganizerCode> regenerate(String uid, String displayName) async {
    try {
      final own = await _own(uid).get(const GetOptions(source: Source.server));
      return await _createLoop(uid, displayName, _read(own));
    } catch (e) {
      throw mapEventError(e);
    }
  }

  @override
  Future<void> syncName(String code, String displayName) async {
    try {
      await _codes.doc(code).update({'displayName': displayName.trim()});
    } catch (e) {
      throw mapEventError(e);
    }
  }
}
