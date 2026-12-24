import '../../../core/model/synced.dart';
import 'guest.dart';
import 'rsvp.dart';

/// Davetliler ve yanıtlar (P-5.1 okuma, P-7.2 yazma). Hatalar akışta ve
/// Future'da DataException olarak bildirilir. Yazmalar sunucu onayıyla
/// tamamlanır.
abstract interface class GuestRepository {
  Stream<SyncedList<Guest>> watchGuests(String eventId);

  Stream<SyncedList<Rsvp>> watchRsvps(String eventId);

  /// Yeni davetli kimliği.
  String newGuestId();

  /// Davetliyi oluşturur veya belgenin tamamını yeniden yazar; [status]
  /// verilmişse yanıtı aynı toplu yazmada yazar.
  Future<void> saveGuest(Guest guest, {RsvpStatus? status});

  /// rsvps/{guestId} belgesine yanıtı yazar.
  Future<void> setStatus(String eventId, String guestId, RsvpStatus status);

  /// Davetliyi ve [hasRsvp] ise yanıtını tek toplu yazmada siler.
  Future<void> deleteGuest(String guestId, {required bool hasRsvp});
}
