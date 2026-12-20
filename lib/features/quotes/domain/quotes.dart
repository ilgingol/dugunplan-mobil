// P-2.1, P-2.2
final class Quote {
  final String id;
  final String eventId;
  final String vendorUid;
  final String serviceId;
  final String dateKey;
  final String message;
  final String status;
  final int? offeredPriceMinor;
  final DateTime? offeredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Quote({
    required this.id,
    required this.eventId,
    required this.vendorUid,
    required this.serviceId,
    required this.dateKey,
    required this.message,
    required this.status,
    required this.offeredPriceMinor,
    required this.offeredAt,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class QuoteRepository {
  Stream<Quote?> watch(String id);
  Future<void> request(Quote quote);
  Future<void> offer(String id, int priceMinor);
  Future<void> reject(String id);
  Future<void> acceptAndBook(String id);
}
