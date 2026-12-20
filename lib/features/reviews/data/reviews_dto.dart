// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/reviews.dart';

final class ReviewDto implements RecordCodec<Review> {
  const ReviewDto();
  @override
  String get collection => Collections.reviews;
  @override
  Review decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'vendorUid',
      'bookingId',
      'rating',
      'comment',
      'visible',
      'createdAt',
      'updatedAt',
    });
    final v = Review(
      id: id,
      eventId: r.text('eventId', max: 120),
      vendorUid: r.text('vendorUid', max: 120),
      bookingId: r.text('bookingId', max: 120),
      rating: r.number('rating', 1, 5),
      comment: r.text('comment', max: 1000),
      visible: r.flag('visible'),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );
    if (id != v.bookingId) r.invalid('bookingId');
    return v;
  }

  @override
  Fields encode(Review v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'vendorUid': v.vendorUid,
      'bookingId': v.bookingId,
      'rating': v.rating,
      'comment': v.comment,
      'visible': v.visible,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
