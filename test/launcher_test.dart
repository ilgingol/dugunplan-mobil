import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

// Yalnız P01 simgesinin kullandığı mutlak çizgiler ve göreli yay.
Path iconPath(String data) {
  final path = Path();
  final tokens = RegExp(r'[a-zA-Z]|-?\d+(?:\.\d+)?');
  if (data.replaceAll(tokens, '').replaceAll(RegExp(r'[,\s]'), '').isNotEmpty) {
    throw FormatException(data);
  }
  final parts = tokens.allMatches(data).map((m) => m[0]!).iterator;
  double number() => parts.moveNext()
      ? double.parse(parts.current)
      : throw FormatException(data);
  double x = 0, y = 0;
  while (parts.moveNext()) {
    switch (parts.current) {
      case 'M':
        x = number();
        y = number();
        path.moveTo(x, y);
      case 'L':
        x = number();
        y = number();
        path.lineTo(x, y);
      case 'H':
        x = number();
        path.lineTo(x, y);
      case 'V':
        y = number();
        path.lineTo(x, y);
      case 'a':
        final radius = Radius.elliptical(number(), number());
        final rotation = number(), large = number(), sweep = number();
        x += number();
        y += number();
        path.arcToPoint(
          Offset(x, y),
          radius: radius,
          rotation: rotation,
          largeArc: large == 1,
          clockwise: sweep == 1,
        );
      case 'Z':
        path.close();
      default:
        throw FormatException(data);
    }
  }
  return path;
}

void main() {
  testWidgets('Android vektör simgesi 324 pikselde referansla eşleşir', (
    tester,
  ) async {
    final source = File('android/app/src/main/res/drawable/dugunplan.xml')
        .readAsStringSync();
    final records = RegExp(r'<path\s+([^>]+)/>').allMatches(source);
    expect(records, hasLength(4));
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..scale(3);
    for (final record in records) {
      final attrs = {
        for (final m in RegExp(
          r'android:(\w+)="([^"]+)"',
        ).allMatches(record[1]!))
          m[1]!: m[2]!,
      };
      final stroke = attrs.containsKey('strokeColor');
      final hex = attrs.remove(stroke ? 'strokeColor' : 'fillColor')!;
      final paint = Paint()
        ..color = Color(0xff000000 | int.parse(hex.substring(1), radix: 16));
      if (stroke) {
        paint.style = PaintingStyle.stroke;
        paint.strokeWidth = double.parse(attrs.remove('strokeWidth')!);
      }
      canvas.drawPath(iconPath(attrs.remove('pathData')!), paint);
      expect(attrs, isEmpty);
    }
    final picture = recorder.endRecording();
    addTearDown(picture.dispose);
    final img = await picture.toImage(324, 324);
    addTearDown(img.dispose);
    await expectLater(img, matchesGoldenFile('goldens/launcher.png'));
  });
}
