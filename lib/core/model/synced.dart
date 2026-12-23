/// Sunucuya henüz ulaşmamış yazma bilgisiyle birlikte bir değer (P-5.1).
class Synced<T> {
  const Synced(this.value, {this.hasPendingWrites = false});

  final T value;
  final bool hasPendingWrites;
}

/// Bir liste sorgusunun anlık görüntüsü.
class SyncedList<T> {
  const SyncedList({required this.items, required this.isFromCache});

  final List<Synced<T>> items;
  final bool isFromCache;
}

/// Tek belgenin anlık görüntüsü.
class SyncedDoc<T> {
  const SyncedDoc({required this.item, required this.isFromCache});

  /// Belge yoksa null.
  final Synced<T>? item;
  final bool isFromCache;
}

enum DataFailure { network, permissionDenied, unknown }

class DataException implements Exception {
  const DataException(this.failure);

  final DataFailure failure;

  @override
  String toString() => 'DataException($failure)';
}

/// Firestore hata kodunu veri hatasına çevirir; eventFailureOf ile aynı eşleme.
DataFailure dataFailureOf(String code) => switch (code) {
  'unavailable' || 'deadline-exceeded' => DataFailure.network,
  'permission-denied' => DataFailure.permissionDenied,
  _ => DataFailure.unknown,
};
