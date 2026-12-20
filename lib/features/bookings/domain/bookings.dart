// P-2.1, P-2.2
final class Booking {
  final String id;
  final String eventId;
  final String vendorUid;
  final String serviceId;
  final String quoteId;
  final String dateKey;
  final String? venueId;
  final int priceMinor;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Booking({
    required this.id,
    required this.eventId,
    required this.vendorUid,
    required this.serviceId,
    required this.quoteId,
    required this.dateKey,
    required this.venueId,
    required this.priceMinor,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class BookingRepository {
  Stream<Booking?> watch(String id);
  Future<void> cancel(String id);
  Future<void> complete(String id);
}
