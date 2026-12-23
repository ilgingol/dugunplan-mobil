import '../../../core/model/synced.dart';
import '../../account/presentation/texts.dart';
import 'plan_links.dart';

/// S07 Plan özetinin metinleri (P-5.8, P-5.9).
abstract final class PlanTexts {
  static const title = 'Plan özeti';
  static const loading = 'Plan yükleniyor';
  static const settings = 'Düğün ayarları';
  static const archivedNote =
      'Bu düğün arşivlendi. Plan yalnız görüntülenebilir.';
  static const organizerNote = 'Düğün bilgilerini yalnız çift değiştirebilir.';
  static const soon = 'Yakında';
  static const retry = 'Tekrar dene';
  static const pendingLabel = AccountTexts.pending;

  // Sıradaki iş
  static const noTasks = 'Henüz görev yok. İlk görevini ekleyerek başla.';
  static const noTasksArchived = 'Henüz görev yok.';
  static const addTask = 'Görev ekle';
  static const allDone = 'Bütün görevler tamamlandı.';
  static String allDoneCount(int total) =>
      total == 1 ? '1 görev bitti.' : '$total görevin hepsi bitti.';

  // Bütçe
  static const noTarget = 'Bütçe hedefi belirlenmedi.';
  static const setTarget = 'Hedef belirle';
  static const spent = 'harcandı';
  static const noRatio = 'Hedef belirlenmediği için oran gösterilmez.';
  static String percentSpent(int percent) => '%$percent harcandı';
  static String left(String amount) => '$amount kaldı';
  static String over(String amount) => 'Bütçe $amount aşıldı';
  static String percent(int percent) => '%$percent';

  // Katılım
  static const noGuests = 'Henüz davetli yok.';
  static const addGuest = 'Davetli ekle';
  static const guestsUnit = 'davetli';
  static String attending(int n) => '$n geliyor';
  static String pending(int n) => '$n bekliyor';
  static String declined(int n) => '$n gelmiyor';

  // Masa düzeni
  static const noTables = 'Henüz masa yok';
  static const noAttending = 'Henüz gelecek kişi yok';
  static String noneSeated(int attending) =>
      '$attending kişiden henüz kimse masaya yerleşmedi';
  static String allSeated(int attending) =>
      '$attending kişinin hepsi masaya yerleşti';
  static String someSeated(int attending, String seated) =>
      '$attending kişiden $seated masaya yerleşti';

  /// Kart başlıkları.
  static String cardTitle(PlanSection s) => switch (s) {
    PlanSection.tasks => 'Sıradaki iş',
    PlanSection.budget => 'Bütçe',
    PlanSection.guests => 'Katılım',
    PlanSection.tables => 'Masa düzeni',
  };

  /// Yükleniyor ve hata metinlerindeki bölüm adları.
  static String sectionName(PlanSection s) => switch (s) {
    PlanSection.tasks => 'Görevler',
    PlanSection.budget => 'Bütçe',
    PlanSection.guests => 'Katılım',
    PlanSection.tables => 'Masa düzeni',
  };

  /// "Yakında" kartının metni; Masa düzeninde metin yoktur.
  static String? soonText(PlanSection s) => switch (s) {
    PlanSection.tasks => 'Görev listesi yakında eklenecek.',
    PlanSection.budget => 'Bütçe takibi yakında eklenecek.',
    PlanSection.guests => 'Davetli listesi yakında eklenecek.',
    PlanSection.tables => null,
  };

  static String sectionLoading(PlanSection s) => '${sectionName(s)} yükleniyor';

  static String sectionError(PlanSection s, DataFailure failure) {
    final name = sectionName(s);
    return switch (failure) {
      DataFailure.network =>
        '$name yüklenemedi. Bağlantını kontrol edip tekrar dene.',
      DataFailure.permissionDenied =>
        '$name yüklenemedi. Bu bölümü görme yetkin yok.',
      DataFailure.unknown => '$name yüklenemedi. Bir sorun oluştu.',
    };
  }
}
