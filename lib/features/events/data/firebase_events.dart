// P-3.4 — Oturuma bağlı okuma.
// P-4.1, P-4.2, P-4.3 — İzlenebilirlik eşleştirmesi (20.12.2026).
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/data/firestore_records.dart';
import '../domain/events.dart';
import 'events_dto.dart';

// Time out the initial server response, never an idle live subscription.
Stream<T> _server<T>(Stream<T> source) {
  bool received = false;
  return source
      .map((item) {
        received = true;
        return item;
      })
      .timeout(
        const Duration(seconds: 18),
        onTimeout: (sink) {
          if (!received) {
            sink.addError(const EventFailure('Sunucuya ulaşılamadı.'));
            sink.close();
          }
        },
      );
}

class FirebaseEvents implements WeddingEventRepository {
  final FirebaseFirestore db;
  final FirebaseAuth auth;
  FirebaseEvents(this.db, this.auth);
  static const codec = WeddingEventDto();
  CollectionReference<Map<String, dynamic>> get events =>
      db.collection(codec.collection);
  String get uid =>
      auth.currentUser?.uid ?? (throw const EventFailure('Tekrar giriş yap.'));
  @override
  Stream<List<WeddingEvent>> list(EventPageKey key) => _server(_list(key));
  Stream<List<WeddingEvent>> _list(EventPageKey key) async* {
    if (uid != key.uid) throw const EventFailure('Oturum değişti.');
    var query = events
        .where(key.organizer ? 'organizerUid' : 'ownerUid', isEqualTo: key.uid)
        .orderBy('createdAt', descending: true)
        .orderBy(FieldPath.documentId, descending: true)
        .limit(20);
    final after = key.after;
    if (after != null) {
      query = query.startAfter([Timestamp.fromDate(after.createdAt), after.id]);
    }
    await for (final snap in query.sessionSnapshots()) {
      if (snap.metadata.hasPendingWrites) continue;
      if (snap.metadata.isFromCache) continue;
      yield [for (final doc in snap.docs) decodeSnapshot(doc, codec)];
    }
  }

  @override
  Stream<WeddingEvent?> watch(String id) => _server(_watch(id));
  Stream<WeddingEvent?> _watch(String id) async* {
    await for (final doc in events.doc(id).sessionSnapshots()) {
      if (doc.metadata.hasPendingWrites || doc.metadata.isFromCache) continue;
      yield doc.exists ? decodeSnapshot(doc, codec) : null;
    }
  }

  @override
  Future<void> save(EventDraft draft, WeddingEvent? original) =>
      _write(original, draft);
  @override
  Future<void> archive(WeddingEvent event) => _write(event, null);
  Future<void> _write(WeddingEvent? original, EventDraft? draft) async {
    final owner = uid;
    final doc = events.doc(original?.id);
    try {
      await db.runTransaction<void>((tx) async {
        final fields = {
          'updatedAt': FieldValue.serverTimestamp(),
          if (draft != null) ...{
            'title': draft.title,
            'city': draft.city,
            'organizerUid': draft.organizerUid,
          } else
            'archived': true,
        };
        if (original == null) {
          tx.set(doc, {
            ...fields,
            'dateKey': draft!.dateKey,
            'ownerUid': owner,
            'createdAt': FieldValue.serverTimestamp(),
            'archived': false,
          });
          return;
        }
        final current = decodeSnapshot(await tx.get(doc), codec);
        // P-4.5
        if (current.ownerUid != owner ||
            current.archived ||
            current.updatedAt != original.updatedAt) {
          throw const EventFailure('Düğün değişti. Listeye dönüp tekrar aç.');
        }
        tx.update(doc, fields);
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw EventFailure(
          draft?.organizerUid != null
              ? 'Organizatör kimliğini, aktif rolünü ve yetkini kontrol et.'
              : 'Bu işlem için yetkin yok.',
        );
      }
      rethrow;
    }
  }
}
