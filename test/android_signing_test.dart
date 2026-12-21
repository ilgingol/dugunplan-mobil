import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // P-2.16: Gradle kodu birebir aranmaz. İmzanın asıl kanıtı apksigner
  // parmak izidir; bu test yalnız ayarın kaybolmadığını denetler.
  test('AC-2.13 hata ayıklama imzası projedeki anahtardan okunur', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('keystore/debug.properties'));
    final signing = RegExp(r'signingConfigs\s*\{[^}]*getByName\("debug"\)')
        .hasMatch(gradle);
    expect(signing, isTrue, reason: 'signingConfigs içinde debug ayarı yok');
  });

  test('AC-2.13 anahtar klasörü Git dışında tutulur', () {
    final ignored = File('.gitignore').readAsLinesSync();
    expect(ignored, contains('android/keystore/'));
  });
}
