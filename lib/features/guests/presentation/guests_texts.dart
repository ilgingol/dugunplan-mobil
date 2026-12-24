/// S10, yanıt penceresi ve S11 metinleri (P-7.6–P-7.8).
abstract final class GuestsTexts {
  static const title = 'Davetliler';
  static const name = 'Davetliler';
  static const loading = 'Davetliler yükleniyor';

  /// Anlamsal etiketin sonuna eklenir (P-7.5, P-7.6).
  static const pendingLabel = 'sunucuya gönderilmeyi bekliyor';
  static const archivedNote =
      'Bu düğün arşivlendi. Davetliler yalnız görüntülenebilir.';

  static const emptyTitle = 'Henüz davetli yok';
  static const emptyText =
      'Davetlilerini ekle; kimin geleceğini, kimden yanıt beklediğini '
      'burada takip et.';
  static const emptyArchived = 'Bu düğün için davetli eklenmedi.';
  static const addGuest = 'Davetli ekle';

  static const total = 'Toplam';
  static const guestsWord = 'davetli';
  static String summaryLabel(int n, int a, int p, int d) =>
      'Toplam $n davetli, $a geliyor, $p bekliyor, $d gelmiyor';
  static const heroAttending = 'geliyor';
  static const heroPending = 'bekliyor';
  static const heroDeclined = 'gelmiyor';

  static const search = 'Ad ara';
  static const clearSearch = 'Aramayı temizle';
  static const all = 'Tümü';
  static String chipLabel(String name, int n) => '$name, $n davetli';

  static const list = 'Davetliler';
  static String people(int n) => '$n kişi';
  static String results(String q, int n) => '“$q” için $n sonuç';
  static const noMatch = 'Aramanla ve süzgeçle eşleşen davetli yok.';
  static String changeStatus(String name, String status) =>
      'Yanıtı değiştir: $name, şu an $status';

  // P-7.7
  static const sheetHint = 'Yanıtı seç; hemen kaydedilir.';
  static const editInfo = 'Bilgileri düzenle';

  // P-7.8
  static const newGuest = 'Yeni davetli';
  static const editGuest = 'Davetliyi düzenle';
  static const close = 'Kapat';
  static const nameField = 'Ad';
  static const phoneField = 'Telefon (isteğe bağlı)';
  static const phoneHint = '05xx xxx xx xx';
  static const side = 'Taraf (isteğe bağlı)';
  static const status = 'Yanıt';
  static const save = 'Kaydet';
  static const saving = 'Kaydediliyor';
  static const saveAndNew = 'Kaydet ve yenisini ekle';
  static const formHelp =
      'Her kişiyi ayrı ekle; aile için her kişi ayrı kayıt olur.';
  static String added(String name) => '“$name” eklendi.';
  static String sameName(String name) =>
      'Listede “$name” adında biri zaten var. Aynı kişi değilse yine de '
      'kaydedebilirsin.';
  static const nameEmpty = 'Adı yaz.';
  static const phoneInvalid = 'Telefonu 10–15 rakamla yaz; başta + olabilir.';
  static const delete = 'Davetliyi sil';
  static const deleting = 'Siliniyor';
  static const deleteTitle = 'Davetliyi sil?';
  static const deleteConfirm = 'Sil';
  static String deleteText(String name) =>
      '“$name” ve yanıtı silinecek. Bu işlem geri alınamaz.';
  static const guestLoading = 'Davetli yükleniyor';
  static const guestName = 'Davetli';
}
