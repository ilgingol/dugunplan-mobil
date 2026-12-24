import 'dart:ui' as ui;

import 'package:dugunplan/features/seating/presentation/widgets/table_drawing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _ivory = Color(0xfffcf9f6);

Future<ui.Image> _image(
  int width,
  int height,
  void Function(Canvas canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = _ivory,
    );
  draw(canvas);
  final picture = recorder.endRecording();
  addTearDown(picture.dispose);
  final image = await picture.toImage(width, height);
  addTearDown(image.dispose);
  return image;
}

void _table(Canvas canvas, Offset at, double size, int capacity, int filled) {
  canvas
    ..save()
    ..translate(at.dx, at.dy);
  TablePainter(
    capacity: capacity,
    filled: filled,
    detail: size >= 90,
  ).paint(canvas, Size.square(size));
  canvas.restore();
}

/// [painter]'ı 210×190 boyutunda, iki kat ölçekle (420×380) çizer.
Future<ui.Image> _halo(TableHaloPainter painter) => _image(420, 380, (c) {
  c.scale(2);
  painter.paint(c, const Size(TableHaloPainter.width, TableHaloPainter.height));
});

void main() {
  testWidgets('AC-8.5 masa çizimleri referansla eşleşir (132 dp 10/7, '
      '132 dp 8/8, 56 dp 6/0)', (tester) async {
    final image = await _image(360, 160, (c) {
      _table(c, const Offset(10, 14), 132, 10, 7);
      _table(c, const Offset(152, 14), 132, 8, 8);
      _table(c, const Offset(294, 52), 56, 6, 0);
    });
    await expectLater(image, matchesGoldenFile('../goldens/table_drawing.png'));
  });

  testWidgets('AC-8.5 boş ekran çiziminin son karesi referansla eşleşir', (
    tester,
  ) async {
    final image = await _halo(const TableHaloPainter());
    await expectLater(image, matchesGoldenFile('../goldens/table_halo.png'));
  });

  testWidgets('AC-8.5 boş ekran çiziminin başlangıcında hiçbir şey görünmez', (
    tester,
  ) async {
    final image = await _halo(
      const TableHaloPainter(
        table: 0,
        chairs: [0, 0, 0, 0, 0, 0, 0, 0],
        stars: 0,
      ),
    );
    await expectLater(
      image,
      matchesGoldenFile('../goldens/table_halo_start.png'),
    );
  });

  test('ayrıntı eşiği 90 dp; shouldRepaint yalnız değer değişince', () {
    expect(const TableDrawing(capacity: 8, filled: 2, size: 90).detail, isTrue);
    expect(
      const TableDrawing(capacity: 8, filled: 2, size: 89).detail,
      isFalse,
    );
    const a = TablePainter(capacity: 8, filled: 2, detail: true);
    expect(
      a.shouldRepaint(const TablePainter(capacity: 8, filled: 2, detail: true)),
      isFalse,
    );
    expect(
      a.shouldRepaint(
        const TablePainter(capacity: 8, filled: 2, detail: true, fill: .5),
      ),
      isTrue,
    );
    expect(
      a.shouldRepaint(const TablePainter(capacity: 9, filled: 2, detail: true)),
      isTrue,
    );
  });
}
