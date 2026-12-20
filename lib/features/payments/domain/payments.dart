// P-2.1, P-2.2
final class Payment {
  final String id;
  final String eventId;
  final String bookingId;
  final int amountMinor;
  final String method;
  final DateTime paidAt;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Payment({
    required this.id,
    required this.eventId,
    required this.bookingId,
    required this.amountMinor,
    required this.method,
    required this.paidAt,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class PaymentRepository {
  Stream<Payment?> watch(String id);
  Future<void> record(Payment payment);
}
