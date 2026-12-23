/// Düğün modülünün saf Dart kuralları (P-4.4). Flutter ve Firebase kullanmaz.
library;

import 'dart:math';

import 'wedding_event.dart';

/// Türkiye'nin bugünü: UTC+3 (yaz saati uygulanmaz), DateTime.utc olarak.
DateTime turkeyToday(DateTime now) {
  final local = now.toUtc().add(const Duration(hours: 3));
  return DateTime.utc(local.year, local.month, local.day);
}

String _two(int value) => value.toString().padLeft(2, '0');

/// "YYYY-MM-DD"; saat dilimi dönüşümü yapılmaz.
String dateKeyOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

DateTime _parse(String dateKey) {
  final parts = dateKey.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// İki takvim günü arasındaki fark; geçmiş gün için negatif.
int daysUntil(String dateKey, DateTime today) {
  final day = _parse(dateKey);
  final base = DateTime.utc(today.year, today.month, today.day);
  return day.difference(base).inDays;
}

enum Season { spring, summer, autumn, winter }

Season seasonOf(String dateKey) => switch (_parse(dateKey).month) {
  3 || 4 || 5 => Season.spring,
  6 || 7 || 8 => Season.summer,
  9 || 10 || 11 => Season.autumn,
  _ => Season.winter,
};

/// Kapak ışığı (P-5.7): sabah, akşamüstü (P04) ve gece.
enum CoverLight { morning, evening, night }

/// Düğün kimliğinden kapak ışığı (P-5.3): UTF-16 kod birimleri üzerinde
/// 32 bit FNV-1a, sonucun 3'e bölümünden kalan. String.hashCode
/// çalıştırmalar arasında aynı kalmayabileceği için kullanılmaz.
CoverLight coverLightOf(String eventId) {
  var h = 0x811C9DC5;
  for (final unit in eventId.codeUnits) {
    h ^= unit;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return const [CoverLight.morning, CoverLight.evening, CoverLight.night][h %
      3];
}

const monthNames = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

const dayNames = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

/// "12 Haziran 2027".
String formatDate(String dateKey) {
  final d = _parse(dateKey);
  return '${d.day} ${monthNames[d.month - 1]} ${d.year}';
}

/// "12 Haziran 2027, Cumartesi".
String formatLongDate(String dateKey) =>
    '${formatDate(dateKey)}, ${dayNames[_parse(dateKey).weekday - 1]}';

/// Önce gün, sonra başlık, sonra kimlik (Türkçe harf sıralaması yok).
int compareEvents(WeddingEvent a, WeddingEvent b) {
  final byDate = a.dateKey.compareTo(b.dateKey);
  if (byDate != 0) return byDate;
  final byTitle = a.title.compareTo(b.title);
  if (byTitle != 0) return byTitle;
  return a.id.compareTo(b.id);
}

/// Etkin düğünleri öne çıkan ve diğerleri olarak ayırır.
///
/// featured: kalan günü 0 veya daha fazla olanların ilki. others: kalan
/// gelecek ve bugünkü düğünler sırayla, ardından geçmişler en yeniden eskiye.
(WeddingEvent?, List<WeddingEvent>) splitActive(
  List<WeddingEvent> events,
  DateTime today,
) {
  final upcoming =
      events.where((e) => daysUntil(e.dateKey, today) >= 0).toList()
        ..sort(compareEvents);
  final past = events.where((e) => daysUntil(e.dateKey, today) < 0).toList()
    ..sort((a, b) => compareEvents(b, a));
  if (upcoming.isEmpty) return (null, past);
  return (upcoming.first, [...upcoming.skip(1), ...past]);
}

/// Arşivlenen düğünler: en yeni gün önce.
List<WeddingEvent> sortArchived(List<WeddingEvent> events) =>
    [...events]..sort((a, b) => compareEvents(b, a));

String? titleError(String value) {
  final length = value.trim().length;
  return length >= 2 && length <= 80
      ? null
      : 'Başlık 2 ile 80 karakter arasında olmalı.';
}

String? cityError(String value) {
  final length = value.trim().length;
  return length >= 2 && length <= 40
      ? null
      : 'Şehir 2 ile 40 karakter arasında olmalı.';
}

String? dateError(String? dateKey, DateTime today) {
  if (dateKey == null) return 'Tarih seç.';
  return daysUntil(dateKey, today) < 0 ? 'Geçmiş bir gün seçilemez.' : null;
}

/// 0, 1, I, L ve O içermeyen 31 karakter.
const organizerCodeAlphabet = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';

String generateOrganizerCode(Random random) => String.fromCharCodes(
  List.generate(
    8,
    (_) => organizerCodeAlphabet.codeUnitAt(
      random.nextInt(organizerCodeAlphabet.length),
    ),
  ),
);

final _separators = RegExp(r'[\s-]');
final _lowerAscii = RegExp('[a-z]');

/// Boşluk ve tireler silinir, a–z büyütülür; geçerli 8 karakter değilse null.
String? normalizeOrganizerCode(String input) {
  final compact = input
      .replaceAll(_separators, '')
      .replaceAllMapped(_lowerAscii, (m) => m.group(0)!.toUpperCase());
  if (compact.length != 8) return null;
  for (final unit in compact.split('')) {
    if (!organizerCodeAlphabet.contains(unit)) return null;
  }
  return compact;
}

/// "7K3Q9XMP" → "7K3Q-9XMP".
String formatOrganizerCode(String code) =>
    '${code.substring(0, 4)}-${code.substring(4)}';

String organizerShareText(String code) =>
    'DüğünPlan organizatör kodum: ${formatOrganizerCode(code)}';

/// Kırpılmış adın ilk boşluğa kadarki kısmı.
String firstName(String displayName) {
  final trimmed = displayName.trim();
  final space = trimmed.indexOf(RegExp(r'\s'));
  return space < 0 ? trimmed : trimmed.substring(0, space);
}
