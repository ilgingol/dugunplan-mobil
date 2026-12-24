import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/presentation/guests_screen.dart';
import 'package:dugunplan/features/guests/presentation/widgets/envelope.dart';
import 'package:dugunplan/features/guests/presentation/widgets/guest_widgets.dart';
import 'package:dugunplan/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/motion_test.dart' show expectAllOpaque;
import '../plan/fakes.dart';
import 'guests_helpers.dart';

Finder _in(Finder finder) =>
    find.descendant(of: find.byType(GuestsScreen), matching: finder);

AnimationController _entrance(WidgetTester tester) =>
    tester.widget<PlanMotion>(_in(find.byType(PlanMotion))).entrance
        as AnimationController;

double _opacityOf(WidgetTester tester, int slot) {
  final entry = _in(
    find.byWidgetPredicate((w) => w is EntrySlot && w.slot == slot),
  );
  return tester
      .widget<Opacity>(
        find.descendant(of: entry, matching: find.byType(Opacity)).first,
      )
      .opacity;
}

Future<void> _untilStarted(WidgetTester tester) async {
  for (var i = 0; i < 10 && !_entrance(tester).isAnimating; i++) {
    await tester.pump();
  }
  expect(_entrance(tester).isAnimating, isTrue);
}

Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 10 && finder.evaluate().isEmpty; i++) {
    await tester.pump();
  }
  expect(finder, findsWidgets);
}

/// Özet çubuğunun açılma oranı (ClipRect içindeki Align.widthFactor).
double _barGrow(WidgetTester tester) => tester
    .widget<Align>(
      find
          .descendant(
            of: find.byType(HeroAttendanceBar),
            matching: find.byType(Align),
          )
          .first,
    )
    .widthFactor!;

EnvelopePainter _envelope(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(Envelope),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!
        as EnvelopePainter;

void main() {
  testWidgets('AC-7.5 S10 650 ms içinde son hâline gelir', (tester) async {
    await openGuestsPage(tester, prepare: fillGuests, settle: false);
    await _untilStarted(tester);
    for (var i = 0; i < 42; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
    expect(_barGrow(tester), 1);
  });

  testWidgets('AC-7.5 öğeler 60 ms arayla başlar', (tester) async {
    await openGuestsPage(tester, prepare: fillGuests, settle: false);
    await _untilStarted(tester);
    await tester.pump(const Duration(milliseconds: 1));
    for (final slot in [1, 2, 3]) {
      final begin = slot * 60.0;
      final atBefore = begin - 1 - _entrance(tester).value * 600;
      if (atBefore > 0) {
        await tester.pump(Duration(microseconds: (atBefore * 1000).round()));
        expect(_opacityOf(tester, slot), 0, reason: 'yer $slot');
      }
      final now = _entrance(tester).value * 600;
      await tester.pump(
        Duration(microseconds: ((begin + 30 - now) * 1000).round()),
      );
      expect(_opacityOf(tester, slot), greaterThan(0), reason: 'yer $slot');
      expect(_opacityOf(tester, slot), lessThan(1), reason: 'yer $slot');
    }
    await tester.pumpAndSettle();
  });

  testWidgets('AC-7.5 sonradan gelen çubuk 400 ms\'de dolar', (tester) async {
    final b = await openGuestsPage(
      tester,
      prepare: (b) => b.guests.guests.initial = null,
    );
    b.guests.guests.emit(values(fullGuests()));
    await _until(tester, find.byType(HeroAttendanceBar));
    expect(_barGrow(tester), 0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_barGrow(tester), greaterThan(0));
    expect(_barGrow(tester), lessThan(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_barGrow(tester), 1);
  });

  testWidgets('AC-7.5 zarf: kapak 100–260 ms, kart 230–530 ms, yıldızlar '
      '380/440/500 ms', (tester) async {
    await openGuestsPage(tester, settle: false);
    await _until(tester, find.byType(Envelope));
    await tester.pump();
    var p = _envelope(tester);
    expect((p.flap, p.card), (0, 0));
    expect(p.stars, everyElement(0));
    await tester.pump(const Duration(milliseconds: 90));
    expect(_envelope(tester).flap, 0);
    await tester.pump(const Duration(milliseconds: 40));
    p = _envelope(tester);
    expect(p.flap, greaterThan(0));
    expect(p.card, 0);
    await tester.pump(const Duration(milliseconds: 120));
    p = _envelope(tester);
    expect(p.card, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 20));
    p = _envelope(tester);
    expect(p.flap, 1);
    expect(p.stars, everyElement(0));
    await tester.pump(const Duration(milliseconds: 120));
    p = _envelope(tester);
    expect(p.stars[0], greaterThan(0));
    expect(p.stars[1], 0);
    await tester.pump(const Duration(milliseconds: 60));
    p = _envelope(tester);
    expect(p.stars[1], greaterThan(0));
    expect(p.stars[2], 0);
    await tester.pump(const Duration(milliseconds: 60));
    expect(_envelope(tester).stars[2], greaterThan(0));
    await tester.pumpAndSettle();
    p = _envelope(tester);
    expect((p.flap, p.card), (1, 1));
    expect(p.stars, everyElement(1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-7.5 boş görünüm geç gelse de zarf baştan oynar; ikinci '
      'kez oynamaz', (tester) async {
    final b = await openGuestsPage(
      tester,
      prepare: (b) => b.guests.guests.initial = null,
    );
    b.guests.guests.emit(values<Guest>(const []));
    await _until(tester, find.byType(Envelope));
    await tester.pump();
    expect(_envelope(tester).card, 0);
    await tester.pump(const Duration(milliseconds: 400));
    expect(_envelope(tester).card, greaterThan(0));
    await tester.pumpAndSettle();
    b.guests.guests.emit(values([konuk('k1', 'Ayşe')]));
    await tester.pumpAndSettle();
    expect(find.byType(Envelope), findsNothing);
    b.guests.guests.emit(values<Guest>(const []));
    await tester.pump();
    await tester.pump();
    expect(find.byType(Envelope), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(_envelope(tester).card, 1);
      expect(_envelope(tester).stars, everyElement(1));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('AC-7.5 arama ve süzgeçte animasyon olmaz', (tester) async {
    await openGuestsPage(tester, prepare: fillGuests);
    await tester.enterText(find.byType(TextField).first, 'ay');
    await tester.pump();
    expect(_entrance(tester).isAnimating, isFalse);
    expect(_barGrow(tester), 1);
    expectAllOpaque(tester);
    await tester.tap(find.textContaining('Geliyor').first);
    await tester.pump();
    // Dokunma dalgası dışında hareket yoktur: giriş bitmiş, çubuk dolu.
    expect(_entrance(tester).isAnimating, isFalse);
    expect(_barGrow(tester), 1);
    expectAllOpaque(tester);
    await tester.pumpAndSettle();
  });

  testWidgets('AC-7.5 animasyon azaltmada ilk kare son hâldir', (tester) async {
    await openGuestsPage(tester, disableAnimations: true, settle: false);
    await _until(tester, find.byType(Envelope));
    expect(_entrance(tester).value, 1);
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
    final p = _envelope(tester);
    expect((p.flap, p.card), (1, 1));
    expect(p.stars, everyElement(1));
  });

  testWidgets('AC-7.5 animasyon azaltmada dolu S10 ve çubuk son hâlde', (
    tester,
  ) async {
    await openGuestsPage(
      tester,
      prepare: fillGuests,
      disableAnimations: true,
      settle: false,
    );
    await _until(tester, find.byType(HeroAttendanceBar));
    // Scaffold'un yüzen düğme geçişi (noAnimation) ilk iki karede biter;
    // ekranın kendi hareketleri ilk karede son hâldedir.
    expect(_entrance(tester).value, 1);
    expect(_entrance(tester).isAnimating, isFalse);
    expect(_barGrow(tester), 1);
    expectAllOpaque(tester);
  });
}
