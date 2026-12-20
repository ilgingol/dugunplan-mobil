// AC-2.1, AC-2.2
import 'package:flutter_test/flutter_test.dart';
import 'package:dugunplan/core/data/record_codec.dart';
import 'package:dugunplan/features/auth/data/users_dto.dart';
import 'package:dugunplan/features/events/data/events_dto.dart';
import 'package:dugunplan/features/vendors/data/venues_dto.dart';
import 'package:dugunplan/features/vendors/data/vendors_dto.dart';
import 'package:dugunplan/features/vendors/data/vendor_services_dto.dart';
import 'package:dugunplan/features/quotes/data/quotes_dto.dart';
import 'package:dugunplan/features/bookings/data/bookings_dto.dart';
import 'package:dugunplan/features/guests/data/guests_dto.dart';
import 'package:dugunplan/features/guests/data/rsvps_dto.dart';
import 'package:dugunplan/features/tables/data/tables_dto.dart';
import 'package:dugunplan/features/budget/data/budgets_dto.dart';
import 'package:dugunplan/features/budget/data/expenses_dto.dart';
import 'package:dugunplan/features/tasks/data/tasks_dto.dart';
import 'package:dugunplan/features/payments/data/payments_dto.dart';
import 'package:dugunplan/features/reviews/data/reviews_dto.dart';

void verify<T>(RecordCodec<T> codec, String id, Fields valid) {
  test('AC-2.4 ${codec.collection} geçersiz belge kimliği', () {
    for (final invalid in ['', '   ', 'a/b']) {
      expect(() => codec.decode(invalid, valid), throwsFormatException);
    }
  });
  test('${codec.collection} roundtrip', () {
    expect(codec.encode(codec.decode(id, valid)), equals(valid));
  });
  test('${codec.collection} eksik ve fazladan alan', () {
    expect(
      () => codec.decode(id, {...valid, 'extra': false}),
      throwsFormatException,
    );
    for (final key in valid.keys) {
      expect(
        () => codec.decode(id, {...valid}..remove(key)),
        throwsFormatException,
        reason: key,
      );
    }
  });
  test('${codec.collection} alan türleri', () {
    for (final key in valid.keys) {
      expect(
        () => codec.decode(id, {...valid, key: Object()}),
        throwsFormatException,
        reason: key,
      );
    }
  });
}

void main() {
  final now = DateTime.utc(2026, 12, 12);
  verify(const UserProfileDto(), 'x', {
    'displayName': 'x',
    'email': 'x',
    'role': 'couple',
    'desiredRole': 'couple',
    'active': true,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const WeddingEventDto(), 'x', {
    'ownerUid': 'x',
    'organizerUid': null,
    'title': 'x',
    'dateKey': '2028-02-29',
    'city': 'x',
    'archived': true,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const VenueDto(), 'x', {
    'vendorUid': 'x',
    'name': 'x',
    'city': 'x',
    'address': 'x',
    'capacity': 1,
    'active': true,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const VendorDto(), 'x', {
    'name': 'x',
    'nameNormalized': 'x',
    'city': 'x',
    'category': 'venue',
    'description': 'x',
    'active': true,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const VendorServiceDto(), 'x', {
    'vendorUid': 'x',
    'venueId': null,
    'name': 'x',
    'category': 'venue',
    'priceMinor': 0,
    'active': true,
    'description': 'x',
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const QuoteDto(), 'x_x_2028-02-29', {
    'eventId': 'x',
    'vendorUid': 'x',
    'serviceId': 'x',
    'dateKey': '2028-02-29',
    'message': 'x',
    'status': 'requested',
    'offeredPriceMinor': null,
    'offeredAt': null,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const BookingDto(), 's_x_2028-02-29', {
    'eventId': 'x',
    'vendorUid': 'x',
    'serviceId': 'x',
    'quoteId': 'x_x_2028-02-29',
    'dateKey': '2028-02-29',
    'venueId': null,
    'priceMinor': 0,
    'status': 'confirmed',
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const GuestDto(), 'x', {
    'eventId': 'x',
    'name': 'x',
    'phone': null,
    'tableId': null,
    'rsvpStatus': 'pending',
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const RsvpDto(), 'x', {
    'eventId': 'x',
    'guestId': 'x',
    'status': 'pending',
    'respondedAt': null,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const SeatingTableDto(), 'x', {
    'eventId': 'x',
    'name': 'x',
    'capacity': 1,
    'guestIds': <String>[],
    'lastChangedGuestId': null,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const BudgetDto(), 'x_venue', {
    'eventId': 'x',
    'category': 'venue',
    'limitMinor': 0,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const ExpenseDto(), 'x', {
    'eventId': 'x',
    'budgetId': 'x_venue',
    'category': 'venue',
    'title': 'x',
    'amountMinor': 1,
    'expenseDate': now,
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const WeddingTaskDto(), 'x', {
    'eventId': 'x',
    'title': 'x',
    'description': 'x',
    'dueAt': now,
    'assigneeUid': null,
    'status': 'pending',
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const PaymentDto(), 'x', {
    'eventId': 'x',
    'bookingId': 'x',
    'amountMinor': 1,
    'method': 'cash',
    'paidAt': now,
    'note': 'x',
    'createdAt': now,
    'updatedAt': now,
  });
  verify(const ReviewDto(), 'x', {
    'eventId': 'x',
    'vendorUid': 'x',
    'bookingId': 'x',
    'rating': 1,
    'comment': 'x',
    'visible': true,
    'createdAt': now,
    'updatedAt': now,
  });
  test('Masa kapasitesi, tekrar ve değişmezlik', () {
    final data = {
      'eventId': 'e',
      'name': 'A',
      'capacity': 2,
      'guestIds': ['a'],
      'lastChangedGuestId': null,
      'createdAt': now,
      'updatedAt': now,
    };
    const dto = SeatingTableDto();
    expect(
      () => dto.decode('t', data).guestIds.add('x'),
      throwsUnsupportedError,
    );
    for (final ids in [
      ['a', 'a'],
      ['a', 'b', 'c'],
    ]) {
      expect(
        () => dto.decode('t', {...data, 'guestIds': ids}),
        throwsFormatException,
      );
    }
  });
  test('Sınır değerleri ve gerçek takvim günü', () {
    for (final date in ['2026-02-29', '2026-13-01', '2026-1-1']) {
      expect(
        () => RecordReader('x', {'day': date}, {'day'}).day('day'),
        throwsFormatException,
      );
    }
    for (final amount in [-1, 0, 1000000001, 12.5]) {
      expect(
        () => RecordReader(
          'x',
          {'amount': amount},
          {'amount'},
        ).number('amount', 1, 1000000000),
        throwsFormatException,
      );
    }
  });
}
