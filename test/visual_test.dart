import 'dart:io';
import 'dart:ui' as ui;

import 'package:dugunplan/app/app.dart';
import 'package:dugunplan/app/coast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const caption = 'Düğün hazırlıklarını tek yerden planla.';

Future<void> openPage(WidgetTester tester, Size size, double scale) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await tester.pumpWidget(const DugunPlanApp());
  await tester.pumpAndSettle();
}

void main() {
  for (final data in const [
    (Size(800, 360), 160.0, 1.0),
    (Size(915, 412), 160.0, 2.0),
    (Size(320, 480), 160.0, 1.3),
    (Size(320, 640), 204.8, 1.0),
    (Size(180, 640), 132.0, 1.0),
  ]) {
    final (size, width, scale) = data;
    testWidgets('Çizim ve kaydırma $size × $scale', (tester) async {
      await openPage(tester, size, scale);
      final art = tester.getRect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is Coast),
      );
      expect(art.width, closeTo(width, .01));
      expect(art.height, closeTo(width * 300 / 260, .01));
      expect(art.center.dx, closeTo(size.width / 2, .01));
      for (final label in ['DüğünPlan', caption]) {
        final text = find.text(label);
        await tester.ensureVisible(text);
        await tester.pumpAndSettle();
        final box = tester.getRect(text);
        expect(box.left, greaterThanOrEqualTo(23.99));
        expect(box.right, lessThanOrEqualTo(size.width - 23.99));
        expect(box.bottom, lessThanOrEqualTo(size.height + .01));
        expect(box.top, greaterThanOrEqualTo(-.01));
      }
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Kıyı çizimi referansla eşleşir', (tester) async {
    final recorder = ui.PictureRecorder();
    const Coast().paint(Canvas(recorder), const Size(260, 300));
    final picture = recorder.endRecording();
    final image = await picture.toImage(260, 300);
    addTearDown(image.dispose);
    addTearDown(picture.dispose);
    await expectLater(image, matchesGoldenFile('goldens/coast.png'));
  });

  for (final size in [const Size(360, 800), const Size(412, 915)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('Yerleşim ve erişilebilirlik $size × $scale', (tester) async {
        await openPage(tester, size, scale);
        final art = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is Coast,
        );
        final title = find.text('DüğünPlan');
        final body = find.text(caption);
        final rect = tester.getRect(art);
        expect(rect.width, 252);
        expect(rect.height, closeTo(252 * 300 / 260, .01));
        expect(rect.center.dx, closeTo(size.width / 2, .01));
        expect(tester.getRect(title).top - rect.bottom, closeTo(24, .01));
        expect(tester.getSize(body).width, 228);
        expect(
          tester.getRect(body).top - tester.getRect(title).bottom,
          closeTo(12, .01),
        );
        expect(
          find.ancestor(of: art, matching: find.byType(ExcludeSemantics)),
          findsWidgets,
        );
        expect(
          tester
              .getSemantics(title)
              .getSemanticsData()
              .flagsCollection
              .isHeader,
          isTrue,
        );
        expect(find.bySemanticsLabel(caption), findsOneWidget);
        final header = tester.widget<Text>(title).style!;
        final copy = tester.widget<Text>(body).style!;
        expect(
          [
            header.fontFamily,
            header.fontSize,
            header.height,
            header.letterSpacing,
          ],
          ['serif', 32, 1.15, -.65],
        );
        expect([copy.fontSize, copy.height], [16, 1.45]);
        final bg = Theme.of(tester.element(title)).scaffoldBackgroundColor;
        expect(bg, const Color(0xfffcf9f6));
        for (final color in [header.color!, copy.color!]) {
          expect(
            (bg.computeLuminance() + .05) / (color.computeLuminance() + .05),
            greaterThanOrEqualTo(4.5),
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Kısa ekranda %200 metne kaydırarak ulaşılır', (tester) async {
    await openPage(tester, const Size(320, 480), 2);
    final text = find.text(caption);
    await tester.ensureVisible(text);
    await tester.pumpAndSettle();
    expect(tester.getRect(text).bottom, lessThanOrEqualTo(480.01));
    expect(tester.getRect(text).top, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });

  test('Android simgesi ve ilk kare kaynakları', () {
    String read(String path) =>
        File('android/app/src/main/$path').readAsStringSync();
    final manifest = read('AndroidManifest.xml');
    expect(manifest, contains('android:icon="@drawable/dugunplan"'));
    expect(manifest, contains('android:label="DüğünPlan"'));
    final icon = read('res/drawable/dugunplan.xml');
    for (final part in [
      '#652E42',
      '#FCF9F6',
      '#E5BF81',
      'M45,40',
      'M63,40',
      'M63,25',
      'android:viewportWidth="108"',
      'android:viewportHeight="108"',
    ]) {
      expect(icon, contains(part));
    }
    for (final folder in ['drawable', 'drawable-v21']) {
      expect(read('res/$folder/launch_background.xml'), contains('#FCF9F6'));
    }
    for (final folder in ['values', 'values-night']) {
      expect(
        read('res/$folder/styles.xml'),
        contains('@drawable/launch_background'),
      );
    }
  });
}
