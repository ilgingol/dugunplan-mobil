import 'model_exception.dart';

/// Ortak değer kuralları (P-2.5, P-2.11). Flutter ve Firebase kullanmaz.
abstract final class Values {
  /// Tutarlar için üst sınır: 100 milyon TL.
  static const maxKurus = 10000000000;

  static final _dateKey = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final _phone = RegExp(r'^\+?[0-9]{10,15}$');
  static final _whitespace = RegExp(r'\s');
  static final _listingId = RegExp(r'^[A-Za-z0-9]+$');
  static final _organizerCode = RegExp(
    r'^[23456789ABCDEFGHJKMNPQRSTUVWXYZ]{8}$',
  );

  /// YYYY-MM-DD biçiminde ve takvimde gerçek bir gün.
  static String dateKey(String collection, String field, String value) {
    final match = _dateKey.firstMatch(value);
    if (match != null) {
      final year = int.parse(match[1]!);
      final month = int.parse(match[2]!);
      final day = int.parse(match[3]!);
      final date = DateTime.utc(year, month, day);
      if (date.year == year && date.month == month && date.day == day) {
        return value;
      }
    }
    throw ModelException(collection, field, 'geçersiz gün: $value');
  }

  /// Pozitif tam sayı kuruş, en çok [maxKurus].
  static int kurus(String collection, String field, int value) {
    if (value < 1 || value > maxKurus) {
      throw ModelException(collection, field, 'tutar aralık dışında: $value');
    }
    return value;
  }

  /// Baştaki ve sondaki boşluk kırpılır, sonra uzunluk denetlenir.
  static String text(
    String collection,
    String field,
    String value, {
    required int min,
    required int max,
  }) {
    final trimmed = value.trim();
    if (trimmed.length < min || trimmed.length > max) {
      throw ModelException(collection, field, 'uzunluk $min–$max olmalı');
    }
    return trimmed;
  }

  /// Boşluklar silinir; isteğe bağlı + ile başlayan 10–15 rakam.
  static String phone(String collection, String field, String value) {
    final compact = value.replaceAll(_whitespace, '');
    if (!_phone.hasMatch(compact)) {
      throw ModelException(collection, field, 'geçersiz telefon');
    }
    return compact;
  }

  /// Firestore belge kimliği kuralları: 1–128 karakter, / içermez,
  /// . veya .. olamaz, __ ile başlayıp bitemez.
  static String id(String collection, String field, String value) {
    final valid =
        value.isNotEmpty &&
        value.length <= 128 &&
        !value.contains('/') &&
        value != '.' &&
        value != '..' &&
        !(value.startsWith('__') && value.endsWith('__'));
    if (!valid) {
      throw ModelException(collection, field, 'geçersiz kimlik');
    }
    return value;
  }

  /// İlan kimliği (P-2.17): [id] kuralları ve yalnız harf ve rakam.
  /// slotId = itemType_itemId_dateKey bu sayede tek biçimde ayrılır.
  static String listingId(String collection, String field, String value) {
    final checked = id(collection, field, value);
    if (!_listingId.hasMatch(checked)) {
      throw ModelException(
        collection,
        field,
        'ilan kimliği yalnız harf ve rakam olmalı',
      );
    }
    return checked;
  }

  /// Organizatör kodu (P-4.2): 0, 1, I, L ve O içermeyen alfabeden 8 karakter.
  static String organizerCode(String collection, String field, String value) {
    if (!_organizerCode.hasMatch(value)) {
      throw ModelException(collection, field, 'geçersiz organizatör kodu');
    }
    return value;
  }

  static int integer(
    String collection,
    String field,
    int value, {
    required int min,
    required int max,
  }) {
    if (value < min || value > max) {
      throw ModelException(collection, field, 'değer $min–$max olmalı');
    }
    return value;
  }
}

/// İki listeyi sırasıyla karşılaştırır.
bool sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
