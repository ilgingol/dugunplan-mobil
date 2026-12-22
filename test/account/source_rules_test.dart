import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dart(String root) =>
    Directory(root)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

void main() {
  test(
    'AC-3.4 presentation ve domain katmanında Firebase içe aktarması yok',
    () {
      final offenders = <String>[];
      for (final file in _dart('lib/features')) {
        final path = file.path.replaceAll(r'\', '/');
        if (!path.contains('/presentation/') && !path.contains('/domain/')) {
          continue;
        }
        final text = file.readAsStringSync();
        if (text.contains("import 'package:firebase_") ||
            text.contains("import 'package:cloud_firestore")) {
          offenders.add(path);
        }
      }
      expect(offenders, isEmpty);
    },
  );

  test('AC-3.4 günlüğe e-posta, şifre, uid veya jeton yazılmaz', () {
    final call = RegExp(r'\b(?:print|debugPrint|log)\(([^;]*)\);');
    final secret = RegExp(
      r'\b(email|password|uid|token)\b',
      caseSensitive: false,
    );
    final offenders = <String>[];
    for (final file in _dart('lib')) {
      for (final match in call.allMatches(file.readAsStringSync())) {
        if (secret.hasMatch(match.group(1)!)) {
          offenders.add('${file.path}: ${match.group(0)}');
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
