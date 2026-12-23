import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/motion_test.dart' show expectAllOpaque;
import 'fakes.dart';
import 'plan_helpers.dart';

/// S07'nin giriş denetleyicisi (600 ms).
AnimationController _entrance(WidgetTester tester) =>
    tester.widget<PlanMotion>(find.byType(PlanMotion)).entrance
        as AnimationController;

/// EntrySlot'un görünür opaklığı.
double _opacityOf(WidgetTester tester, int slot) {
  final entry = find.byWidgetPredicate((w) => w is EntrySlot && w.slot == slot);
  return tester
      .widget<Opacity>(
        find.descendant(of: entry, matching: find.byType(Opacity)).first,
      )
      .opacity;
}

Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 10 && finder.evaluate().isEmpty; i++) {
    await tester.pump();
  }
  expect(finder, findsOneWidget);
}

/// Giriş başlayana kadar kare ilerletir.
Future<void> _untilStarted(WidgetTester tester) async {
  for (var i = 0; i < 10 && !_entrance(tester).isAnimating; i++) {
    await tester.pump();
  }
  expect(_entrance(tester).isAnimating, isTrue);
}

double _fraction(WidgetTester tester) {
  final bar = find.byType(PlanBar);
  final fill = find.descendant(
    of: bar,
    matching: find.byType(FractionallySizedBox),
  );
  return tester.widget<FractionallySizedBox>(fill).widthFactor!;
}

void main() {
  testWidgets('AC-5.6 S07 650 ms içinde son hâline gelir', (tester) async {
    await openPlan(tester, prepare: fillAll, settle: false);
    await _untilStarted(tester);
    // Gerçek cihazdaki gibi 16 ms'lik karelerle 656 ms.
    for (var i = 0; i < 41; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // Son değere 650 ms'de ulaşılır; Flutter bitişi bir sonraki karede işler.
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
    expect(_fraction(tester), closeTo(.62, .001));
  });

  testWidgets('AC-5.6 öğeler 60 ms arayla başlar', (tester) async {
    await openPlan(tester, prepare: fillAll, settle: false);
    await _untilStarted(tester);
    // İlk tıklama denetleyicinin başlangıç anını belirler.
    await tester.pump(const Duration(milliseconds: 1));
    // Her yerin başlangıcından 1 ms önce opaklık 0, 30 ms sonra 0'dan büyük.
    for (final slot in [0, 2, 3, 4, 5]) {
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

  testWidgets('AC-5.6 yükleniyordan veriye geçişte sıralı belirme tekrar '
      'başlamaz', (tester) async {
    final p = await openPlan(tester, prepare: (p) => p.holdAll());
    expect(find.byType(SkeletonBox), findsNWidgets(4));
    expect(tester.hasRunningAnimations, isFalse);
    p.tasks.tasks.emit(values([task('t1', 'Fotoğrafçıyla görüş')]));
    await _until(tester, find.text('Fotoğrafçıyla görüş'));
    expect(_entrance(tester).value, 1);
    expect(_entrance(tester).isAnimating, isFalse);
    expectAllOpaque(tester);
    await tester.pumpAndSettle();
  });

  testWidgets('AC-5.6 açılıştan sonra gelen çubuk 400 ms\'de dolar', (
    tester,
  ) async {
    final p = await openPlan(tester, prepare: (p) => p.holdAll());
    p.budgets.budgets.emit(sdoc(budget(30000000)));
    p.budgets.expenses.emit(values([expense('e1', 18600000)]));
    await _until(tester, find.byType(PlanBar));
    expect(_fraction(tester), 0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_fraction(tester), greaterThan(0));
    expect(_fraction(tester), lessThan(.62));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_fraction(tester), closeTo(.62, .001));
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-5.6 değer değişikliği animasyonsuzdur', (tester) async {
    final p = await openPlan(tester, prepare: fillAll);
    expect(_fraction(tester), closeTo(.62, .001));
    p.budgets.expenses.emit(values([expense('e1', 24000000)]));
    await _until(tester, find.text('%80 harcandı'));
    expect(_fraction(tester), closeTo(.8, .001));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-5.6 animasyon azaltmada ilk kare son hâldir', (tester) async {
    await openPlan(
      tester,
      prepare: fillAll,
      disableAnimations: true,
      settle: false,
    );
    expect(find.byType(PlanCard), findsNWidgets(4));
    expect(_entrance(tester).value, 1);
    expectAllOpaque(tester);
    expect(_fraction(tester), closeTo(.62, .001));
    final stacked = tester.widget<StackedBar>(find.byType(StackedBar));
    expect(stacked.parts.map((p) => p.$1), [64, 44, 12]);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
