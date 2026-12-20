// P-2.3 — İzlenebilirlik eşleştirmesi (20.12.2026).
import 'package:cloud_firestore/cloud_firestore.dart';

import 'record_codec.dart';
import 'session_streams.dart';

// P-3.4 — Belge ve sorgu dinleyicileri aynı oturum sınırını paylaşır.
extension SessionQuery<T extends Object?> on Query<T> {
  Stream<QuerySnapshot<T>> sessionSnapshots() =>
      SessionStreams.forApp(firestore.app.name)
          .watch(() => snapshots(includeMetadataChanges: true));
}

extension SessionDocument<T extends Object?> on DocumentReference<T> {
  Stream<DocumentSnapshot<T>> sessionSnapshots() =>
      SessionStreams.forApp(firestore.app.name)
          .watch(() => snapshots(includeMetadataChanges: true));
}

/// Only use committed snapshots. Server timestamps can still be null locally.
T decodeSnapshot<T>(
  DocumentSnapshot<Map<String, dynamic>> snapshot,
  RecordCodec<T> codec,
) {
  if (snapshot.reference.parent.id != codec.collection ||
      !snapshot.exists ||
      snapshot.metadata.hasPendingWrites) {
    throw StateError('Belge eksik, beklemede veya yanlış koleksiyonda.');
  }
  final fields = snapshot.data()!.map<String, Object?>(
    (key, value) =>
        MapEntry(key, value is Timestamp ? value.toDate().toUtc() : value),
  );
  return codec.decode(snapshot.id, fields);
}

Map<String, dynamic> createFields<T>(RecordCodec<T> codec, T model) {
  final result = codec
      .encode(model)
      .map<String, dynamic>(
        (key, value) => MapEntry(
          key,
          value is DateTime ? Timestamp.fromDate(value.toUtc()) : value,
        ),
      );
  result['createdAt'] = FieldValue.serverTimestamp();
  result['updatedAt'] = FieldValue.serverTimestamp();
  return result;
}

Map<String, dynamic> updateFields<T>(
  RecordCodec<T> codec,
  T model,
  Set<String> changed,
) {
  final all = createFields(codec, model);
  if (changed.isEmpty ||
      changed.contains('createdAt') ||
      changed.contains('updatedAt') ||
      !all.keys.toSet().containsAll(changed)) {
    throw const FormatException('Geçersiz değişiklik kümesi');
  }
  return {
    for (final field in changed) field: all[field],
    'updatedAt': all['updatedAt'],
  };
}
