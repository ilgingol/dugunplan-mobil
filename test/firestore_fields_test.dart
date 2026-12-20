// AC-2.3
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dugunplan/core/data/firestore_records.dart';
import 'package:dugunplan/features/payments/data/payments_dto.dart';
import 'package:dugunplan/features/guests/data/guests_dto.dart';
import 'package:dugunplan/features/quotes/data/quotes_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12);
  final metadata = {'createdAt': now, 'updatedAt': now};
  const codec = PaymentDto();
  final payment = codec.decode('p', {
    ...metadata,
    'eventId': 'e',
    'bookingId': 'b',
    'method': 'cash',
    'amountMinor': 150,
    'paidAt': now,
    'note': 'Kapora',
  });
  test('Firestore sunucu zamanları ve UTC ödeme tarihi', () {
    final fields = createFields(codec, payment);
    expect(fields['createdAt'], isA<FieldValue>());
    expect(fields['updatedAt'], isA<FieldValue>());
    expect(fields['paidAt'], Timestamp.fromDate(now));
    expect(fields.containsKey('id'), isFalse);
  });
  test('Güncelleme yalnızca istenen alan ve updatedAt içerir', () {
    final patch = updateFields(codec, payment, {'note'});
    expect(patch.keys, unorderedEquals(['note', 'updatedAt']));
    for (final field in ['createdAt', 'updatedAt', 'extra']) {
      expect(
        () => updateFields(codec, payment, {field}),
        throwsFormatException,
      );
    }
  });
  test('Masa için kabul edilen davetli zorunlu', () {
    final data = {
      ...metadata,
      'eventId': 'e',
      'name': 'A',
      'tableId': 't',
      'phone': null,
      'rsvpStatus': 'declined',
    };
    expect(() => const GuestDto().decode('g', data), throwsFormatException);
    expect(
      const GuestDto().decode('g', {...data, 'rsvpStatus': 'accepted'}).tableId,
      't',
    );
  });
  test('Teklif kimliği ve fiyat-zaman çiftinin tutarlılığı', () {
    const dto = QuoteDto();
    const id = 'e_s_2027-01-01';
    final data = {
      ...metadata,
      'eventId': 'e',
      'serviceId': 's',
      'dateKey': '2027-01-01',
      'vendorUid': 'v',
      'message': 'Teklif',
      'status': 'offered',
      'offeredPriceMinor': 100,
      'offeredAt': now,
    };
    expect(dto.decode(id, data).offeredPriceMinor, 100);
    expect(() => dto.decode('x', data), throwsFormatException);
    expect(
      () => dto.decode(id, {...data, 'offeredAt': null}),
      throwsFormatException,
    );
  });
}
