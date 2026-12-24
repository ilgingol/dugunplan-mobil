import 'package:dugunplan/features/budget/presentation/budget_screen.dart';
import 'package:dugunplan/features/budget/presentation/widgets/budget_widgets.dart';
import 'package:dugunplan/features/budget/presentation/widgets/piggy_bank.dart';
import 'package:dugunplan/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/motion_test.dart' show expectAllOpaque;
import '../plan/fakes.dart';
import 'budget_helpers.dart';

Finder _in(Finder finder) =>
    find.descendant(of: find.byType(BudgetScreen), matching: finder);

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

double _donutGrow(WidgetTester tester) =>
    (tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(DonutChart),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as DonutPainter)
        .grow;

PiggyBankPainter _piggy(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(PiggyBank),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!
        as PiggyBankPainter;

void main() {
  testWidgets('AC-6.5 S08 650 ms içinde son hâline gelir', (tester) async {
    await openBudgetPage(tester, prepare: fillBudget, settle: false);
    await _untilStarted(tester);
    for (var i = 0; i < 42; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
    expect(_donutGrow(tester), 1);
  });

  testWidgets('AC-6.5 öğeler 60 ms arayla başlar', (tester) async {
    await openBudgetPage(tester, prepare: fillBudget, settle: false);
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

  testWidgets('AC-6.5 sonradan gelen halka 400 ms\'de dolar', (tester) async {
    final b = await openBudgetPage(
      tester,
      prepare: (b) => b.budgets.expenses.initial = null,
    );
    b.budgets.expenses.emit(values(fullExpenses()));
    await _until(tester, find.byType(DonutChart));
    expect(_donutGrow(tester), 0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_donutGrow(tester), greaterThan(0));
    expect(_donutGrow(tester), lessThan(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_donutGrow(tester), 1);
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-6.5 kumbara: yıldızlar 150/230/310 ms, para 300 ms\'de '
      'başlar ve sonunda görünmez', (tester) async {
    await openBudgetPage(tester, settle: false);
    for (var i = 0; i < 10 && find.byType(PiggyBank).evaluate().isEmpty; i++) {
      await tester.pump();
    }
    // İlk kare: denetleyici başladı.
    await tester.pump();
    var p = _piggy(tester);
    expect(p.stars, everyElement(0));
    expect(p.coinOpacity, 0);
    await tester.pump(const Duration(milliseconds: 160));
    p = _piggy(tester);
    expect(p.stars[0], greaterThan(0));
    expect(p.stars[1], 0);
    expect(p.coinOpacity, 0);
    await tester.pump(const Duration(milliseconds: 80));
    p = _piggy(tester);
    expect(p.stars[1], greaterThan(0));
    expect(p.stars[2], 0);
    await tester.pump(const Duration(milliseconds: 80));
    p = _piggy(tester);
    expect(p.stars[2], greaterThan(0));
    expect(p.coinOpacity, 1);
    expect(p.coinDrop, lessThan(.1));
    await tester.pump(const Duration(milliseconds: 200));
    p = _piggy(tester);
    expect(p.coinDrop, greaterThan(0));
    expect(p.coinOpacity, 1);
    await tester.pumpAndSettle();
    p = _piggy(tester);
    expect(p.stars, everyElement(1));
    expect(p.coinOpacity, 0);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-6.5 boş görünüm geç gelse de kumbara baştan oynar; '
      'ikinci kez oynamaz', (tester) async {
    final b = await openBudgetPage(
      tester,
      prepare: (b) => b.budgets.expenses.initial = null,
    );
    b.budgets.expenses.emit(values(const []));
    await _until(tester, find.byType(PiggyBank));
    await tester.pump();
    expect(_piggy(tester).coinOpacity, 0);
    await tester.pump(const Duration(milliseconds: 350));
    expect(_piggy(tester).coinOpacity, 1);
    await tester.pumpAndSettle();
    b.budgets.expenses.emit(values([gider('e1', 500)]));
    await tester.pumpAndSettle();
    expect(find.byType(PiggyBank), findsNothing);
    b.budgets.expenses.emit(values(const []));
    await tester.pump();
    await tester.pump();
    expect(find.byType(PiggyBank), findsOneWidget);
    for (final ms in [0, 150, 350, 700]) {
      await tester.pump(Duration(milliseconds: ms == 0 ? 0 : 100));
      expect(_piggy(tester).stars, everyElement(1), reason: '$ms');
      expect(_piggy(tester).coinOpacity, 0, reason: '$ms');
    }
    await tester.pumpAndSettle();
  });

  testWidgets('AC-6.5 süzgeç değişince animasyon olmaz', (tester) async {
    await openBudgetPage(tester, prepare: fillBudget);
    await tester.tap(find.text('Yemek').first);
    await tester.pump();
    // Dokunma dalgası dışında hareket yoktur: giriş bitmiş, halka dolu.
    expect(_entrance(tester).isAnimating, isFalse);
    expect(_donutGrow(tester), 1);
    expectAllOpaque(tester);
    await tester.pumpAndSettle();
  });

  testWidgets('AC-6.5 animasyon azaltmada ilk kare son hâldir', (tester) async {
    await openBudgetPage(tester, disableAnimations: true, settle: false);
    for (var i = 0; i < 10 && find.byType(PiggyBank).evaluate().isEmpty; i++) {
      await tester.pump();
    }
    expect(_entrance(tester).value, 1);
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
    expect(_piggy(tester).stars, everyElement(1));
    expect(_piggy(tester).coinOpacity, 0);
  });

  testWidgets('AC-6.5 animasyon azaltmada halka hemen doludur', (tester) async {
    await openBudgetPage(
      tester,
      prepare: fillBudget,
      disableAnimations: true,
      settle: false,
    );
    await _until(tester, find.byType(DonutChart));
    expect(_donutGrow(tester), 1);
    expect(_entrance(tester).value, 1);
    expectAllOpaque(tester);
    // Yüzen düğmenin konumu ilk karede son yerindedir.
    final fabWidget = find.byType(FloatingActionButton);
    final start = tester.getRect(fabWidget);
    await tester.pumpAndSettle();
    expect(tester.getRect(fabWidget), start);
  });
}
