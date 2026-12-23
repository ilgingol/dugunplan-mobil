import '../../../core/model/synced.dart';
import 'guest.dart';
import 'rsvp.dart';

/// Davetlilerin ve yanıtların okuması (P-5.1). Yazma yöntemleri P07'de
/// eklenir. Hatalar akışta DataException olarak bildirilir.
abstract interface class GuestRepository {
  Stream<SyncedList<Guest>> watchGuests(String eventId);

  Stream<SyncedList<Rsvp>> watchRsvps(String eventId);
}
