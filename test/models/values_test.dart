import 'package:dugunplan/core/firebase/collections.dart';
import 'package:dugunplan/core/model/values.dart';
import 'package:flutter_test/flutter_test.dart';

import 'model_cases.dart';

void main() {
  group('AC-2.5 DateKey', () {
    for (final value in ['2027-01-31', '2028-02-29', '2027-12-31']) {
      test('$value kabul edilir', () {
        expect(Values.dateKey('t', 'f', value), value);
      });
    }
    for (final value in [
      '2027-02-29',
      '2027-04-31',
      '2027-13-01',
      '2027-00-10',
      '2027-1-05',
      '27-01-05',
      '2027/01/05',
      '',
    ]) {
      test('"$value" reddedilir', () {
        expect(() => Values.dateKey('t', 'f', value), throwsModel);
      });
    }
  });

  group('AC-2.5 ve AC-2.11 Kurus', () {
    test('1 ve üst sınır kabul edilir', () {
      expect(Values.kurus('t', 'f', 1), 1);
      expect(Values.kurus('t', 'f', 10000000000), 10000000000);
      expect(Values.maxKurus, 10000000000);
    });
    for (final value in [0, -1, 10000000001]) {
      test('$value reddedilir', () {
        expect(() => Values.kurus('t', 'f', value), throwsModel);
      });
    }
  });

  group('AC-2.5 metin', () {
    test('kırpılır ve sonra ölçülür', () {
      expect(Values.text('t', 'f', '  Ayşe  ', min: 2, max: 5), 'Ayşe');
    });
    test('kırpıldıktan sonra kısa kalırsa reddedilir', () {
      expect(() => Values.text('t', 'f', '  a  ', min: 2, max: 5), throwsModel);
    });
    test('uzun metin reddedilir', () {
      expect(
        () => Values.text('t', 'f', 'abcdef', min: 2, max: 5),
        throwsModel,
      );
    });
    test('Türkçe karakterler bir karakter sayılır', () {
      expect(Values.text('t', 'f', 'ğüşiöç', min: 6, max: 6), 'ğüşiöç');
    });
  });

  group('AC-2.5 telefon', () {
    test('boşluklar silinir', () {
      expect(Values.phone('t', 'f', '0532 123 45 67'), '05321234567');
    });
    test('+ ile 15 rakam kabul edilir', () {
      expect(Values.phone('t', 'f', '+905321234567'), '+905321234567');
      expect(Values.phone('t', 'f', '+123456789012345'), '+123456789012345');
    });
    test('10 rakam kabul edilir', () {
      expect(Values.phone('t', 'f', '5321234567'), '5321234567');
    });
    for (final value in [
      '532123456',
      '1234567890123456',
      '0532-123-4567',
      '+90 abc',
      '++905321234567',
    ]) {
      test('"$value" reddedilir', () {
        expect(() => Values.phone('t', 'f', value), throwsModel);
      });
    }
  });

  group('AC-2.5 koleksiyonlar', () {
    test('16 farklı koleksiyon adı tanımlıdır', () {
      expect(Collections.all.toSet(), hasLength(16));
    });
  });

  group('AC-4.2 organizatör kodu', () {
    test('alfabeden 8 karakter kabul edilir', () {
      expect(Values.organizerCode('t', 'f', '7K3Q9XMP'), '7K3Q9XMP');
      expect(Values.organizerCode('t', 'f', '23456789'), '23456789');
    });

    for (final value in [
      '7K3Q9XM',
      '7K3Q9XMPA',
      '7k3q9xmp',
      '7K3Q-9XMP',
      '0K3Q9XMP',
      '1K3Q9XMP',
      'IK3Q9XMP',
      'LK3Q9XMP',
      'OK3Q9XMP',
      '',
    ]) {
      test('"$value" reddedilir', () {
        expect(() => Values.organizerCode('t', 'f', value), throwsModel);
      });
    }
  });

  group('AC-2.5 hata mesajı', () {
    test('koleksiyon ve alan adını içerir', () {
      try {
        Values.kurus('expenses', 'amountKurus', 0);
        fail('hata beklendi');
      } catch (error) {
        expect(error.toString(), contains('expenses.amountKurus'));
      }
    });
  });
}
