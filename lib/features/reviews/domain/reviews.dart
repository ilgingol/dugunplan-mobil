// P-2.1, P-2.2
final class Review {
  final String id;
  final String eventId;
  final String vendorUid;
  final String bookingId;
  final int rating;
  final String comment;
  final bool visible;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Review({
    required this.id,
    required this.eventId,
    required this.vendorUid,
    required this.bookingId,
    required this.rating,
    required this.comment,
    required this.visible,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class ReviewRepository {
  Stream<Review?> watch(String id);
  Future<void> save(Review review);
  Future<void> moderate(String bookingId, bool visible);
}
