import 'dart:ui' as ui;

import 'package:dugunplan/features/guests/presentation/widgets/envelope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// [painter]'ı 210×190 boyutunda, iki kat ölçekle (420×380) çizer.
Future<ui.Image> _render(CustomPainter painter) async {
  const logical = Size(EnvelopePainter.width, EnvelopePainter.height);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      Rect.fromLTWH(0, 0, logical.width * 2, logical.height * 2),
      Paint()..color = const Color(0xfffcf9f6),
    )
    ..scale(2);
  painter.paint(canvas, logical);
  final picture = recorder.endRecording();
  addTearDown(picture.dispose);
  final image = await picture.toImage(420, 380);
  addTearDown(image.dispose);
  return image;
}

void main() {
  testWidgets('AC-7.5 zarf son kare referansla eşleşir', (tester) async {
    final image = await _render(const EnvelopePainter());
    await expectLater(image, matchesGoldenFile('../goldens/envelope.png'));
  });

  testWidgets('AC-7.5 zarf başlangıç: kapak kapalı, kart aşağıda, yıldız yok', (
    tester,
  ) async {
    final image = await _render(
      const EnvelopePainter(flap: 0, card: 0, stars: [0, 0, 0]),
    );
    await expectLater(
      image,
      matchesGoldenFile('../goldens/envelope_closed.png'),
    );
  });

  test('shouldRepaint yalnız değer değişince', () {
    const a = EnvelopePainter();
    expect(a.shouldRepaint(const EnvelopePainter()), isFalse);
    expect(a.shouldRepaint(const EnvelopePainter(flap: .4)), isTrue);
    expect(a.shouldRepaint(const EnvelopePainter(card: .4)), isTrue);
    expect(a.shouldRepaint(const EnvelopePainter(stars: [1, 1, .5])), isTrue);
  });
}
