import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../model/model_exception.dart';
import '../model/synced.dart';

/// Planlama depolarının ortak okuma yardımcıları (P-5.4). Yalnız data
/// katmanından kullanılır. Günlüğe yalnız koleksiyon, alan adı veya hata
/// türü yazılır; uid, düğün kimliği, ad ve e-posta yazılmaz.
DataException mapDataError(String collection, Object error) {
  if (error is DataException) return error;
  if (error is FirebaseException) {
    debugPrint('$collection okunamadı: ${error.code}');
    return DataException(dataFailureOf(error.code));
  }
  if (error is ModelException) {
    debugPrint('$collection belgesi okunamadı: ${error.field}');
    return const DataException(DataFailure.unknown);
  }
  debugPrint('$collection okunamadı: ${error.runtimeType}');
  return const DataException(DataFailure.unknown);
}

/// where('eventId', isEqualTo: eventId) sorgusunu dinler. Modelin reddettiği
/// belge atlanır ve akış hata vermez (P-4.5).
Stream<SyncedList<T>> watchByEvent<T>(
  FirebaseFirestore db,
  String collection,
  String eventId,
  T Function(String id, Map<String, Object?> data) fromMap,
) => db
    .collection(collection)
    .where('eventId', isEqualTo: eventId)
    .snapshots(includeMetadataChanges: true)
    .map<SyncedList<T>>((snapshot) {
      final items = <Synced<T>>[];
      for (final doc in snapshot.docs) {
        try {
          items.add(
            Synced(
              fromMap(doc.id, doc.data()),
              hasPendingWrites: doc.metadata.hasPendingWrites,
            ),
          );
        } on ModelException catch (e) {
          debugPrint('$collection belgesi atlandı: ${e.field}');
        }
      }
      return SyncedList<T>(
        items: List.unmodifiable(items),
        isFromCache: snapshot.metadata.isFromCache,
      );
    })
    .handleError((Object error) => throw mapDataError(collection, error));

/// Tek belgeyi dinler; belge yoksa item null olur. Modelin reddettiği belge
/// unknown hatasıdır (P-4.5'teki tek belge kuralı).
Stream<SyncedDoc<T>> watchDoc<T>(
  FirebaseFirestore db,
  String collection,
  String id,
  T Function(String id, Map<String, Object?> data) fromMap,
) => db
    .collection(collection)
    .doc(id)
    .snapshots(includeMetadataChanges: true)
    .map<SyncedDoc<T>>((snapshot) {
      final data = snapshot.data();
      return SyncedDoc<T>(
        item: data == null
            ? null
            : Synced(
                fromMap(snapshot.id, data),
                hasPendingWrites: snapshot.metadata.hasPendingWrites,
              ),
        isFromCache: snapshot.metadata.isFromCache,
      );
    })
    .handleError((Object error) => throw mapDataError(collection, error));
