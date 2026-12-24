import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/seating/domain/seat_release.dart';
import 'package:dugunplan/features/seating/domain/seating_rules.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:flutter_test/flutter_test.dart';

import '../plan/fakes.dart';

Synced<SeatingTable> masa(
  String id,
  String label, {
  int capacity = 10,
  List<String> guests = const [],
  bool pending = false,
}) => s(
  SeatingTable(
    id: id,
    eventId: 'd1',
    label: label,
    capacity: capacity,
    guestIds: guests,
  ),
  pending: pending,
);

Synced<Guest> kisi(
  String id,
  String name, {
  String? table,
  bool pending = false,
}) => s(
  Guest(id: id, eventId: 'd1', name: name, tableId: table),
  pending: pending,
);

void main() {
  const yes = RsvpStatus.attending;

  group('AC-8.1 compareTableLabels', () {
    List<String> sorted(List<String> labels) =>
        [...labels]..sort(compareTableLabels);

    test('sayılar sayı değeriyle, Türkçe harf sırasıyla', () {
      expect(sorted(['Masa 10', 'Masa 2', 'Masa 1']), [
        'Masa 1',
        'Masa 2',
        'Masa 10',
      ]);
      expect(sorted(['Çocuklar', 'Damat', 'Cemal', 'İş', 'Ilık']), [
        'Cemal',
        'Çocuklar',
        'Damat',
        'Ilık',
        'İş',
      ]);
    });

    test('"02" ile "2", harf ekli sayı, sayı harften önce, kısa önek önce', () {
      expect(sorted(['Masa 2', 'Masa 02']), ['Masa 2', 'Masa 02']);
      expect(sorted(['Masa 2b', 'Masa 10', 'Masa 2a', 'Masa 2']), [
        'Masa 2',
        'Masa 2a',
        'Masa 2b',
        'Masa 10',
      ]);
      expect(sorted(['Aile', '1. masa']), ['1. masa', 'Aile']);
      expect(sorted(['Masa A', 'Masa']), ['Masa', 'Masa A']);
    });

    test('büyük ve küçük harf eşitse kod sırası', () {
      expect(compareTableLabels('aile', 'Aile'), 'aile'.compareTo('Aile'));
    });
  });

  group('AC-8.1 tableNameTaken ve defaultTableLabel', () {
    final tables = [masa('t1', 'Aile'), masa('t2', 'Masa 2')];

    test('büyük ve küçük harf, fazla boşluk, exceptId', () {
      expect(tableNameTaken('AİLE', tables), isTrue);
      expect(tableNameTaken('  masa   2 ', tables), isTrue);
      expect(tableNameTaken('Aile', tables, exceptId: 't1'), isFalse);
      expect(tableNameTaken('Arkadaşlar', tables), isFalse);
      expect(tableNameTaken('  ', tables), isFalse);
    });

    test('boş listede Masa 1; dolu ad atlanır', () {
      expect(defaultTableLabel(const []), 'Masa 1');
      expect(defaultTableLabel([masa('t1', 'Aile')]), 'Masa 2');
      expect(defaultTableLabel(tables), 'Masa 3');
      expect(
        defaultTableLabel([masa('t1', 'Masa 2'), masa('t2', 'masa 3')]),
        'Masa 4',
      );
    });
  });

  group('AC-8.1 tableViewsOf ve isSeated', () {
    test('occupied, free, full, okunmamış kimlik ve sıra', () {
      final views = tableViewsOf(
        [
          masa('t2', 'Masa 10', capacity: 2, guests: ['g2', 'g3']),
          masa('t1', 'Masa 2', capacity: 4, guests: ['g1', 'yok']),
        ],
        [
          kisi('g1', 'Zeynep', table: 't1'),
          kisi('g2', 'Burak', table: 't2'),
          kisi('g3', 'Ali', table: 't2'),
        ],
        [s(rsvp('g1', yes)), s(rsvp('g2', yes)), s(rsvp('g3', yes))],
      );
      expect([for (final v in views) v.table.value.id], ['t1', 't2']);
      final t1 = views.first;
      expect((t1.occupied, t1.free, t1.full), (2, 2, false));
      expect(t1.seated.map((r) => r.guest.value.id), ['g1']);
      final t2 = views.last;
      expect((t2.occupied, t2.free, t2.full), (2, 0, true));
      expect(t2.seated.map((r) => r.guest.value.name), ['Ali', 'Burak']);
    });

    test('sahipsiz tableId masasız sayılır', () {
      final tables = [masa('t1', 'Aile')];
      expect(isSeated(kisi('g', 'A', table: 't1').value, tables), isTrue);
      expect(isSeated(kisi('g', 'A', table: 'yok').value, tables), isFalse);
      expect(isSeated(kisi('g', 'A').value, tables), isFalse);
    });
  });

  group('AC-8.1 unseatedRows ve seatingTotals', () {
    test('yalnız Geliyor; masalılar hariç; sahipsiz ve bekleyen dahil', () {
      final rows = unseatedRows(
        [
          kisi('g1', 'Masalı', table: 't1'),
          kisi('g2', 'Sahipsiz', table: 'yok'),
          kisi('g3', 'Bekleyen', pending: true),
          kisi('g4', 'Bekliyor'),
          kisi('g5', 'Gelmiyor'),
        ],
        [
          s(rsvp('g1', yes)),
          s(rsvp('g2', yes)),
          s(rsvp('g3', yes)),
          s(rsvp('g4', RsvpStatus.pending)),
          s(rsvp('g5', RsvpStatus.declined)),
        ],
        [
          masa('t1', 'Aile', guests: ['g1']),
        ],
      );
      expect(rows.map((r) => r.guest.value.id), ['g3', 'g2']);
    });

    test('yalnız onaylı veri', () {
      final t = seatingTotals(
        [
          masa('t1', 'Aile', capacity: 8, guests: ['g1']),
          masa('t2', 'Yeni', capacity: 6, pending: true),
        ],
        [
          kisi('g1', 'A', table: 't1'),
          kisi('g2', 'B'),
          kisi('g3', 'C', pending: true),
        ],
        [s(rsvp('g1', yes)), s(rsvp('g2', yes)), s(rsvp('g3', yes))],
      );
      expect((t.seats, t.occupied, t.free), (8, 1, 7));
      expect((t.seated, t.unseated), (1, 1));
      expect(t.hasPending, isTrue);
    });
  });

  group('AC-8.1 seatReleaseOf', () {
    final tables = [
      masa('t1', 'Aile', guests: ['g1']),
    ];

    test('masasız null, okunan masa kimlikli, sahipsiz null kimlikli', () {
      expect(seatReleaseOf(kisi('g', 'A').value, tables), isNull);
      expect(
        seatReleaseOf(kisi('g1', 'A', table: 't1').value, tables),
        const SeatRelease('t1'),
      );
      expect(
        seatReleaseOf(kisi('g2', 'B', table: 'yok').value, tables),
        const SeatRelease(null),
      );
    });
  });
}
