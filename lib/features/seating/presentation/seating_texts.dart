import '../../../core/model/synced.dart';
import '../../budget/presentation/budget_texts.dart';

/// S12, pencereler ve masa formu metinleri (P-8.6–P-8.8).
abstract final class SeatingTexts {
  static const title = 'Masa düzeni';
  static const name = 'Masa düzeni';
  static const loading = 'Masa düzeni yükleniyor';
  static const archivedNote =
      'Bu düğün arşivlendi. Masa düzeni yalnız görüntülenebilir.';

  static const emptyTitle = 'Henüz masa yok';
  static const emptyText =
      'Masaları ekle, “Geliyor” diyen davetlileri boş koltuklara yerleştir.';
  static const emptyArchived = 'Bu düğün için masa eklenmedi.';
  static const addTable = 'Masa ekle';

  // Özet kartı
  static const total = 'Toplam';
  static const seatsWord = 'koltuk';
  static const heroSeated = 'yerleşti';
  static const heroUnseated = 'masasız';
  static const heroFree = 'boş koltuk';
  static String summaryLabel(int seats, int seated, int unseated, int free) =>
      'Toplam $seats koltuk, $seated kişi yerleşti, $unseated kişi masasız, '
      '$free boş koltuk';

  // Görünüm seçici ve şerit
  static const plan = 'Plan';
  static const list = 'Liste';
  static const planView = 'Plan görünümü';
  static const listView = 'Liste görünümü';
  static String unseatedCount(int n) => '$n kişi';
  static const unseatedRest = ' henüz masada değil';
  static String unseatedLine(int n) => '$n kişi henüz masada değil';
  static const place = 'Yerleştir';

  static const full = 'Dolu';
  static String tableLabel(
    String name,
    int occupied,
    int capacity, {
    required bool full,
    required bool pending,
  }) => [
    '$name, $occupied / $capacity kişi',
    if (full) 'dolu',
    if (pending) pendingLabel,
  ].join(', ');
  static const pendingLabel = 'sunucuya gönderilmeyi bekliyor';

  // P-8.7
  static const placeFailed =
      'Yerleştirilemedi. Masa dolmuş veya değişmiş olabilir; listeyi kontrol '
      'edip tekrar dene.';
  static String sheetLine(int occupied, int capacity, String rest) =>
      '$occupied / $capacity kişi · $rest';
  static const editTable = 'Masayı düzenle';
  static String moveGuest(String name) => 'Başka masaya taşı: $name';
  static String unseatGuest(String name) => 'Masadan çıkar: $name';
  static const nobody = 'Bu masada henüz kimse yok.';
  static const addPeople = 'Kişi ekle';
  static const noCandidates = 'Yerleştirilecek kişi yok.';
  static String pickerLine(String table, String free) => '$table · $free';
  static const noCandidatesLong =
      'Yerleştirilecek kişi yok. Davetliler ekranında “Geliyor” seçilen '
      'kişiler burada görünür.';
  static const noMatch = 'Aramanla eşleşen kişi yok.';
  static const batchLimit = 'Bir seferde en çok 5 kişi yerleştirilir.';
  static String selected(int k, int left) =>
      '$k kişi seçildi · $left boş koltuk kalır';
  static String placeCount(int k) => k == 0 ? place : 'Yerleştir ($k)';
  static const placing = 'Yerleştiriliyor';
  static const moveTitle = 'Başka masaya taşı';
  static String moveLine(String guest, String table) => '$guest · şu an $table';
  static const move = 'Taşı';
  static const moving = 'Taşınıyor';
  static const pickTitle = 'Masa seç';
  static const next = 'Devam';
  static const noFreeSeat =
      'Boş koltuk yok. Yeni masa ekle veya bir masanın kişi sayısını artır.';

  // P-8.8
  static const newTable = 'Yeni masa';
  static const close = 'Kapat';
  static const labelField = 'Masa adı';
  static const capacity = 'Kişi sayısı';
  static const peopleWord = 'kişi';
  static const decrease = 'Kişi sayısını azalt';
  static const increase = 'Kişi sayısını artır';
  static String capacityValue(int n) => 'Kişi sayısı, $n kişi';
  static const capacityHelp =
      '1 ile 30 arasında. Oturan kişi sayısının altına inilemez.';
  static const save = 'Kaydet';
  static const saving = 'Kaydediliyor';
  static const labelEmpty = 'Masa adını yaz.';
  static const labelTaken = 'Bu adda bir masa var.';
  static const editFailed =
      'Kaydedilemedi. Masadaki kişi sayısı değişmiş olabilir; tekrar dene.';
  static const delete = 'Masayı sil';
  static const deleting = 'Siliniyor';
  static const deleteTitle = 'Masayı sil?';
  static const deleteConfirm = 'Sil';
  static String deleteText(String name, int seated) => seated == 0
      ? '“$name” silinecek. Bu işlem geri alınamaz.'
      : '“$name” silinecek; oturan $seated kişi masasız kalır. Davetliler '
            'silinmez. Bu işlem geri alınamaz.';
  static const tableLoading = 'Masa yükleniyor';
  static const tableName = 'Masa';

  // Davetlilerle bağlantı
  static const unseatTitle = 'Masadan çıkarılsın mı?';
  static String unseatText(String guest, String? table) => table == null
      ? '“$guest” için ayrılan koltuk boşalacak.'
      : '“$guest” için ayrılan koltuk ($table) boşalacak.';
  static String unseatConfirm(String status) => '$status yap';
  static const tablesMissing =
      'Masa bilgisi yüklenemedi. Biraz sonra tekrar dene.';
  static String deleteSeatedText(String guest, String? table) => table == null
      ? '“$guest” ve yanıtı silinecek; ayrılan koltuk boşalacak. Bu işlem '
            'geri alınamaz.'
      : '“$guest” ve yanıtı silinecek; ayrılan koltuk ($table) boşalacak. '
            'Bu işlem geri alınamaz.';
}

/// Yerleştirme yazmalarının hata metni (P-8.7).
String placeErrorText(Object error) =>
    error is DataException && error.failure == DataFailure.permissionDenied
    ? SeatingTexts.placeFailed
    : writeErrorText(error);

/// Masa düzenleme yazmasının hata metni (P-8.8).
String editErrorText(Object error) =>
    error is DataException && error.failure == DataFailure.permissionDenied
    ? SeatingTexts.editFailed
    : writeErrorText(error);
