import 'model_exception.dart';
import 'values.dart';

/// Firestore Map verisini tür ve kurallarla okur (P-2.5).
///
/// Zorunlu alan yoksa, tür yanlışsa veya izin verilmeyen alan varsa
/// [ModelException] fırlatır. İsteğe bağlı alan yok veya null olabilir.
class MapReader {
  MapReader(this.collection, this.data, Set<String> allowed) {
    for (final key in data.keys) {
      if (!allowed.contains(key)) {
        throw ModelException(collection, key, 'beklenmeyen alan');
      }
    }
  }

  final String collection;
  final Map<String, Object?> data;

  ModelException error(String field, String reason) =>
      ModelException(collection, field, reason);

  T _required<T extends Object>(String field) {
    final value = data[field];
    if (value == null) throw error(field, 'zorunlu alan eksik');
    if (value is! T) throw error(field, 'beklenen tür $T');
    return value;
  }

  T? _optional<T extends Object>(String field) {
    final value = data[field];
    if (value == null) return null;
    if (value is! T) throw error(field, 'beklenen tür $T');
    return value;
  }

  /// Belge kimliğini denetler.
  String documentId(String value) => Values.id(collection, 'id', value);

  /// İlan belgesinin kimliğini denetler (P-2.17).
  String listingDocumentId(String value) =>
      Values.listingId(collection, 'id', value);

  String listingId(String field) =>
      Values.listingId(collection, field, _required<String>(field));

  String id(String field) =>
      Values.id(collection, field, _required<String>(field));

  String? optionalId(String field) {
    final value = _optional<String>(field);
    return value == null ? null : Values.id(collection, field, value);
  }

  String text(String field, {required int min, required int max}) =>
      Values.text(
        collection,
        field,
        _required<String>(field),
        min: min,
        max: max,
      );

  String? optionalText(String field, {required int min, required int max}) {
    final value = _optional<String>(field);
    return value == null
        ? null
        : Values.text(collection, field, value, min: min, max: max);
  }

  bool boolean(String field) => _required<bool>(field);

  int integer(String field, {required int min, required int max}) =>
      Values.integer(
        collection,
        field,
        _required<int>(field),
        min: min,
        max: max,
      );

  int kurus(String field) =>
      Values.kurus(collection, field, _required<int>(field));

  int? optionalKurus(String field) {
    final value = _optional<int>(field);
    return value == null ? null : Values.kurus(collection, field, value);
  }

  String dateKey(String field) =>
      Values.dateKey(collection, field, _required<String>(field));

  String? optionalDateKey(String field) {
    final value = _optional<String>(field);
    return value == null ? null : Values.dateKey(collection, field, value);
  }

  String? optionalPhone(String field) {
    final value = _optional<String>(field);
    return value == null ? null : Values.phone(collection, field, value);
  }

  T choice<T extends Enum>(String field, List<T> values) =>
      _choice(field, _required<String>(field), values);

  T? optionalChoice<T extends Enum>(String field, List<T> values) {
    final value = _optional<String>(field);
    return value == null ? null : _choice(field, value, values);
  }

  T _choice<T extends Enum>(String field, String raw, List<T> values) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
    throw error(field, 'bilinmeyen değer: $raw');
  }

  /// Tekrarsız kimlik listesi.
  List<String> idList(String field) {
    final raw = _required<List<Object?>>(field);
    final ids = <String>[];
    for (final item in raw) {
      if (item is! String) throw error(field, 'liste öğesi metin olmalı');
      ids.add(Values.id(collection, field, item));
    }
    if (ids.toSet().length != ids.length) {
      throw error(field, 'tekrarlanan öğe');
    }
    return List.unmodifiable(ids);
  }
}
