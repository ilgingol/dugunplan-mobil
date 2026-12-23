import '../../../core/model/synced.dart';
import 'seating_table.dart';

/// Masaların okuması (P-5.1). Yazma yöntemleri P08'de eklenir. Hatalar
/// akışta DataException olarak bildirilir.
abstract interface class TableRepository {
  Stream<SyncedList<SeatingTable>> watchTables(String eventId);
}
