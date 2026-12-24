import 'package:dugunplan/core/firebase/collections.dart';
import 'package:dugunplan/core/model/enums.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/bookings/domain/booking.dart';
import 'package:dugunplan/features/budget/domain/budget.dart';
import 'package:dugunplan/features/budget/domain/expense.dart';
import 'package:dugunplan/features/catalog/domain/vendor.dart';
import 'package:dugunplan/features/catalog/domain/vendor_service.dart';
import 'package:dugunplan/features/catalog/domain/venue.dart';
import 'package:dugunplan/features/events/domain/organizer_code.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/payments/domain/payment.dart';
import 'package:dugunplan/features/payments/domain/review.dart';
import 'package:dugunplan/features/quotes/domain/quote.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:dugunplan/features/tasks/domain/plan_task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'model_cases.dart';

const slot = 'venue_Mekan01_2027-06-12';

final cases = <ModelCase>[
  ModelCase(
    name: Collections.users,
    id: 'uid1',
    valid: {
      'displayName': 'Ayşe Yılmaz',
      'role': 'couple',
      'requestedRole': 'organizer',
      'active': true,
    },
    requiredFields: ['displayName', 'role', 'active'],
    enums: ['role', 'requestedRole'],
    read: (id, d) => AppUser.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.events,
    id: 'dugun1',
    valid: {
      'ownerUid': 'uid1',
      'organizerUid': 'uid2',
      'organizerName': 'Selin Kaya',
      'organizerCode': '7K3Q9XMP',
      'title': 'Ayşe ve Can',
      'dateKey': '2027-06-12',
      'city': 'İzmir',
      'archived': false,
    },
    requiredFields: ['ownerUid', 'title', 'dateKey', 'city', 'archived'],
    read: (id, d) => WeddingEvent.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.budgets,
    id: 'dugun1',
    valid: {'targetKurus': 50000000},
    requiredFields: ['targetKurus'],
    read: (id, d) => Budget.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.expenses,
    id: 'gider1',
    valid: {
      'eventId': 'dugun1',
      'category': 'photo',
      'amountKurus': 1500000,
      'note': 'Kapora',
    },
    requiredFields: ['eventId', 'category', 'amountKurus'],
    enums: ['category'],
    read: (id, d) => Expense.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.guests,
    id: 'davetli1',
    valid: {
      'eventId': 'dugun1',
      'name': 'Mehmet Öz',
      'phone': '+905321234567',
      'side': 'bride',
      'tableId': 'masa1',
    },
    requiredFields: ['eventId', 'name'],
    enums: ['side'],
    read: (id, d) => Guest.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.rsvps,
    id: 'davetli1',
    valid: {'eventId': 'dugun1', 'status': 'attending'},
    requiredFields: ['eventId', 'status'],
    enums: ['status'],
    read: (id, d) => Rsvp.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.tables,
    id: 'masa1',
    valid: {
      'eventId': 'dugun1',
      'label': 'Masa 1',
      'capacity': 10,
      'guestIds': ['davetli1', 'davetli2'],
    },
    requiredFields: ['eventId', 'label', 'capacity', 'guestIds'],
    read: (id, d) => SeatingTable.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.tasks,
    id: 'gorev1',
    valid: {
      'eventId': 'dugun1',
      'title': 'Davetiyeleri gönder',
      'dueDate': '2027-03-01',
      'done': false,
    },
    requiredFields: ['eventId', 'title', 'done'],
    read: (id, d) => PlanTask.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.vendors,
    id: 'uid3',
    valid: {'businessName': 'Işık Fotoğraf', 'city': 'İzmir', 'active': true},
    requiredFields: ['businessName', 'city', 'active'],
    read: (id, d) => Vendor.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.venues,
    id: 'Mekan01',
    valid: {
      'vendorUid': 'uid3',
      'name': 'Deniz Kenarı',
      'city': 'İzmir',
      'capacity': 300,
      'priceKurus': 25000000,
      'active': true,
    },
    requiredFields: ['vendorUid', 'name', 'city', 'capacity', 'active'],
    read: (id, d) => Venue.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.vendorServices,
    id: 'hizmet1',
    valid: {
      'vendorUid': 'uid3',
      'name': 'Düğün fotoğrafı',
      'category': 'photo',
      'city': 'İzmir',
      'priceKurus': 3000000,
      'active': true,
    },
    requiredFields: ['vendorUid', 'name', 'category', 'city', 'active'],
    enums: ['category'],
    read: (id, d) => VendorService.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.quotes,
    id: 'teklif1',
    valid: {
      'eventId': 'dugun1',
      'vendorUid': 'uid3',
      'itemType': 'venue',
      'itemId': 'Mekan01',
      'status': 'requested',
      'priceKurus': 24000000,
    },
    requiredFields: ['eventId', 'vendorUid', 'itemType', 'itemId', 'status'],
    enums: ['itemType', 'status'],
    read: (id, d) => Quote.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.bookings,
    id: slot,
    valid: {
      'quoteId': 'teklif1',
      'eventId': 'dugun1',
      'vendorUid': 'uid3',
      'dateKey': '2027-06-12',
      'status': 'confirmed',
      'priceKurus': 24000000,
    },
    requiredFields: [
      'quoteId',
      'eventId',
      'vendorUid',
      'dateKey',
      'status',
      'priceKurus',
    ],
    enums: ['status'],
    read: (id, d) => Booking.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.payments,
    id: 'odeme1',
    valid: {
      'bookingId': slot,
      'eventId': 'dugun1',
      'amountKurus': 5000000,
      'paidOn': '2027-01-15',
    },
    requiredFields: ['bookingId', 'eventId', 'amountKurus', 'paidOn'],
    read: (id, d) => Payment.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.reviews,
    id: slot,
    valid: {
      'vendorUid': 'uid3',
      'eventId': 'dugun1',
      'rating': 5,
      'text': 'Çok memnun kaldık.',
      'visible': true,
    },
    requiredFields: ['vendorUid', 'eventId', 'rating', 'text', 'visible'],
    read: (id, d) => Review.fromMap(id, d).toMap(),
  ),
  ModelCase(
    name: Collections.organizerCodes,
    id: '7K3Q9XMP',
    valid: {'uid': 'uid2', 'displayName': 'Selin Kaya'},
    requiredFields: ['uid', 'displayName'],
    read: (id, d) => OrganizerCode.fromMap(id, d).toMap(),
  ),
];

ModelCase caseOf(String name) => cases.firstWhere((c) => c.name == name);

/// Geçerli örnekte tek alanı değiştirip modeli okur.
/// Masa kapasitesi sınırı denenirken davetli listesi boş tutulur; aksi halde
/// kapasite kuralı alanın kendi sınırından önce devreye girer.
Map<String, Object?> readWith(String name, String field, Object? value) {
  final c = caseOf(name);
  final base = name == Collections.tables && field == 'capacity'
      ? withValue(c.valid, 'guestIds', <String>[])
      : c.valid;
  return c.read(c.id, withValue(base, field, value));
}

void expectRejected(String name, String field, Object? value) =>
    expect(() => readWith(name, field, value), throwsModel);

void expectAccepted(String name, String field, Object? value) =>
    expect(readWith(name, field, value)[field], value);

void main() {
  test('AC-2.6 16 koleksiyonun her biri için model vardır', () {
    expect(cases.map((c) => c.name).toSet(), Collections.all.toSet());
  });

  cases.forEach(runCommonCases);

  group('AC-2.6 metin sınırları', () {
    const limits = <(String, String, int, int)>[
      (Collections.users, 'displayName', 2, 60),
      (Collections.events, 'title', 2, 80),
      (Collections.events, 'city', 2, 40),
      (Collections.events, 'organizerName', 2, 60),
      (Collections.organizerCodes, 'displayName', 2, 60),
      (Collections.expenses, 'note', 1, 200),
      (Collections.guests, 'name', 1, 80),
      (Collections.tables, 'label', 1, 30),
      (Collections.tasks, 'title', 2, 80),
      (Collections.vendors, 'businessName', 2, 80),
      (Collections.vendors, 'city', 2, 40),
      (Collections.venues, 'name', 2, 80),
      (Collections.venues, 'city', 2, 40),
      (Collections.vendorServices, 'name', 2, 80),
      (Collections.vendorServices, 'city', 2, 40),
      (Collections.reviews, 'text', 1, 1000),
    ];
    for (final (name, field, min, max) in limits) {
      test('$name.$field $min–$max karakter', () {
        expectAccepted(name, field, 'a' * min);
        expectAccepted(name, field, 'a' * max);
        expectRejected(name, field, 'a' * (min - 1));
        expectRejected(name, field, 'a' * (max + 1));
        expectRejected(name, field, ' ' * (max + 1));
      });
    }

    test('metin kırpılarak kaydedilir', () {
      expect(
        readWith(Collections.users, 'displayName', '  Ayşe  ')['displayName'],
        'Ayşe',
      );
    });
  });

  group('AC-2.6 sayı sınırları', () {
    const limits = <(String, String, int, int)>[
      (Collections.tables, 'capacity', 1, 30),
      (Collections.venues, 'capacity', 1, 5000),
      (Collections.reviews, 'rating', 1, 5),
    ];
    for (final (name, field, min, max) in limits) {
      test('$name.$field $min–$max', () {
        expect(readWith(name, field, min)[field], min);
        expectRejected(name, field, min - 1);
        expectRejected(name, field, max + 1);
        expectRejected(name, field, 3.5);
      });
    }
    test('reviews.rating 5 kabul edilir', () {
      expectAccepted(Collections.reviews, 'rating', 5);
    });
    test('venues.capacity 5000 kabul edilir', () {
      expectAccepted(Collections.venues, 'capacity', 5000);
    });
  });

  group('AC-2.6 ve AC-2.11 tutarlar', () {
    const fields = <(String, String)>[
      (Collections.budgets, 'targetKurus'),
      (Collections.expenses, 'amountKurus'),
      (Collections.venues, 'priceKurus'),
      (Collections.vendorServices, 'priceKurus'),
      (Collections.quotes, 'priceKurus'),
      (Collections.bookings, 'priceKurus'),
      (Collections.payments, 'amountKurus'),
    ];
    for (final (name, field) in fields) {
      test('$name.$field 1 ile 10.000.000.000 arası tam sayı', () {
        expectAccepted(name, field, 1);
        expectAccepted(name, field, 10000000000);
        expectRejected(name, field, 0);
        expectRejected(name, field, -100);
        expectRejected(name, field, 10000000001);
        expectRejected(name, field, 100.5);
      });
    }
  });

  group('AC-2.6 günler', () {
    const fields = <(String, String)>[
      (Collections.events, 'dateKey'),
      (Collections.tasks, 'dueDate'),
      (Collections.payments, 'paidOn'),
    ];
    for (final (name, field) in fields) {
      test('$name.$field takvimde gerçek gün olmalı', () {
        expectAccepted(name, field, '2028-02-29');
        expectRejected(name, field, '2027-02-29');
        expectRejected(name, field, '12.06.2027');
      });
    }
  });

  group('AC-2.6 ilişki ve durum kuralları', () {
    test('düğün sahibi organizatör olamaz', () {
      expectRejected(Collections.events, 'organizerUid', 'uid1');
    });

    test('AC-4.2 organizatör alanları üçü birlikte bulunur', () {
      final valid = caseOf(Collections.events).valid;
      for (final missing in [
        ['organizerUid'],
        ['organizerName'],
        ['organizerCode'],
        ['organizerUid', 'organizerName'],
        ['organizerUid', 'organizerCode'],
        ['organizerName', 'organizerCode'],
      ]) {
        final data = Map.of(valid)..removeWhere((k, _) => missing.contains(k));
        expect(
          () => WeddingEvent.fromMap('dugun1', data),
          throwsModel,
          reason: '$missing eksik',
        );
      }
    });

    test('AC-4.2 geçersiz organizatör kodu reddedilir', () {
      expectRejected(Collections.events, 'organizerCode', '7K3Q-9XMP');
      expectRejected(Collections.events, 'organizerCode', '0K3Q9XMP');
    });

    test('AC-4.2 organizer_codes belge kimliği kod biçiminde olmalı', () {
      final valid = caseOf(Collections.organizerCodes).valid;
      for (final id in ['7k3q9xmp', '7K3Q9XM', 'OK3Q9XMP', 'kod1']) {
        expect(() => OrganizerCode.fromMap(id, valid), throwsModel);
      }
    });

    test('telefon isteğe bağlıdır ve boşlukları silinir', () {
      expect(
        readWith(Collections.guests, 'phone', '0532 123 45 67')['phone'],
        '05321234567',
      );
      expectRejected(Collections.guests, 'phone', '123');
    });

    test('masada tekrarlanan davetli reddedilir', () {
      expectRejected(Collections.tables, 'guestIds', ['davetli1', 'davetli1']);
    });

    test('masa kapasitesi aşılamaz', () {
      final c = caseOf(Collections.tables);
      final full = {
        ...c.valid,
        'capacity': 2,
        'guestIds': ['a', 'b', 'c'],
      };
      expect(() => c.read(c.id, full), throwsModel);
      expect(
        c.read(c.id, {
          ...full,
          'guestIds': ['a', 'b'],
        }),
        isNotEmpty,
      );
    });

    test('masa listesinde metin dışı öğe reddedilir', () {
      expectRejected(Collections.tables, 'guestIds', ['davetli1', 7]);
    });

    test('fiyat verilen ve kabul edilen teklifte fiyat zorunlu', () {
      final c = caseOf(Collections.quotes);
      for (final status in ['priced', 'accepted']) {
        final data = without({...c.valid, 'status': status}, 'priceKurus');
        expect(() => c.read(c.id, data), throwsModel);
      }
      for (final status in ['requested', 'rejected', 'declined']) {
        final data = without({...c.valid, 'status': status}, 'priceKurus');
        expect(c.read(c.id, data)['status'], status);
      }
    });

    test('rezervasyon kimliği ilan türü, ilan kimliği ve günle uyumlu', () {
      final c = caseOf(Collections.bookings);
      expect(Booking.fromMap(slot, c.valid).itemType, ItemType.venue);
      expect(Booking.fromMap(slot, c.valid).itemId, 'Mekan01');
      for (final id in [
        'venue_Mekan01_2027-06-13',
        'hall_Mekan01_2027-06-12',
        'venue_Mekan_01_2027-06-12',
        'venue__2027-06-12',
        'Mekan01',
      ]) {
        expect(() => c.read(id, c.valid), throwsModel, reason: id);
      }
    });

    test('slotId üretimi', () {
      expect(
        Booking.slotId(ItemType.service, 'Hizmet9', '2027-06-12'),
        'service_Hizmet9_2027-06-12',
      );
      expect(
        () => Booking.slotId(ItemType.venue, 'a_b', '2027-06-12'),
        throwsModel,
      );
      expect(
        () => Booking.slotId(ItemType.venue, 'ab', '2027-02-30'),
        throwsModel,
      );
    });
  });

  group('AC-2.17 ilan kimliği yalnız harf ve rakam', () {
    const bad = ['Mekan_01', 'Mekan-01', 'Mekân01'];
    for (final name in [Collections.venues, Collections.vendorServices]) {
      test('$name belge kimliği', () {
        final c = caseOf(name);
        expect(c.read('Mekan01', c.valid), isNotEmpty);
        for (final id in bad) {
          expect(() => c.read(id, c.valid), throwsModel, reason: id);
        }
      });
    }

    test('quotes.itemId', () {
      expectAccepted(Collections.quotes, 'itemId', 'Mekan01');
      for (final id in bad) {
        expectRejected(Collections.quotes, 'itemId', id);
      }
    });

    test('slotId yardımcısı', () {
      for (final id in bad) {
        expect(
          () => Booking.slotId(ItemType.venue, id, '2027-06-12'),
          throwsModel,
          reason: id,
        );
      }
    });
  });

  group('AC-2.6 değişmezlik ve eşitlik', () {
    test('aynı veriden okunan modeller eşittir', () {
      for (final c in cases) {
        expect(c.read(c.id, c.valid), c.read(c.id, Map.of(c.valid)));
      }
      final a = AppUser.fromMap('uid1', caseOf(Collections.users).valid);
      final b = AppUser.fromMap('uid1', caseOf(Collections.users).valid);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == a.copyWith(displayName: 'Başka Ad'), isFalse);
    });

    test('copyWith isteğe bağlı alanı temizler', () {
      final user = AppUser.fromMap('uid1', caseOf(Collections.users).valid);
      expect(user.copyWith(clearRequestedRole: true).requestedRole, isNull);
      expect(
        user.copyWith(role: UserRole.vendor).requestedRole,
        RequestedRole.organizer,
      );
    });

    test('masa listesi dışarıdan değiştirilemez', () {
      final table = SeatingTable.fromMap(
        'masa1',
        caseOf(Collections.tables).valid,
      );
      expect(() => table.guestIds.add('x'), throwsUnsupportedError);
    });

    test('geçersiz nesne Firestore Map’ine dönüştürülemez', () {
      const review = Review(
        id: 'r1',
        vendorUid: 'uid3',
        eventId: 'dugun1',
        rating: 6,
        text: 'Güzel',
        visible: true,
      );
      expect(review.toMap, throwsModel);
    });
  });
}
