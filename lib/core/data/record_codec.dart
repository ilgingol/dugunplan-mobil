// P-2.2 — İzlenebilirlik eşleştirmesi (20.12.2026).
typedef Fields = Map<String, Object?>;

abstract interface class RecordCodec<T> {
  String get collection;
  T decode(String id, Fields map);
  Fields encode(T model);
}

class RecordReader {
  final Fields fields;
  RecordReader(String id, this.fields, Set<String> keys) {
    // P-2.4
    if (id.trim().isEmpty ||
        id.contains('/') ||
        fields.length != keys.length ||
        !keys.containsAll(fields.keys)) {
      throw const FormatException('Geçersiz belge kimliği veya alan kümesi');
    }
  }

  Never invalid(String key) => throw FormatException('Geçersiz alan: $key');
  String text(String key, {int max = 120, Set<String>? values}) {
    final v = fields[key];
    if (v is! String ||
        v.trim().isEmpty ||
        v.runes.length > max ||
        (values != null && !values.contains(v))) {
      invalid(key);
    }
    if ((key.endsWith('Id') || key.endsWith('Uid')) && v.contains('/')) {
      invalid(key);
    }
    return v;
  }

  bool flag(String key) =>
      fields[key] is bool ? fields[key] as bool : invalid(key);
  int number(String key, int min, int max) {
    final v = fields[key];
    if (v is! int || v < min || v > max) invalid(key);
    return v;
  }

  DateTime instant(String key) {
    final v = fields[key];
    if (v is! DateTime) invalid(key);
    return v.toUtc();
  }

  String day(String key) {
    final v = text(key);
    final date = DateTime.tryParse('${v}T00:00:00Z');
    if (date == null || date.toIso8601String().split('T').first != v) {
      invalid(key);
    }
    return v;
  }

  List<String> seats(String key) {
    final v = fields[key];
    if (v is! List ||
        v.length > number('capacity', 1, 12) ||
        v.toSet().length != v.length ||
        v.any(
          (id) =>
              id is! String ||
              id.trim().isEmpty ||
              id.contains('/') ||
              id.length > 120,
        )) {
      invalid(key);
    }
    return List<String>.unmodifiable(v);
  }
}
