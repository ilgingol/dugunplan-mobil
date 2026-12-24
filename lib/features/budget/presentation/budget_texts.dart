import '../../../core/model/synced.dart';
import '../../account/presentation/texts.dart';
import '../domain/budget_rules.dart';

/// S08, hedef kutusu ve S09 metinleri (P-6.6–P-6.8).
abstract final class BudgetTexts {
  static const title = 'Bütçe';
  static const loading = 'Bütçe yükleniyor';
  static const pendingLabel = AccountTexts.pending;
  static const archivedNote =
      'Bu düğün arşivlendi. Bütçe yalnız görüntülenebilir.';

  static const emptyTitle = 'Henüz gider yok';
  static const emptyText =
      'Hedefini belirle; harcamaları ekledikçe paranın nereye gittiğini '
      'burada gör.';
  static const emptyArchived = 'Bu düğün için gider kaydedilmedi.';
  static const setTarget = 'Hedef belirle';
  static const changeTarget = 'Hedefi değiştir';
  static const addExpense = 'Gider ekle';

  static const spentHeader = 'Harcanan';
  static const noExpenses = 'Henüz gider yok. İlk giderini ekleyerek başla.';
  static const noExpensesArchived = 'Henüz gider yok.';

  static const categories = 'Kategoriler';
  static const filterHint =
      'Kategoriye dokununca yalnız onun giderleri listelenir.';
  static const total = 'Toplam';
  static const expenses = 'Giderler';
  static String removeFilter(String category) => 'Süzgeci kaldır: $category';
  static String categoryRow(String category, String amount, int percent) =>
      '$category, $amount, yüzde $percent';

  // P-6.7
  static const targetTitle = 'Bütçe hedefi';
  static const targetLabel = 'Hedef tutarı';
  static const targetHelp =
      'Düğün için harcamayı planladığın toplam tutar. İstediğin zaman '
      'değiştirebilirsin.';
  static const cancel = 'Vazgeç';
  static const save = 'Kaydet';
  static const saving = 'Kaydediliyor';

  // P-6.8
  static const newExpense = 'Gider ekle';
  static const editExpense = 'Gideri düzenle';
  static const close = 'Kapat';
  static const category = 'Kategori';
  static const pickCategory = 'Kategori seç.';
  static const amount = 'Tutar';
  static const note = 'Not (isteğe bağlı)';
  static const formHelp =
      'Tutar 0\'dan büyük olmalı; kuruş yazılabilir (1.234,50).';
  static const delete = 'Gideri sil';
  static const deleting = 'Siliniyor';
  static const deleteTitle = 'Gideri sil?';
  static const deleteConfirm = 'Sil';
  static String deleteText(String title, String amount) =>
      '“$title” ($amount) silinecek. Bu işlem geri alınamaz.';
  static const expenseLoading = 'Gider yükleniyor';
  static const expenseName = 'Gider';
}

/// Tutar alanının hata metni (P-6.7).
String moneyErrorText(MoneyError error) => switch (error) {
  MoneyError.empty => 'Tutarı yaz.',
  MoneyError.invalid => 'Tutarı 1.250 veya 1.250,50 biçiminde yaz.',
  MoneyError.zero => 'Tutar 0\'dan büyük olmalı.',
  MoneyError.tooLarge => 'Tutar en fazla 100.000.000 ₺ olabilir.',
};

/// Yazma hatası metni (O-5, P-4.9).
String writeErrorText(Object error) {
  final failure = error is DataException ? error.failure : DataFailure.unknown;
  return switch (failure) {
    DataFailure.network => AccountTexts.network,
    DataFailure.permissionDenied => 'Bu işlem için yetkin yok.',
    DataFailure.unknown => AccountTexts.unknown,
  };
}

/// Okuma hatası metni (O-4); [name] "Bütçe" veya "Gider".
String readErrorText(String name, DataFailure failure) => switch (failure) {
  DataFailure.network =>
    '$name yüklenemedi. Bağlantını kontrol edip tekrar dene.',
  DataFailure.permissionDenied =>
    '$name yüklenemedi. Bu bölümü görme yetkin yok.',
  DataFailure.unknown => '$name yüklenemedi. Bir sorun oluştu.',
};
