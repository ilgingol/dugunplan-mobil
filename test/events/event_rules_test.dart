import 'dart:math';

import 'package:dugunplan/features/events/domain/event_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  group('AC-4.4 tarih', () {
    test('turkeyToday UTC 20:59 ve 21:00 sınırında günü doğru verir', () {
      expect(
        turkeyToday(DateTime.utc(2027, 6, 11, 20, 59)),
        DateTime.utc(2027, 6, 11),
      );
      expect(
        turkeyToday(DateTime.utc(2027, 6, 11, 21)),
        DateTime.utc(2027, 6, 12),
      );
      expect(
        turkeyToday(DateTime.utc(2026, 12, 31, 21, 30)),
        DateTime.utc(2027),
      );
    });

    test('dateKeyOf iki basamaklı ay ve gün üretir', () {
      expect(dateKeyOf(DateTime.utc(2027, 3, 5)), '2027-03-05');
      expect(dateKeyOf(DateTime(2027, 12, 31)), '2027-12-31');
    });

    test('daysUntil gelecek, bugün, geçmiş, artık yıl ve yıl dönümü', () {
      final today = DateTime.utc(2027, 1, 10);
      expect(daysUntil('2027-01-11', today), 1);
      expect(daysUntil('2027-01-10', today), 0);
      expect(daysUntil('2027-01-09', today), -1);
      expect(daysUntil('2028-03-01', DateTime.utc(2028, 2, 28)), 2);
      expect(daysUntil('2027-03-01', DateTime.utc(2027, 2, 28)), 1);
      expect(daysUntil('2028-01-01', DateTime.utc(2027, 12, 31)), 1);
      expect(daysUntil('2030-11-17', today), 1407);
    });

    test('seasonOf 12 ay', () {
      const expected = [
        Season.winter,
        Season.winter,
        Season.spring,
        Season.spring,
        Season.spring,
        Season.summer,
        Season.summer,
        Season.summer,
        Season.autumn,
        Season.autumn,
        Season.autumn,
        Season.winter,
      ];
      for (var month = 1; month <= 12; month++) {
        final key = '2027-${month.toString().padLeft(2, '0')}-15';
        expect(seasonOf(key), expected[month - 1], reason: key);
      }
    });

    test('formatDate ve formatLongDate', () {
      expect(formatDate('2027-06-12'), '12 Haziran 2027');
      expect(formatLongDate('2027-06-12'), '12 Haziran 2027, Cumartesi');
      expect(formatLongDate('2028-02-05'), '5 Şubat 2028, Cumartesi');
      expect(formatLongDate('2027-01-11'), '11 Ocak 2027, Pazartesi');
      expect(formatDate('2027-08-01'), '1 Ağustos 2027');
    });
  });

  group('AC-4.4 sıralama', () {
    final today = DateTime.utc(2027, 1, 10);
    final a = wedding(id: 'a', title: 'B', dateKey: '2027-05-01');
    final b = wedding(id: 'b', title: 'A', dateKey: '2027-05-01');
    final c = wedding(id: 'c', title: 'A', dateKey: '2027-05-01');
    final todayEvent = wedding(id: 't', dateKey: '2027-01-10');
    final later = wedding(id: 'l', dateKey: '2027-09-01');
    final past1 = wedding(id: 'p1', dateKey: '2026-12-01');
    final past2 = wedding(id: 'p2', dateKey: '2026-06-01');

    test('compareEvents: gün, başlık, kimlik', () {
      final sorted = [a, c, b]..sort(compareEvents);
      expect(sorted.map((e) => e.id), ['b', 'c', 'a']);
    });

    test('splitActive gelecek, bugün ve geçmiş', () {
      final (featured, others) = splitActive([
        past2,
        later,
        past1,
        todayEvent,
        a,
      ], today);
      expect(featured?.id, 't');
      expect(others.map((e) => e.id), ['a', 'l', 'p1', 'p2']);
    });

    test('splitActive hepsi geçmişse öne çıkan yok', () {
      final (featured, others) = splitActive([past2, past1], today);
      expect(featured, isNull);
      expect(others.map((e) => e.id), ['p1', 'p2']);
    });

    test('splitActive aynı gün ve aynı başlık', () {
      final (featured, others) = splitActive([a, c, b], today);
      expect(featured?.id, 'b');
      expect(others.map((e) => e.id), ['c', 'a']);
    });

    test('splitActive boş liste', () {
      final (featured, others) = splitActive(const [], today);
      expect(featured, isNull);
      expect(others, isEmpty);
    });

    test('sortArchived en yeni gün önce', () {
      expect(sortArchived([past2, later, past1]).map((e) => e.id), [
        'l',
        'p1',
        'p2',
      ]);
    });
  });

  group('AC-4.4 doğrulayıcılar', () {
    test('başlık 2–80', () {
      const message = 'Başlık 2 ile 80 karakter arasında olmalı.';
      expect(titleError('A'), message);
      expect(titleError('AB'), isNull);
      expect(titleError('A' * 80), isNull);
      expect(titleError('A' * 81), message);
      expect(titleError('  A  '), message);
      expect(titleError('  AB  '), isNull);
    });

    test('şehir 2–40', () {
      const message = 'Şehir 2 ile 40 karakter arasında olmalı.';
      expect(cityError('İ'), message);
      expect(cityError('İz'), isNull);
      expect(cityError('a' * 40), isNull);
      expect(cityError('a' * 41), message);
      expect(cityError('   '), message);
    });

    test('tarih', () {
      final today = DateTime.utc(2027, 1, 10);
      expect(dateError(null, today), 'Tarih seç.');
      expect(dateError('2027-01-09', today), 'Geçmiş bir gün seçilemez.');
      expect(dateError('2027-01-10', today), isNull);
      expect(dateError('2037-01-10', today), isNull);
    });
  });

  group('AC-4.4 organizatör kodu', () {
    test('alfabe 31 karakter, 0 1 I L O yok', () {
      expect(organizerCodeAlphabet.length, 31);
      for (final c in ['0', '1', 'I', 'L', 'O']) {
        expect(organizerCodeAlphabet.contains(c), isFalse);
      }
    });

    test('tohumlu Random ile üretilen kodlar alfabeden 8 karakter', () {
      final random = Random(42);
      for (var i = 0; i < 200; i++) {
        final code = generateOrganizerCode(random);
        expect(code.length, 8);
        expect(normalizeOrganizerCode(code), code);
      }
      expect(
        generateOrganizerCode(Random(7)),
        generateOrganizerCode(Random(7)),
      );
    });

    test('normalizeOrganizerCode', () {
      expect(normalizeOrganizerCode('7k3q9xmp'), '7K3Q9XMP');
      expect(normalizeOrganizerCode('7K3Q-9XMP'), '7K3Q9XMP');
      expect(normalizeOrganizerCode(' 7K3Q 9XMP '), '7K3Q9XMP');
      expect(normalizeOrganizerCode('7K3Q9XM'), isNull);
      expect(normalizeOrganizerCode('7K3Q9XMPA'), isNull);
      expect(normalizeOrganizerCode('0K3Q9XMP'), isNull);
      expect(normalizeOrganizerCode('OK3Q9XMP'), isNull);
      expect(normalizeOrganizerCode('IK3Q9XMP'), isNull);
      expect(normalizeOrganizerCode('LK3Q9XMP'), isNull);
      expect(normalizeOrganizerCode('ŞK3Q9XMP'), isNull);
      expect(normalizeOrganizerCode('ık3q9xmp'), isNull);
      expect(normalizeOrganizerCode('i23456789'), isNull);
    });

    test('formatOrganizerCode ve organizerShareText', () {
      expect(formatOrganizerCode('7K3Q9XMP'), '7K3Q-9XMP');
      expect(
        organizerShareText('7K3Q9XMP'),
        'DüğünPlan organizatör kodum: 7K3Q-9XMP',
      );
    });

    test('firstName', () {
      expect(firstName('Selin Kaya'), 'Selin');
      expect(firstName('  Ayşe  Nur Yılmaz '), 'Ayşe');
      expect(firstName('Deniz'), 'Deniz');
    });
  });
}
