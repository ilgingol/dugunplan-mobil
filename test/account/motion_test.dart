import 'dart:ui' as ui;

import 'package:dugunplan/app/coast.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/presentation/login_screen.dart';
import 'package:dugunplan/features/account/presentation/profile_screen.dart';
import 'package:dugunplan/features/account/presentation/register_screen.dart';
import 'package:dugunplan/features/account/presentation/widgets/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

double sunrise(WidgetTester tester) =>
    (tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(LoginScreen),
                    matching: find.byWidgetPredicate(
                      (w) => w is CustomPaint && w.painter is Coast,
                    ),
                  ),
                )
                .painter!
            as Coast)
        .sunrise;

Future<void> untilLogin(WidgetTester tester) async {
  for (var i = 0; i < 5 && find.byType(LoginScreen).evaluate().isEmpty; i++) {
    await tester.pump();
  }
  expect(find.byType(LoginScreen), findsOneWidget);
}

Future<ui.Image> paint(Coast coast) async {
  final recorder = ui.PictureRecorder();
  coast.paint(Canvas(recorder), const Size(260, 300));
  final picture = recorder.endRecording();
  final image = await picture.toImage(260, 300);
  picture.dispose();
  return image;
}

void main() {
  testWidgets('AC-3.7 S01 animasyonu 0dan başlar, 1500 msde biter', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository(), settle: false);
    await untilLogin(tester);
    expect(sunrise(tester), 0, reason: 'ilk karelerde güneş henüz doğmaz');
    // Animasyon ekranın ilk kareleri çizildikten sonra başlar.
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 700));
    expect(sunrise(tester), greaterThan(.4));
    expect(sunrise(tester), lessThan(1));
    await tester.pump(const Duration(milliseconds: 800));
    expect(sunrise(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-3.7 animasyon azaltmada ilk kare son hâldir', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(),
      settle: false,
      disableAnimations: true,
    );
    await untilLogin(tester);
    expect(sunrise(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
    for (final opacity in tester.widgetList<Opacity>(
      find.descendant(of: find.byType(Rise), matching: find.byType(Opacity)),
    )) {
      expect(opacity.opacity, 1);
    }
  });

  testWidgets('AC-3.7 S02den geri dönüşte S01 animasyonu tekrar oynamaz', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(sunrise(tester), 1);
    await tester.pumpAndSettle();
    expect(sunrise(tester), 1);
  });

  testWidgets('AC-3.7 S04 animasyonu 650 ms içinde biter', (tester) async {
    final profiles = FakeProfileRepository()
      ..initial = snap(appUser(role: UserRole.vendor));
    await pumpApp(
      tester,
      auth: FakeAuthRepository(authUser()),
      profiles: profiles,
      settle: false,
    );
    for (
      var i = 0;
      i < 5 && find.byType(ProfileScreen).evaluate().isEmpty;
      i++
    ) {
      await tester.pump();
    }
    expect(find.byType(ProfileScreen), findsOneWidget);
    // Animasyon ekranın ilk kareleri çizildikten sonra başlar.
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 650));
    // Son değere 650 ms'de ulaşılır; Flutter bitişi bir sonraki karede işler.
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-3.7 Coast(sunrise: 1) P01 altın görüntüsüyle eşleşir', (
    tester,
  ) async {
    final image = await paint(const Coast(sunrise: 1));
    addTearDown(image.dispose);
    await expectLater(image, matchesGoldenFile('../goldens/coast.png'));
  });

  testWidgets('AC-3.7 Coast(sunrise: 0) farklı görüntü üretir', (tester) async {
    final full = await tester.runAsync(() async {
      final image = await paint(const Coast());
      final bytes = await image.toByteData();
      image.dispose();
      return bytes!.buffer.asUint8List();
    });
    final start = await tester.runAsync(() async {
      final image = await paint(const Coast(sunrise: 0));
      final bytes = await image.toByteData();
      image.dispose();
      return bytes!.buffer.asUint8List();
    });
    expect(full!.length, start!.length);
    var diff = 0;
    for (var i = 0; i < full.length; i++) {
      if (full[i] != start[i]) diff++;
    }
    expect(diff, greaterThan(1000));
    expect(const Coast(sunrise: .5).shouldRepaint(const Coast()), isTrue);
    expect(const Coast().shouldRepaint(const Coast()), isFalse);
  });
}
