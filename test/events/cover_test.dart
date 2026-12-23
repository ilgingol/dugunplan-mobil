import 'dart:ui' as ui;

import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/domain/event_rules.dart';
import 'package:dugunplan/features/events/presentation/event_form_screen.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/events/presentation/widgets/wedding_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<ui.Image> _render(CustomPainter painter, Size size) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), size);
  final picture = recorder.endRecording();
  addTearDown(picture.dispose);
  final image = await picture.toImage(size.width.round(), size.height.round());
  addTearDown(image.dispose);
  return image;
}

void main() {
  test('AC-4.7 CoverRandom(1) Park–Miller dizisini verir', () {
    final random = CoverRandom(1);
    expect(random.next(), (16807 - 1) / 2147483646);
    expect(random.next(), (282475249 - 1) / 2147483646);
    expect(random.next(), (1622650073 - 1) / 2147483646);
  });

  test('AC-5.7 shouldRepaint yalnız mevsim, pencere veya ışık değişince', () {
    const a = WeddingCover(season: Season.spring, window: CoverWindow.banner);
    expect(
      a.shouldRepaint(
        const WeddingCover(season: Season.spring, window: CoverWindow.banner),
      ),
      isFalse,
    );
    expect(
      a.shouldRepaint(
        const WeddingCover(season: Season.summer, window: CoverWindow.banner),
      ),
      isTrue,
    );
    expect(
      a.shouldRepaint(
        const WeddingCover(season: Season.spring, window: CoverWindow.thumb),
      ),
      isTrue,
    );
    expect(
      a.shouldRepaint(
        const WeddingCover(
          season: Season.spring,
          window: CoverWindow.banner,
          light: CoverLight.evening,
        ),
      ),
      isFalse,
    );
    expect(
      a.shouldRepaint(
        const WeddingCover(
          season: Season.spring,
          window: CoverWindow.banner,
          light: CoverLight.night,
        ),
      ),
      isTrue,
    );
  });

  for (final season in Season.values) {
    for (final light in CoverLight.values) {
      testWidgets('AC-5.7 ${season.name} ${light.name} dört pencerede '
          'hatasız çizilir', (tester) async {
        for (final window in CoverWindow.values) {
          for (final size in const [Size(360, 144), Size(50, 60)]) {
            await _render(
              WeddingCover(season: season, window: window, light: light),
              size,
            );
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  CoverLight lightIn(WidgetTester tester, Finder of) => tester
      .widget<CoverImage>(
        find.descendant(of: of, matching: find.byType(CoverImage)),
      )
      .light;

  testWidgets('AC-5.7 kartlar ve önizleme ışığı kimlikten seçer', (
    tester,
  ) async {
    final today = DateTime.utc(2027, 1, 10);
    EventItem item(String id) => itemOf(wedding(id: id));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              EventHeroCard(item: item('d1'), today: today, onTap: () {}),
              EventCard(item: item('c'), today: today, onTap: () {}),
              EventPreview(
                eventId: 'b',
                title: 'Başlık',
                dateKey: '2027-06-12',
                city: 'İzmir',
                today: today,
              ),
            ],
          ),
        ),
      ),
    );
    expect(coverLightOf('d1'), CoverLight.morning);
    expect(coverLightOf('c'), CoverLight.night);
    expect(coverLightOf('b'), CoverLight.evening);
    expect(lightIn(tester, find.byType(EventHeroCard)), CoverLight.morning);
    expect(lightIn(tester, find.byType(EventCard)), CoverLight.night);
    expect(lightIn(tester, find.byType(EventPreview)), CoverLight.evening);
  });

  for (final season in Season.values) {
    for (final window in CoverWindow.values) {
      testWidgets('AC-4.7 ${season.name} ${window.name} hatasız çizilir', (
        tester,
      ) async {
        for (final size in const [Size(360, 144), Size(50, 60), Size(1, 1)]) {
          await _render(WeddingCover(season: season, window: window), size);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('AC-4.7 kemerli çizim hatasız çizilir', (tester) async {
    await _render(const ArchPainter(), const Size(195, 150));
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-4.7 kapak ve kemerli çizim anlamsal ağaçta yoktur', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            SizedBox(
              width: 200,
              height: 80,
              child: CoverImage(
                season: Season.autumn,
                window: CoverWindow.banner,
              ),
            ),
            EmptyArch(),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final type in [CoverImage, EmptyArch]) {
      final paint = find.descendant(
        of: find.byType(type),
        matching: find.byType(CustomPaint),
      );
      expect(paint, findsWidgets);
      expect(
        find.ancestor(of: paint.first, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );
    }
    handle.dispose();
  });

  for (final season in Season.values) {
    testWidgets('AC-4.7 ${season.name} kapağı referansla eşleşir', (
      tester,
    ) async {
      final image = await _render(
        WeddingCover(season: season, window: CoverWindow.full),
        const Size(600, 400),
      );
      await expectLater(
        image,
        matchesGoldenFile('../goldens/cover_${season.name}.png'),
      );
    });
  }

  for (final season in Season.values) {
    for (final light in const [CoverLight.morning, CoverLight.night]) {
      testWidgets('AC-5.7 ${season.name} ${light.name} kapağı referansla '
          'eşleşir', (tester) async {
        final image = await _render(
          WeddingCover(season: season, window: CoverWindow.full, light: light),
          const Size(600, 400),
        );
        await expectLater(
          image,
          matchesGoldenFile(
            '../goldens/cover_${season.name}_${light.name}.png',
          ),
        );
      });
    }
  }
}
