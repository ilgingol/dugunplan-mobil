import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/guest_rules.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/guests/presentation/widgets/guest_widgets.dart';
import 'package:dugunplan/core/theme.dart';
import 'package:flutter_test/flutter_test.dart';

import '../plan/fakes.dart';
import 'guests_helpers.dart';

void main() {
  group('AC-7.1 Türkçe harfler', () {
    test('trLower ve trUpper İ, I, i, ı', () {
      expect(trLower('İSTANBUL IŞIK'), 'istanbul ışık');
      expect(trUpper('istanbul ışık'), 'İSTANBUL IŞIK');
      expect(trLower('Iİ'), 'ıi');
      expect(trUpper('ıi'), 'Iİ');
    });

    test('collapse ve nameKey', () {
      expect(collapse('  Ayşe   Yılmaz \t'), 'Ayşe Yılmaz');
      expect(nameKey('  AYŞE  yılmaz'), 'ayşe yılmaz');
    });
  });

  group('AC-7.1 sıra', () {
    test('Türkçe alfabe sırası', () {
      final names = [
        'Zeynep',
        'Ömer',
        'İlker',
        'Oya',
        'Irmak',
        'Ilgın',
        'Çağla',
        'Can',
      ]..sort(compareGuestNames);
      expect(names, [
        'Can',
        'Çağla',
        'Ilgın',
        'Irmak',
        'İlker',
        'Oya',
        'Ömer',
        'Zeynep',
      ]);
    });

    test('boşluk harflerden önce; kısa olan önce; harf dışı sonra', () {
      expect(compareGuestNames('Ali Can', 'Alican'), lessThan(0));
      expect(compareGuestNames('Ali', 'Ali Can'), lessThan(0));
      expect(compareGuestNames('Zeki', '1. masa'), lessThan(0));
      expect(compareGuestNames('ali', 'Ali'), isNot(0));
      expect(compareGuestNames('Ali', 'Ali'), 0);
    });
  });

  group('AC-7.1 harf başlığı ve baş harfler', () {
    test('letterOf', () {
      expect(letterOf('ilker'), 'İ');
      expect(letterOf('Işık'), 'I');
      expect(letterOf('  çağla'), 'Ç');
      expect(letterOf('1. Masa'), '#');
      expect(letterOf('Émile'), '#');
    });

    test('initialsOf', () {
      expect(initialsOf('Ayşe Yılmaz'), 'AY');
      expect(initialsOf('ilker'), 'İ');
      expect(initialsOf('  ışık   can  öz'), 'IC');
    });
  });

  group('AC-7.1 telefon', () {
    test('parsePhone', () {
      expect(parsePhone('').value, isNull);
      expect(parsePhone('   ').error, isNull);
      expect(parsePhone('0532 123 45 67').value, '05321234567');
      expect(parsePhone('+90 532 123 45 67').value, '+905321234567');
      expect(parsePhone('053212345').error, PhoneError.invalid);
      expect(parsePhone('1234567890123456').error, PhoneError.invalid);
      expect(parsePhone('0532abc4567').error, PhoneError.invalid);
      expect(parsePhone('5321234567').value, '5321234567');
    });

    test('formatPhone', () {
      expect(formatPhone('05321234567'), '0532 123 45 67');
      expect(formatPhone('+905321234567'), '+90 532 123 45 67');
      expect(formatPhone('+4915112345678'), '+4915112345678');
    });
  });

  group('AC-7.1 arama', () {
    test('matchesSearch', () {
      for (final n in ['Ayşe', 'Aydın', 'Kayra', 'Ayhan']) {
        expect(matchesSearch(n, 'ay'), isTrue, reason: n);
      }
      expect(matchesSearch('Ilgın', 'i'), isFalse);
      expect(matchesSearch('Işık', 'IŞIK'), isTrue);
      expect(matchesSearch('Burak', '  '), isTrue);
      expect(matchesSearch('Ayşe  Yılmaz', 'ayşe y'), isTrue);
    });
  });

  group('AC-7.1 satırlar ve sayılar', () {
    test('guestRowsOf: yanıtsız Bekliyor, bekleme bayrağı, sıra', () {
      final rows = guestRowsOf(
        [
          s(konuk('b', 'Zeynep')),
          s(konuk('a', 'Can'), pending: true),
          s(konuk('c', 'Çağla')),
        ],
        [
          s(rsvp('b', RsvpStatus.declined), pending: true),
          s(rsvp('a', RsvpStatus.attending)),
        ],
      );
      expect(rows.map((r) => r.guest.value.name), ['Can', 'Çağla', 'Zeynep']);
      expect(rows.map((r) => r.status), [
        RsvpStatus.attending,
        RsvpStatus.pending,
        RsvpStatus.declined,
      ]);
      expect(rows.map((r) => r.pending), [true, false, true]);
      expect(rows.map((r) => r.hasRsvp), [true, false, true]);
    });

    test('statusCounts', () {
      final c = statusCounts(
        guestRowsOf(
          [for (final g in fullGuests()) s(g)],
          [for (final r in fullRsvps()) s(r)],
        ),
      );
      expect((c.attending, c.pending, c.declined, c.total), (3, 2, 1, 6));
    });

    test('sameNameGuest: büyük/küçük harf, fazla boşluk, exceptId', () {
      final list = [s(konuk('k1', 'Ayşe Yılmaz'))];
      expect(sameNameGuest('  AYŞE   yılmaz ', list)?.id, 'k1');
      expect(sameNameGuest('Ayşe Yılmaz', list, exceptId: 'k1'), isNull);
      expect(sameNameGuest('Ayşe', list), isNull);
      expect(sameNameGuest('   ', list), isNull);
    });

    test('etiketler ve avatar rengi', () {
      expect(GuestSide.values.map(sideLabel), [
        'Gelin tarafı',
        'Damat tarafı',
        'Ortak',
      ]);
      expect(statusOrder.map(statusLabel), ['Geliyor', 'Bekliyor', 'Gelmiyor']);
      // 'k1' kod birimleri toplamı 107 + 49 = 156; 156 % 6 = 0.
      expect(avatarColorOf('k1'), Palette.burgundy);
      expect(avatarColorOf('k2'), Palette.gold);
    });
  });
}
