import '../../../core/model/synced.dart';
import 'seating_table.dart';

/// Masaların okuması (P-5.1) ve yazması (P-8.2). Hatalar akışta ve Future'da
/// DataException olarak bildirilir. Yazmalar sunucu onayıyla tamamlanır.
abstract interface class TableRepository {
  Stream<SyncedList<SeatingTable>> watchTables(String eventId);

  /// Yeni masa kimliği.
  String newTableId();

  /// Boş masayı oluşturur; guestIds boş olmalıdır.
  Future<void> createTable(SeatingTable table);

  /// Yalnız adı ve kişi sayısını yazar; guestIds'e dokunmaz.
  Future<void> updateTable(
    String tableId, {
    required String label,
    required int capacity,
  });

  /// 1–seatBatchLimit kişiyi masaya ve davetlilerin tableId'sine aynı toplu
  /// yazmada yazar.
  Future<void> seatGuests(String tableId, List<String> guestIds);

  /// Davetliyi iki masa ve tableId ile tek toplu yazmada taşır.
  Future<void> moveGuest(
    String guestId, {
    required String fromTableId,
    required String toTableId,
  });

  /// Davetliyi masadan çıkarır ve tableId'sini kaldırır.
  Future<void> unseatGuest(String guestId, String tableId);

  /// Masayı siler ve [guestIds]'in tableId'sini aynı toplu yazmada kaldırır.
  Future<void> deleteTable(String tableId, List<String> guestIds);
}
