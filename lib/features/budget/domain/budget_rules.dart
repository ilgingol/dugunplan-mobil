import '../../../core/model/enums.dart';
import '../../../core/model/money.dart';
import '../../../core/model/synced.dart';
import 'expense.dart';

/// Tutar girişinin hatası (P-6.1).
enum MoneyError { empty, invalid, zero, tooLarge }

/// parseMoney sonucu: geçerliyse kurus, değilse error dolu.
class MoneyInput {
  const MoneyInput.ok(int this.kurus) : error = null;

  const MoneyInput.failed(MoneyError this.error) : kurus = null;

  final int? kurus;
  final MoneyError? error;
}

/// Bir tutarın üst sınırı: 100.000.000 ₺ (docs/04).
const maxKurus = 10000000000;

final _moneyPattern = RegExp(r'^(\d{1,3}(\.\d{3})+|\d+)(,(\d{1,2}))?$');
final _spaces = RegExp(r'\s');

/// "28.000", "1.234,50" veya "1250" biçimindeki girişi kuruşa çevirir.
MoneyInput parseMoney(String input) {
  final text = input.trim().replaceAll(_spaces, '').replaceAll('\u00A0', '');
  if (text.isEmpty) return const MoneyInput.failed(MoneyError.empty);
  final match = _moneyPattern.firstMatch(text);
  if (match == null) return const MoneyInput.failed(MoneyError.invalid);
  final whole = match.group(1)!.replaceAll('.', '');
  if (whole.length > 9) return const MoneyInput.failed(MoneyError.tooLarge);
  final fraction = match.group(4);
  final cents = fraction == null
      ? 0
      : int.parse(fraction.length == 1 ? '${fraction}0' : fraction);
  final kurus = int.parse(whole) * 100 + cents;
  if (kurus == 0) return const MoneyInput.failed(MoneyError.zero);
  if (kurus > maxKurus) return const MoneyInput.failed(MoneyError.tooLarge);
  return MoneyInput.ok(kurus);
}

/// Düzenlemede alanın ilk değeri: formatMoney'in "₺" olmadan hâli.
String moneyInput(int kurus) {
  final text = formatMoney(kurus);
  return text.substring(0, text.length - 2);
}

/// Kategori adları; ekrandaki sıra ServiceCategory sırasıdır.
String categoryLabel(ServiceCategory category) => switch (category) {
  ServiceCategory.venue => 'Mekân',
  ServiceCategory.catering => 'Yemek',
  ServiceCategory.photo => 'Fotoğraf',
  ServiceCategory.music => 'Müzik',
  ServiceCategory.attire => 'Kıyafet',
  ServiceCategory.flowers => 'Çiçek',
  ServiceCategory.invitation => 'Davetiye',
  ServiceCategory.other => 'Diğer',
};

/// Giderin listede görünen adı: not varsa not, yoksa kategori adı.
String expenseTitle(Expense expense) =>
    expense.note ?? categoryLabel(expense.category);

/// Bir kategorinin harcamadaki payı.
class CategoryShare {
  const CategoryShare({
    required this.category,
    required this.kurus,
    required this.percent,
  });

  final ServiceCategory category;
  final int kurus;
  final int percent;

  @override
  bool operator ==(Object other) =>
      other is CategoryShare &&
      other.category == category &&
      other.kurus == kurus &&
      other.percent == percent;

  @override
  int get hashCode => Object.hash(category, kurus, percent);

  @override
  String toString() => 'CategoryShare(${category.name}, $kurus, %$percent)';
}

/// Onaylanmış giderlerin kategori dağılımı; en büyük tutar önce.
List<CategoryShare> categoryBreakdownOf(List<Synced<Expense>> expenses) {
  final sums = <ServiceCategory, int>{};
  var total = 0;
  for (final e in expenses) {
    if (e.hasPendingWrites) continue;
    sums.update(
      e.value.category,
      (v) => v + e.value.amountKurus,
      ifAbsent: () => e.value.amountKurus,
    );
    total += e.value.amountKurus;
  }
  final entries = sums.entries.where((e) => e.value > 0).toList()
    ..sort((a, b) {
      final byAmount = b.value.compareTo(a.value);
      return byAmount != 0 ? byAmount : a.key.index.compareTo(b.key.index);
    });
  return [
    for (final e in entries)
      CategoryShare(
        category: e.key,
        kurus: e.value,
        percent: e.value * 100 ~/ total,
      ),
  ];
}

/// Bütün giderler (bekleyenler dahil): tutar azalan, sonra başlık ve kimlik.
List<Synced<Expense>> sortedExpenses(List<Synced<Expense>> expenses) =>
    [...expenses]..sort((a, b) {
      final byAmount = b.value.amountKurus.compareTo(a.value.amountKurus);
      if (byAmount != 0) return byAmount;
      final byTitle = expenseTitle(a.value).compareTo(expenseTitle(b.value));
      if (byTitle != 0) return byTitle;
      return a.value.id.compareTo(b.value.id);
    });
