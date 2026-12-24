import 'dart:ui' as ui;

import 'package:dugunplan/core/model/enums.dart';
import 'package:dugunplan/features/budget/domain/budget_rules.dart';
import 'package:dugunplan/features/budget/presentation/widgets/budget_widgets.dart';
import 'package:dugunplan/features/budget/presentation/widgets/piggy_bank.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// [painter]'ı [logical] boyutunda, iki kat ölçekle çizer.
Future<ui.Image> _render(
  CustomPainter painter,
  Size logical, {
  Color? background,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (background != null) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, logical.width * 2, logical.height * 2),
      Paint()..color = background,
    );
  }
  canvas.scale(2);
  painter.paint(canvas, logical);
  final picture = recorder.endRecording();
  addTearDown(picture.dispose);
  final image = await picture.toImage(
    (logical.width * 2).round(),
    (logical.height * 2).round(),
  );
  addTearDown(image.dispose);
  return image;
}

CategoryShare _share(ServiceCategory c, int lira, int percent) =>
    CategoryShare(category: c, kurus: lira * 100, percent: percent);

final _seven = [
  _share(ServiceCategory.venue, 60000, 32),
  _share(ServiceCategory.catering, 45000, 24),
  _share(ServiceCategory.photo, 32000, 17),
  _share(ServiceCategory.music, 28000, 15),
  _share(ServiceCategory.attire, 12000, 6),
  _share(ServiceCategory.flowers, 4500, 2),
  _share(ServiceCategory.invitation, 4500, 2),
];

const _ivory = Color(0xfffcf9f6);

void main() {
  test('SVG yol çözümleyicisi göreli komutları izler', () {
    final path = svgPath('M10 10h20v10h-20z');
    expect(path.getBounds(), const Rect.fromLTRB(10, 10, 30, 20));
    final arc = svgPath('M0 0a4 4 0 0 0 4 4');
    expect(arc.getBounds().right, closeTo(4, .01));
    expect(() => svgPath('M0 0 S1 1 2 2'), throwsFormatException);
  });

  testWidgets('AC-6.5 kumbara son kare (para yok) referansla eşleşir', (
    tester,
  ) async {
    final image = await _render(
      const PiggyBankPainter(),
      const Size(260, 200),
      background: _ivory,
    );
    await expectLater(image, matchesGoldenFile('../goldens/piggy_bank.png'));
  });

  testWidgets('AC-6.5 kumbara para düşmeden önceki kare referansla eşleşir', (
    tester,
  ) async {
    final image = await _render(
      const PiggyBankPainter(coinDrop: 0, coinOpacity: 1),
      const Size(260, 200),
      background: _ivory,
    );
    await expectLater(
      image,
      matchesGoldenFile('../goldens/piggy_bank_coin.png'),
    );
  });

  testWidgets('AC-6.5 halka: tek dilim', (tester) async {
    final image = await _render(
      DonutPainter(
        shares: [_share(ServiceCategory.venue, 100, 100)],
        selected: null,
      ),
      const Size(96, 96),
      background: Colors.white,
    );
    await expectLater(image, matchesGoldenFile('../goldens/donut_one.png'));
  });

  testWidgets('AC-6.5 halka: yedi dilim', (tester) async {
    final image = await _render(
      DonutPainter(shares: _seven, selected: null),
      const Size(96, 96),
      background: Colors.white,
    );
    await expectLater(image, matchesGoldenFile('../goldens/donut_seven.png'));
  });

  testWidgets('AC-6.5 halka: süzgeçli', (tester) async {
    final image = await _render(
      DonutPainter(shares: _seven, selected: ServiceCategory.catering),
      const Size(96, 96),
      background: Colors.white,
    );
    await expectLater(
      image,
      matchesGoldenFile('../goldens/donut_filtered.png'),
    );
  });

  testWidgets('AC-6.12 büyük halka: yedi dilim, 140 dp ve 18 dp', (
    tester,
  ) async {
    final image = await _render(
      DonutPainter(shares: _seven, selected: null, ring: 18),
      const Size(140, 140),
      background: Colors.white,
    );
    await expectLater(image, matchesGoldenFile('../goldens/donut_large.png'));
  });

  test('shouldRepaint yalnız değer değişince', () {
    const a = PiggyBankPainter();
    expect(a.shouldRepaint(const PiggyBankPainter()), isFalse);
    expect(a.shouldRepaint(const PiggyBankPainter(coinOpacity: 1)), isTrue);
    final d = DonutPainter(shares: _seven, selected: null);
    expect(
      d.shouldRepaint(DonutPainter(shares: _seven, selected: null)),
      isFalse,
    );
    expect(
      d.shouldRepaint(
        DonutPainter(shares: _seven, selected: ServiceCategory.venue),
      ),
      isTrue,
    );
    expect(
      d.shouldRepaint(DonutPainter(shares: _seven, selected: null, ring: 18)),
      isTrue,
    );
  });
}
