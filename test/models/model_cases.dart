import 'package:dugunplan/core/model/model_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bir modelin ortak test tanımı (P-2.8).
class ModelCase {
  const ModelCase({
    required this.name,
    required this.id,
    required this.valid,
    required this.requiredFields,
    required this.read,
    this.enums = const [],
  });

  final String name;
  final String id;
  final Map<String, Object?> valid;

  /// Zorunlu alanlar. Geri kalan alanlar isteğe bağlıdır.
  final List<String> requiredFields;

  /// fromMap(id, data) çağrısı; sonucu toMap() ile döner.
  final Map<String, Object?> Function(String id, Map<String, Object?> data)
  read;

  /// Enum alanları.
  final List<String> enums;
}

final throwsModel = throwsA(isA<ModelException>());

Map<String, Object?> without(Map<String, Object?> data, String field) =>
    Map.of(data)..remove(field);

Map<String, Object?> withValue(
  Map<String, Object?> data,
  String field,
  Object? value,
) => Map.of(data)..[field] = value;

/// Her modelde aynı kalan AC-2.6 senaryoları.
void runCommonCases(ModelCase c) {
  group('AC-2.6 ${c.name}', () {
    test('gidiş-dönüş aynı Map verir', () {
      expect(c.read(c.id, c.valid), c.valid);
    });

    test('isteğe bağlı alanlar olmadan okunur', () {
      final minimal = {
        for (final field in c.requiredFields) field: c.valid[field],
      };
      expect(c.read(c.id, minimal), minimal);
    });

    for (final field in c.requiredFields) {
      test('$field eksikse reddedilir', () {
        expect(() => c.read(c.id, without(c.valid, field)), throwsModel);
      });
      test('$field null ise reddedilir', () {
        expect(
          () => c.read(c.id, withValue(c.valid, field, null)),
          throwsModel,
        );
      });
    }

    for (final field in c.valid.keys) {
      test('$field yanlış türde reddedilir', () {
        final wrong = c.valid[field] is String ? 42 : 'yanlış';
        expect(
          () => c.read(c.id, withValue(c.valid, field, wrong)),
          throwsModel,
        );
      });
    }

    test('beklenmeyen alan reddedilir', () {
      expect(
        () => c.read(c.id, withValue(c.valid, 'beklenmeyen', true)),
        throwsModel,
      );
    });

    for (final field in c.enums) {
      test('$field bilinmeyen değerle reddedilir', () {
        expect(
          () => c.read(c.id, withValue(c.valid, field, 'bilinmeyen')),
          throwsModel,
        );
      });
    }

    for (final id in ['', 'a/b', '.', '..', '__gizli__', 'x' * 129]) {
      test(
        'geçersiz belge kimliği reddedilir: "${id.length > 10 ? '${id.length} karakter' : id}"',
        () {
          expect(() => c.read(id, c.valid), throwsModel);
        },
      );
    }
  });
}
