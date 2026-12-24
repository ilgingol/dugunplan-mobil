import 'package:dugunplan/features/budget/presentation/widgets/budget_widgets.dart';
import 'package:dugunplan/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:dugunplan/features/seating/presentation/seating_screen.dart';
import 'package:dugunplan/features/seating/presentation/widgets/seating_widgets.dart';
import 'package:dugunplan/features/seating/presentation/widgets/table_drawing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/motion_test.dart' show expectAllOpaque;
import '../plan/fakes.dart';
import 'seating_helpers.dart';

Finder _in(Finder finder) =>
    find.descendant(of: find.byType(SeatingScreen), matching: finder);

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

/// Özet çubuğunun dolgu oranı × açılma.
double _heroGrow(WidgetTester tester) => tester
    .widget<FractionallySizedBox>(
      find.descendant(
        of: find.byType(HeroBar),
        matching: find.byType(FractionallySizedBox),
      ),
    )
    .widthFactor!;

/// İlk masa kartındaki çizimin dolum değeri.
double _chairFill(WidgetTester tester) => tester
    .widget<TableDrawing>(
      find
          .descendant(
            of: find.byType(TableTile).first,
            matching: find.byType(TableDrawing),
          )
          .first,
    )
    .fill;

TableHaloPainter _halo(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(TableHalo),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!
        as TableHaloPainter;

void main() {
  testWidgets('AC-8.5 S12 650 ms içinde son hâline gelir', (tester) async {
    await openSeatingPage(tester, prepare: fillSeating, settle: false);
    await _untilStarted(tester);
    for (var i = 0; i < 42; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
    expect(_heroGrow(tester), closeTo(4 / 16, 1e-9));
    expect(_chairFill(tester), 1);
  });

  testWidgets('AC-8.5 öğeler 60 ms arayla başlar', (tester) async {
    await openSeatingPage(tester, prepare: fillSeating, settle: false);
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

  testWidgets('AC-8.5 sonradan gelen çubuk ve sandalyeler 400 ms\'de dolar', (
    tester,
  ) async {
    final b = await openSeatingPage(
      tester,
      prepare: (b) {
        fillSeating(b);
        b.tables.tables.initial = null;
      },
    );
    b.tables.tables.emit(values(fullTables()));
    await _until(tester, find.byType(TableTile));
    expect(_chairFill(tester), 0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_chairFill(tester), greaterThan(0));
    expect(_chairFill(tester), lessThan(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_chairFill(tester), 1);
    expect(_heroGrow(tester), closeTo(4 / 16, 1e-9));
  });

  testWidgets('AC-8.5 liste görünümüne geçince çubuklar kendi 400 ms\'sinde '
      'dolar; kartlar animasyonsuz değişir', (tester) async {
    await openSeatingPage(tester, prepare: fillSeating);
    await tester.tap(find.text('Liste'));
    await tester.pump();
    expect(_entrance(tester).isAnimating, isFalse);
    expect(find.byType(TableListRow), findsNWidgets(3));
    expectAllOpaque(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan'));
    await tester.pump();
    expect(find.byType(TableTile), findsNWidgets(3));
    expectAllOpaque(tester);
    await tester.pumpAndSettle();
  });

  testWidgets('AC-8.5 boş ekran çizimi: masa 0–195, sandalyeler 32,5 ms '
      'arayla, yıldızlar 507 ms', (tester) async {
    await openSeatingPage(tester, settle: false);
    await _until(tester, find.byType(TableHalo));
    await tester.pump();
    var p = _halo(tester);
    expect(p.table, 0);
    expect(p.chairs, everyElement(0));
    expect(p.stars, 0);
    await tester.pump(const Duration(milliseconds: 100));
    p = _halo(tester);
    expect(p.table, greaterThan(0));
    expect(p.chairs, everyElement(0));
    await tester.pump(const Duration(milliseconds: 110));
    p = _halo(tester);
    expect(p.table, 1);
    expect(p.chairs[0], greaterThan(0));
    expect(p.chairs[1], 0);
    await tester.pump(const Duration(milliseconds: 260));
    p = _halo(tester);
    expect(p.chairs[7], greaterThan(0));
    expect(p.stars, 0);
    await tester.pump(const Duration(milliseconds: 60));
    expect(_halo(tester).stars, greaterThan(0));
    await tester.pumpAndSettle();
    p = _halo(tester);
    expect((p.table, p.stars), (1, 1));
    expect(p.chairs, everyElement(1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-8.5 boş görünüm geç gelse de çizim baştan oynar; ikinci '
      'kez oynamaz', (tester) async {
    final b = await openSeatingPage(
      tester,
      prepare: (b) => b.tables.tables.initial = null,
    );
    b.tables.tables.emit(values<SeatingTable>(const []));
    await _until(tester, find.byType(TableHalo));
    await tester.pump();
    expect(_halo(tester).table, 0);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_halo(tester).table, 1);
    await tester.pumpAndSettle();
    b.tables.tables.emit(values([masa('t1', 'Aile')]));
    await tester.pumpAndSettle();
    expect(find.byType(TableHalo), findsNothing);
    b.tables.tables.emit(values<SeatingTable>(const []));
    await tester.pump();
    await tester.pump();
    expect(find.byType(TableHalo), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(_halo(tester).stars, 1);
      expect(_halo(tester).chairs, everyElement(1));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('AC-8.5 animasyon azaltmada ilk kare son hâldir', (tester) async {
    await openSeatingPage(tester, disableAnimations: true, settle: false);
    await _until(tester, find.byType(TableHalo));
    expect(_entrance(tester).value, 1);
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
    final p = _halo(tester);
    expect((p.table, p.stars), (1, 1));
    expect(p.chairs, everyElement(1));
  });

  testWidgets('AC-8.5 animasyon azaltmada dolu S12 son hâlde', (tester) async {
    await openSeatingPage(
      tester,
      prepare: fillSeating,
      disableAnimations: true,
      settle: false,
    );
    await _until(tester, find.byType(TableTile));
    expect(_entrance(tester).value, 1);
    expect(_entrance(tester).isAnimating, isFalse);
    expect(_chairFill(tester), 1);
    expectAllOpaque(tester);
  });
}
