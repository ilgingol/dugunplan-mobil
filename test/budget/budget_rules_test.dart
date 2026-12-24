import 'package:dugunplan/core/model/enums.dart';
import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/budget/domain/budget_rules.dart';
import 'package:dugunplan/features/budget/domain/expense.dart';
import 'package:flutter_test/flutter_test.dart';

import '../plan/fakes.dart';

Expense ex(
  String id,
  int lira, {
  ServiceCategory category = ServiceCategory.venue,
  String? note,
}) => Expense(
  id: id,
  eventId: 'd1',
  category: category,
  amountKurus: lira * 100,
  note: note,
);

void main() {
  group('AC-6.1 parseMoney', () {
    void ok(String input, int kurus) {
      final r = parseMoney(input);
      expect(r.error, isNull, reason: input);
      expect(r.kurus, kurus, reason: input);
    }

    void bad(String input, MoneyError error) {
      final r = parseMoney(input);
      expect(r.kurus, isNull, reason: input);
      expect(r.error, error, reason: input);
    }

    test('P-6.1 örnekleri', () {
      ok('28.000', 2800000);
      ok('1.234,50', 123450);
      ok('1250', 125000);
      ok('0,5', 50);
      ok('0,05', 5);
      ok('100.000.000', 10000000000);
      bad('100.000.000,01', MoneyError.tooLarge);
      bad('1000000000', MoneyError.tooLarge);
      bad('1.25', MoneyError.invalid);
      bad('12,345', MoneyError.invalid);
      bad('-5', MoneyError.invalid);
    });

    test('boşluklar kırpılır ve silinir; U+00A0 dahil', () {
      ok('  28.000  ', 2800000);
      ok('28 000', 2800000);
      ok('1.234,50\u00A0', 123450);
      ok('\u00A01\u00A0250', 125000);
    });

    test('boş, sıfır ve biçimsiz girişler', () {
      bad('', MoneyError.empty);
      bad('   ', MoneyError.empty);
      bad('0', MoneyError.zero);
      bad('0,00', MoneyError.zero);
      bad(',5', MoneyError.invalid);
      bad('1.', MoneyError.invalid);
      bad('12.34', MoneyError.invalid);
      bad('1,2,3', MoneyError.invalid);
      bad('abc', MoneyError.invalid);
      bad('1.2345', MoneyError.invalid);
    });

    test('40 rakamlı giriş taşmadan tooLarge verir', () {
      bad('1' * 40, MoneyError.tooLarge);
      bad('${'9' * 39},99', MoneyError.tooLarge);
    });
  });

  test('moneyInput formatMoney\'in ₺ olmadan hâlidir', () {
    expect(moneyInput(2800000), '28.000');
    expect(moneyInput(123450), '1.234,50');
    expect(moneyInput(50), '0,50');
    expect(moneyInput(10000000000), '100.000.000');
    for (final k in [2800000, 123450, 50, 10000000000, 7]) {
      expect(parseMoney(moneyInput(k)).kurus, k);
    }
  });

  test('categoryLabel ve sıra', () {
    expect(ServiceCategory.values.map(categoryLabel).toList(), [
      'Mekân',
      'Yemek',
      'Fotoğraf',
      'Müzik',
      'Kıyafet',
      'Çiçek',
      'Davetiye',
      'Diğer',
    ]);
  });

  test('expenseTitle: not varsa not, yoksa kategori adı', () {
    expect(expenseTitle(ex('a', 1, note: 'Kına gecesi')), 'Kına gecesi');
    expect(expenseTitle(ex('a', 1, category: ServiceCategory.music)), 'Müzik');
  });

  group('categoryBreakdownOf', () {
    test('P-6.1 örneği: yüzdeler aşağı yuvarlanır', () {
      final items = [
        s(ex('1', 60000)),
        s(ex('2', 45000, category: ServiceCategory.catering)),
        s(ex('3', 32000, category: ServiceCategory.photo)),
        s(ex('4', 28000, category: ServiceCategory.music)),
        s(ex('5', 12000, category: ServiceCategory.attire)),
        s(ex('6', 4500, category: ServiceCategory.flowers)),
        s(ex('7', 4500, category: ServiceCategory.invitation)),
      ];
      final k = categoryBreakdownOf(items);
      expect(k.map((c) => c.percent).toList(), [32, 24, 17, 15, 6, 2, 2]);
      expect(k.first.kurus, 6000000);
      expect(k.map((c) => c.category).toList(), [
        ServiceCategory.venue,
        ServiceCategory.catering,
        ServiceCategory.photo,
        ServiceCategory.music,
        ServiceCategory.attire,
        ServiceCategory.flowers,
        ServiceCategory.invitation,
      ]);
    });

    test('aynı kategorinin giderleri toplanır', () {
      final k = categoryBreakdownOf([
        s(ex('1', 100)),
        s(ex('2', 300)),
        s(ex('3', 100, category: ServiceCategory.other)),
      ]);
      expect(k, const [
        CategoryShare(
          category: ServiceCategory.venue,
          kurus: 40000,
          percent: 80,
        ),
        CategoryShare(
          category: ServiceCategory.other,
          kurus: 10000,
          percent: 20,
        ),
      ]);
    });

    test('bekleyen gider katılmaz', () {
      final k = categoryBreakdownOf([
        s(ex('1', 100)),
        s(ex('2', 900, category: ServiceCategory.music), pending: true),
      ]);
      expect(k.length, 1);
      expect(k.single.category, ServiceCategory.venue);
      expect(k.single.percent, 100);
    });

    test('eşitlikte kategori sırası; sıfır kategori yoktur', () {
      final k = categoryBreakdownOf([
        s(ex('1', 50, category: ServiceCategory.other)),
        s(ex('2', 50, category: ServiceCategory.photo)),
        s(ex('3', 50, category: ServiceCategory.catering)),
      ]);
      expect(k.map((c) => c.category).toList(), [
        ServiceCategory.catering,
        ServiceCategory.photo,
        ServiceCategory.other,
      ]);
      expect(categoryBreakdownOf(const []), isEmpty);
      expect(categoryBreakdownOf([s(ex('1', 5), pending: true)]), isEmpty);
    });
  });

  test('sortedExpenses: tutar azalan, sonra başlık, sonra kimlik', () {
    final items = <Synced<Expense>>[
      s(ex('b', 100, note: 'Zeytin')),
      s(ex('a', 100, note: 'Zeytin')),
      s(ex('c', 100, note: 'Armut')),
      s(ex('d', 500), pending: true),
      s(ex('e', 50)),
    ];
    expect(sortedExpenses(items).map((e) => e.value.id).toList(), [
      'd',
      'c',
      'a',
      'b',
      'e',
    ]);
  });
}
