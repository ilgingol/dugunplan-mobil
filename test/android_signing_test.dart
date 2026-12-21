import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AC-2.13 hata ayıklama imzası projedeki anahtardan okunur', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('rootProject.file("keystore/debug.properties")'));
    expect(gradle, contains('getByName("debug")'));
    expect(gradle, contains('if (debugKeyFile.isFile)'));
    for (final key in [
      'storeFile',
      'storePassword',
      'keyAlias',
      'keyPassword',
    ]) {
      expect(gradle, contains('key.getProperty("$key")'));
    }
  });

  test('AC-2.13 anahtar klasörü Git dışında tutulur', () {
    final ignored = File('.gitignore').readAsLinesSync();
    expect(ignored, contains('android/keystore/'));
    expect(ignored, contains('**/*.jks'));
  });
}
