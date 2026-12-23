import '../../account/presentation/texts.dart';
import '../domain/event_repository.dart';

/// Düğün ekranlarının metinleri (P-4.7–P-4.11).
abstract final class EventTexts {
  static const myEvents = 'Düğünlerim';
  static const organizerPanel = 'Organizatör paneli';
  static const newEvent = 'Yeni düğün';
  static const settings = 'Düğün ayarları';
  static const info = 'Düğün bilgileri';
  static const createEvent = 'Düğün oluştur';
  static const emptyTitle = 'İlk düğününü oluştur';
  static const emptyText = 'Başlığı, tarihi ve şehri girerek planlamaya başla.';
  static const loading = 'Düğünler yükleniyor';
  static const listError = 'Düğünler yüklenemedi.';
  static const eventError = 'Düğün yüklenemedi.';
  static const retry = 'Tekrar dene';
  static const daysLeft = 'gün kaldı';
  static const days = 'gün';
  static const today = 'Bugün';
  static const past = 'Geçti';
  static const preview = 'Önizleme';
  static const titlePlaceholder = 'Düğününün adı';
  static const dateCityPlaceholder = 'Tarih ve şehir';
  static const titleLabel = 'Başlık';
  static const dateLabel = 'Tarih';
  static const cityLabel = 'Şehir';
  static const pickDay = 'Gün seç';
  static const lockNote = 'Düğün tarihi oluşturduktan sonra değiştirilemez.';
  static const create = 'Düğünü oluştur';
  static const creating = 'Oluşturuluyor';
  static const save = 'Kaydet';
  static const saving = 'Kaydediliyor';
  static const saved = 'Değişiklikler kaydedildi.';
  static const locked = 'değiştirilemez';
  static const organizer = 'Organizatör';
  static const codeLabel = 'Organizatör kodu';
  static const codeHint = 'Örnek: 7K3Q-9XMP';
  static const codeHelper =
      '8 karakterlik kodu organizatörün kendi panelinden sana gönderir.';
  static const checkingCode = 'Kod kontrol ediliyor';
  static const badCode =
      'Bu kod etkin bir organizatöre ait değil. Kodu kontrol et.';
  static const addOrganizer = 'Organizatör olarak ekle';
  static const adding = 'Ekleniyor';
  static const added = 'Organizatör eklendi.';
  static const thisOrganizer = 'Bu düğünün organizatörü';
  static const removeOrganizer = 'Organizatörü kaldır';
  static const removing = 'Kaldırılıyor';
  static const removed = 'Organizatör kaldırıldı.';
  static const archive = 'Düğünü arşivle';
  static const archiveTitle = 'Düğünü arşivle?';
  static const archiveText =
      'Arşivlenen düğün listende kalır, ama bilgileri değiştirilemez ve planlama yapılamaz.';
  static const cancel = 'Vazgeç';
  static const archiveConfirm = 'Arşivle';
  static const emptyOrganizerTitle = 'Henüz sana atanmış düğün yok';
  static const emptyOrganizerText =
      'Kodunu çiftle paylaş; seni eklediklerinde düğün burada görünür.';
  static const yourCode = 'Organizatör kodun';
  static const codeExplain =
      'Çift bu kodu yazınca adını görür ve seni düğününe ekleyebilir.';
  static const copy = 'Kopyala';
  static const copied = 'Kopyalandı';
  static const share = 'Paylaş';
  static const newCode = 'Yeni kod al';
  static const preparingCode = 'Kod hazırlanıyor';
  static const codeFailed = 'Kod alınamadı.';
  static const newCodeTitle = 'Yeni kod alınsın mı?';
  static const newCodeText =
      'Eski kod artık çalışmaz. Seni daha önce ekleyen çiftlerin düğünleri listende kalır.';
  static const preparing = 'Hazırlanıyor';
  static const archivedNote = 'Bu düğün arşivlendi. Bilgileri değiştirilemez.';
  static const infoNote =
      'Düğün bilgilerini yalnız çift değiştirebilir. Planlama ekranları sonraki aşamalarda eklenecek.';
  static const profile = 'Profil';

  static String archived(int n) => 'Arşivlenen düğünler ($n)';
  static String organizerLabel(String name) => 'Organizatör: $name';
  static String hello(String name) => 'Merhaba, $name';
  static String assigned(int n) => '$n düğün sana atandı.';
  static String nearest(int days) =>
      days == 0 ? 'En yakını bugün.' : 'En yakını $days gün sonra.';
}

/// P-4.9 hata metinleri.
String eventMessage(EventFailure failure) => switch (failure) {
  EventFailure.network => AccountTexts.network,
  EventFailure.permissionDenied => 'Bu işlem için yetkin yok.',
  EventFailure.unknown => AccountTexts.unknown,
};

EventFailure failureOf(Object error) =>
    error is EventException ? error.failure : EventFailure.unknown;
