import 'package:dugunplan/core/model/money.dart';
import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/budget/domain/budget.dart';
import 'package:dugunplan/features/events/domain/event_rules.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/plan/domain/plan_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

final _today = DateTime.utc(2027, 1, 10);

String _plus(int days) => dateKeyOf(_today.add(Duration(days: days)));

void main() {
  group('AC-5.3 formatMoney', () {
    test('örnekler, 0 ve kuruşlu tutar', () {
      expect(formatMoney(18600000), '186.000\u00A0₺');
      expect(formatMoney(4250000), '42.500\u00A0₺');
      expect(formatMoney(123450), '1.234,50\u00A0₺');
      expect(formatMoney(0), '0\u00A0₺');
      expect(formatMoney(5), '0,05\u00A0₺');
      expect(formatMoney(100000000000), '1.000.000.000\u00A0₺');
    });
  });

  group('AC-5.3 budgetSummaryOf', () {
    test('hedef yok ve gider yok', () {
      final r = budgetSummaryOf(sdoc<Budget>(null), const []);
      expect(r.noTarget, isTrue);
      expect(r.target, isNull);
      expect(r.percent, isNull);
      expect(r.hasPending, isFalse);
    });

    test('hedef yok, gider var: oran yok', () {
      final r = budgetSummaryOf(null, [s1(expense('e1', 4250000))]);
      expect(r.noTarget, isFalse);
      expect(r.spent, 4250000);
      expect(r.percent, isNull);
      expect(r.remaining, isNull);
      expect(r.over, isNull);
    });

    test('%62 ve kalan', () {
      final r = budgetSummaryOf(sdoc(budget(30000000)), [
        s1(expense('e1', 10000000)),
        s1(expense('e2', 8600000)),
      ]);
      expect(r.spent, 18600000);
      expect(r.percent, 62);
      expect(r.remaining, 11400000);
      expect(r.over, isNull);
    });

    test('%99,8 aşağı yuvarlanır', () {
      final r = budgetSummaryOf(sdoc(budget(100000)), [
        s1(expense('e1', 99800)),
      ]);
      expect(r.percent, 99);
    });

    test('tam hedef: kalan 0, aşım yok', () {
      final r = budgetSummaryOf(sdoc(budget(100000)), [
        s1(expense('e1', 100000)),
      ]);
      expect(r.percent, 100);
      expect(r.remaining, 0);
      expect(r.over, isNull);
    });

    test('%108 aşım', () {
      final r = budgetSummaryOf(sdoc(budget(30000000)), [
        s1(expense('e1', 32400000)),
      ]);
      expect(r.percent, 108);
      expect(r.over, 2400000);
      expect(r.remaining, isNull);
    });

    test('bekleyen gider toplama girmez', () {
      final r = budgetSummaryOf(sdoc(budget(100000)), [
        s1(expense('e1', 40000)),
        s(expense('e2', 30000), pending: true),
      ]);
      expect(r.spent, 40000);
      expect(r.hasPending, isTrue);
    });

    test('bekleyen hedef gösterilir', () {
      final r = budgetSummaryOf(sdoc(budget(100000), pending: true), const []);
      expect(r.target, 100000);
      expect(r.hasPending, isTrue);
      expect(r.noTarget, isFalse);
    });

    test('bekleyen düzenleme: düzenlenen gider toplamdan düşer', () {
      // e1 sunucuda 40.000 kuruştu; yerelde 50.000 yapıldı ve onay bekliyor.
      final r = budgetSummaryOf(sdoc(budget(100000)), [
        s(expense('e1', 50000), pending: true),
        s1(expense('e2', 10000)),
      ]);
      expect(r.spent, 10000);
      expect(r.hasPending, isTrue);
    });
  });

  group('AC-5.3 attendanceOf', () {
    test('yanıtsız davetli bekliyor sayılır', () {
      final r = attendanceOf(
        [s1(guest('g1')), s1(guest('g2')), s1(guest('g3'))],
        [
          s1(rsvp('g1', RsvpStatus.attending)),
          s1(rsvp('g2', RsvpStatus.declined)),
        ],
      );
      expect((r.total, r.attending, r.pending, r.declined), (3, 1, 1, 1));
      expect(r.hasPending, isFalse);
    });

    test('davetlisi olmayan yanıt yok sayılır', () {
      final r = attendanceOf(
        [s1(guest('g1'))],
        [s1(rsvp('yok', RsvpStatus.attending))],
      );
      expect((r.total, r.attending, r.pending), (1, 0, 1));
    });

    test('bekleyen davetli sayılmaz', () {
      final r = attendanceOf(
        [s1(guest('g1')), s(guest('g2'), pending: true)],
        [s1(rsvp('g2', RsvpStatus.attending))],
      );
      expect((r.total, r.attending, r.pending), (1, 0, 1));
      expect(r.hasPending, isTrue);
    });

    test('bekleyen yanıt: davetli bekliyor sayılır', () {
      final r = attendanceOf(
        [s1(guest('g1'))],
        [s(rsvp('g1', RsvpStatus.attending), pending: true)],
      );
      expect((r.total, r.attending, r.pending), (1, 0, 1));
      expect(r.hasPending, isTrue);
    });

    test('bekleyen düzenleme: yanıtı değişen davetli bekliyor sayılır', () {
      // g1 sunucuda geliyor idi; yerelde gelmiyor yapıldı ve onay bekliyor.
      final r = attendanceOf(
        [s1(guest('g1')), s1(guest('g2'))],
        [
          s(rsvp('g1', RsvpStatus.declined), pending: true),
          s1(rsvp('g2', RsvpStatus.attending)),
        ],
      );
      expect((r.attending, r.pending, r.declined), (1, 1, 0));
    });
  });

  group('AC-5.3 seatingOf', () {
    final yes = RsvpStatus.attending;

    test('masasız', () {
      final r = seatingOf(const [], [s1(guest('g1'))], [s1(rsvp('g1', yes))]);
      expect(r.tableCount, 0);
    });

    test('gelecek kişi yok', () {
      final r = seatingOf([s1(table('t1'))], [s1(guest('g1'))], const []);
      expect((r.tableCount, r.attending), (1, 0));
    });

    test('kimse yerleşmemiş, hepsi yerleşmiş, kısmen yerleşmiş', () {
      final rsvps = [s1(rsvp('g1', yes)), s1(rsvp('g2', yes))];
      final tables = [s1(table('t1'))];
      expect(
        seatingOf(tables, [s1(guest('g1')), s1(guest('g2'))], rsvps).seated,
        0,
      );
      final all = seatingOf(tables, [
        s1(guest('g1', table: 't1')),
        s1(guest('g2', table: 't1')),
      ], rsvps);
      expect((all.attending, all.seated), (2, 2));
      final some = seatingOf(tables, [
        s1(guest('g1', table: 't1')),
        s1(guest('g2')),
      ], rsvps);
      expect((some.attending, some.seated), (2, 1));
    });

    test('masası dolu ama gelmiyor durumundaki davetli sayılmaz', () {
      final r = seatingOf(
        [s1(table('t1'))],
        [s1(guest('g1', table: 't1')), s1(guest('g2', table: 't1'))],
        [s1(rsvp('g1', yes)), s1(rsvp('g2', RsvpStatus.declined))],
      );
      expect((r.attending, r.seated), (1, 1));
    });

    test('bekleyen masa ve davetli sayılmaz', () {
      final r = seatingOf(
        [s1(table('t1')), s(table('t2'), pending: true)],
        [s(guest('g1', table: 't1'), pending: true)],
        [s1(rsvp('g1', yes))],
      );
      expect((r.tableCount, r.attending, r.seated), (1, 0, 0));
      expect(r.hasPending, isTrue);
    });

    test('P-8.1: sahipsiz tableId ve bekleyen masaya bağlı davetli yerleşmiş '
        'sayılmaz', () {
      final r = seatingOf(
        [s1(table('t1')), s(table('t2'), pending: true)],
        [
          s1(guest('g1', table: 't1')),
          s1(guest('g2', table: 'silinmis')),
          s1(guest('g3', table: 't2')),
        ],
        [s1(rsvp('g1', yes)), s1(rsvp('g2', yes)), s1(rsvp('g3', yes))],
      );
      expect((r.attending, r.seated), (3, 1));
    });
  });

  group('AC-5.3 tasksOf', () {
    test('tarih sırası, en eski geciken başta, tarihsizler sonda', () {
      final r = tasksOf([
        s1(task('a', 'Tarihsiz')),
        s1(task('b', 'Gelecek', due: _plus(5))),
        s1(task('c', 'Geciken eski', due: _plus(-4))),
        s1(task('d', 'Geciken yeni', due: _plus(-1))),
        s1(task('e', 'Bitti', due: _plus(-9), done: true)),
      ]);
      expect([for (final t in r.open) t.id], ['c', 'd', 'b', 'a']);
      expect(r.next!.id, 'c');
      expect([for (final t in r.following) t.id], ['d', 'b']);
      expect(r.total, 5);
    });

    test('eşitlikte başlık, sonra kimlik', () {
      final due = _plus(3);
      final r = tasksOf([
        s1(task('z', 'B', due: due)),
        s1(task('y', 'A', due: due)),
        s1(task('x', 'A', due: due)),
        s1(task('w', 'C')),
        s1(task('v', 'C')),
      ]);
      expect([for (final t in r.open) t.id], ['x', 'y', 'z', 'v', 'w']);
    });

    test('empty ve allDone', () {
      final empty = tasksOf(const []);
      expect((empty.empty, empty.allDone, empty.next), (true, false, null));
      final done = tasksOf([s1(task('a', 'A', done: true))]);
      expect((done.empty, done.allDone), (false, true));
    });

    test('bekleyen görev sayıya ve sıraya katılır', () {
      final r = tasksOf([
        s(task('a', 'Yeni', due: _plus(1)), pending: true),
        s1(task('b', 'Eski', due: _plus(2))),
      ]);
      expect(r.total, 2);
      expect(r.next!.id, 'a');
      expect(r.hasPending, isTrue);
    });
  });

  group('AC-5.3 tarih metinleri', () {
    test('shortDate 182 ve 183 gün sınırı', () {
      expect(shortDate(_plus(182), _today), '11 Temmuz');
      expect(shortDate(_plus(183), _today), '12 Temmuz 2027');
      expect(shortDate(_plus(-182), _today), '12 Temmuz');
      expect(shortDate(_plus(-183), _today), '11 Temmuz 2026');
    });

    test('dueText gün sınırları', () {
      expect(dueText(_plus(-2), _today), '2 gün gecikti · 8 Ocak');
      expect(dueText(_plus(0), _today), 'Bugün · 10 Ocak');
      expect(dueText(_plus(1), _today), 'Yarın · 11 Ocak');
      expect(dueText(_plus(2), _today), '2 gün sonra · 12 Ocak');
      expect(dueText(_plus(13), _today), '13 gün sonra · 23 Ocak');
      expect(dueText(_plus(14), _today), '2 hafta sonra · 24 Ocak');
      expect(dueText(_plus(16), _today), '2 hafta sonra · 26 Ocak');
      expect(dueText(_plus(59), _today), '8 hafta sonra · 10 Mart');
      expect(dueText(_plus(60), _today), '2 ay sonra · 11 Mart');
    });

    test('dueText 364 ve 365 gün sınırı', () {
      expect(dueText(_plus(364), _today), '12 ay sonra · 9 Ocak 2028');
      expect(dueText(_plus(365), _today), '1 yıl sonra · 10 Ocak 2028');
    });
  });

  test('AC-5.3 possessive', () {
    const expected = {
      0: "0'ı",
      1: "1'i",
      2: "2'si",
      3: "3'ü",
      4: "4'ü",
      5: "5'i",
      6: "6'sı",
      7: "7'si",
      8: "8'i",
      9: "9'u",
      10: "10'u",
      20: "20'si",
      26: "26'sı",
      30: "30'u",
      40: "40'ı",
      50: "50'si",
      60: "60'ı",
      70: "70'i",
      80: "80'i",
      90: "90'ı",
      100: "100'ü",
      140: "140'ı",
      200: "200'ü",
      1000: "1000'i",
      2000: "2000'i",
      1000000: "1000000'u",
    };
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(possessive(key), value, reason: '$key');
    }
  });

  group('AC-5.3 coverLightOf', () {
    test('P-5.3 örnekleri', () {
      expect(coverLightOf(''), CoverLight.evening);
      expect(coverLightOf('a'), CoverLight.evening);
      expect(coverLightOf('d1'), CoverLight.morning);
      expect(coverLightOf('c'), CoverLight.night);
    });

    test('aynı kimlikte hep aynı; 300 kimlikte üç ışık da çıkar', () {
      final seen = <CoverLight>{};
      for (var i = 0; i < 300; i++) {
        final id = 'duğun$i';
        expect(coverLightOf(id), coverLightOf(id));
        seen.add(coverLightOf(id));
      }
      expect(seen, CoverLight.values.toSet());
    });
  });
}

/// Onaylı (bekleyen yazması olmayan) değer.
Synced<T> s1<T>(T value) => s(value);
