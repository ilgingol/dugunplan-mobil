import 'dart:math' as math;

import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/core/theme.dart';
import 'package:dugunplan/features/budget/presentation/widgets/budget_widgets.dart';
import 'package:dugunplan/features/budget/presentation/widgets/piggy_bank.dart';
import 'package:dugunplan/features/guests/presentation/widgets/guest_widgets.dart';
import 'package:dugunplan/features/seating/presentation/table_form_screen.dart';
import 'package:dugunplan/features/seating/presentation/widgets/seating_widgets.dart';
import 'package:dugunplan/features/seating/presentation/widgets/table_drawing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import '../plan/fakes.dart';
import 'seating_helpers.dart';

typedef _Open = Future<void> Function(WidgetTester t, Size s, double x);

final _longLabel = 'Gelin ${'Uzunadlı' * 5}'.substring(0, 30);

void _fillLong(SeatingSetup b) {
  b.tables.tables.initial = values([
    ...fullTables(),
    masa('t9', _longLabel, capacity: 30, guests: ['k8']),
  ]);
  b.guests.guests.initial = values([
    for (final g in seatingGuests())
      g.id == 'k8' ? g.copyWith(tableId: 't9') : g,
  ]);
  b.guests.rsvps.initial = values(seatingRsvps());
}

Future<void> _tapVisible(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Finder _tile(String label) => find.byWidgetPredicate(
  (w) => w is TableTile && w.view.table.value.label == label,
);

final Map<String, _Open> _views = {
  'S12 plan': (t, s, x) async {
    await openSeatingPage(t, prepare: _fillLong, size: s, textScale: x);
  },
  'S12 liste': (t, s, x) async {
    await openSeatingPage(t, prepare: _fillLong, size: s, textScale: x);
    await t.tap(find.text('Liste'));
    await t.pumpAndSettle();
  },
  'S12 boş': (t, s, x) async {
    await openSeatingPage(t, size: s, textScale: x);
  },
  'S12 bekleyen': (t, sz, x) async {
    await openSeatingPage(
      t,
      prepare: (b) {
        fillSeating(b);
        b.tables.tables.initial = slist([
          s(masa('n1', _longLabel, capacity: 4), pending: true),
        ]);
      },
      size: sz,
      textScale: x,
    );
  },
  'S12 hata': (t, s, x) async {
    final b = await openSeatingPage(
      t,
      prepare: (b) => b.tables.tables.initial = null,
      size: s,
      textScale: x,
    );
    b.tables.tables.fail(DataFailure.network);
    await t.pumpAndSettle();
  },
  'S12 yükleniyor': (t, s, x) async {
    await openSeatingPage(
      t,
      prepare: (b) => b.tables.tables.initial = null,
      size: s,
      textScale: x,
    );
  },
  'S12 arşivli': (t, s, x) async {
    await openSeatingPage(
      t,
      event: wedding(archived: true),
      prepare: _fillLong,
      size: s,
      textScale: x,
    );
  },
  'masa penceresi': (t, s, x) async {
    final b = await openSeatingPage(
      t,
      prepare: _fillLong,
      size: s,
      textScale: x,
    );
    await _tapVisible(t, _tile('Aile'));
    await t.tap(find.byTooltip('Masadan çıkar: Ayşe Yılmaz'));
    await t.pump();
    b.tables.lastWrite.fail(DataFailure.network);
    await t.pumpAndSettle();
  },
  'kişi ekleme': (t, s, x) async {
    await openSeatingPage(t, prepare: _fillLong, size: s, textScale: x);
    await _tapVisible(t, _tile('Aile'));
    await _tapVisible(t, find.widgetWithText(OutlinedButton, 'Kişi ekle'));
    await t.tap(find.byType(SeatPickRow).first);
    await t.pumpAndSettle();
  },
  'masa seçme': (t, s, x) async {
    await openSeatingPage(t, prepare: _fillLong, size: s, textScale: x);
    await _tapVisible(t, find.widgetWithText(TextButton, 'Yerleştir'));
  },
  'masa formu yeni': (t, s, x) async {
    await openSeatingPage(t, open: 'new', size: s, textScale: x);
  },
  'masa formu düzenleme': (t, s, x) async {
    await openSeatingPage(
      t,
      open: 't9',
      prepare: _fillLong,
      size: s,
      textScale: x,
    );
  },
  'masa formu hatalı': (t, s, x) async {
    await openSeatingPage(t, open: 'new', size: s, textScale: x);
    await t.enterText(find.byType(TextField).first, '');
    final save = find.widgetWithText(FilledButton, 'Kaydet');
    await _tapVisible(t, save);
  },
};

void main() {
  for (final size in const [Size(360, 800), Size(412, 915)]) {
    for (final scale in const [1.0, 1.3]) {
      for (final MapEntry(key: name, value: open) in _views.entries) {
        testWidgets('AC-8.5 $name $size × $scale taşmadan açılır', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await open(tester, size, scale);
          expect(tester.takeException(), isNull);
          for (final button in [
            ...tester.widgetList(find.byType(FilledButton)),
            ...tester.widgetList(find.byType(OutlinedButton)),
            ...tester.widgetList(find.byType(TextButton)),
            ...tester.widgetList(find.byType(IconButton)),
          ]) {
            final rect = tester.getRect(find.byWidget(button));
            expect(rect.height, greaterThanOrEqualTo(47.99), reason: '$button');
            expect(rect.width, greaterThanOrEqualTo(47.99), reason: '$button');
          }
          // Süs öğeleri anlamsal ağaçta yoktur.
          for (final type in [TableDrawing, TableHalo, GuestAvatar]) {
            for (final element in find.byType(type).evaluate()) {
              expect(
                find.descendant(
                  of: find.byWidget(element.widget),
                  matching: find.byType(ExcludeSemantics),
                  matchRoot: true,
                ),
                findsWidgets,
                reason: '$type',
              );
            }
          }
          for (final row in find.byType(TableListRow).evaluate()) {
            expect(
              tester.getSize(find.byWidget(row.widget)).height,
              greaterThanOrEqualTo(63.99),
            );
          }
          for (final type in [SeatPickRow, TablePickRow]) {
            for (final row in find.byType(type).evaluate()) {
              expect(
                tester.getSize(find.byWidget(row.widget)).height,
                greaterThanOrEqualTo(55.99),
              );
            }
          }
          for (final strip in find.byType(UnseatedStrip).evaluate()) {
            expect(
              tester.getSize(find.byWidget(strip.widget)).height,
              greaterThanOrEqualTo(47.99),
            );
          }
          for (final toggle in find.byType(ViewToggle).evaluate()) {
            expect(tester.getSize(find.byWidget(toggle.widget)).height, 48);
          }
          semantics.dispose();
        });
      }
    }
  }

  group('AC-8.5 ölçü ve renkler', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (math.max(x, y) + .05) / (math.min(x, y) + .05);
    }

    Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

    test('karşıtlık: Dolu etiketi, şerit, özet kartı', () {
      expect(
        contrast(Palette.dueText, Palette.chipBox),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(Palette.noteText, Palette.noteBox),
        greaterThanOrEqualTo(4.5),
      );
      const bg = Palette.heroTop;
      final box = over(Palette.card.withValues(alpha: .12), bg);
      for (final fg in [
        Palette.card,
        Palette.card.withValues(alpha: .85),
        Palette.card.withValues(alpha: .75),
      ]) {
        expect(contrast(over(fg, bg), bg), greaterThanOrEqualTo(4.5));
      }
      expect(
        contrast(over(Palette.card.withValues(alpha: .85), box), box),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('kart köşesi 16, dolu kart nextTint ve nextLine, yüzen düğme '
        '56 dp, özet kutularında renk kutusu yok', (tester) async {
      await openSeatingPage(
        tester,
        prepare: fillSeating,
        size: const Size(412, 1600),
      );
      Material card(String label) => tester.widget<Material>(
        find
            .descendant(of: _tile(label), matching: find.byType(Material))
            .first,
      );
      final full = card('Masa 2');
      expect(full.color, Palette.nextTint);
      expect(
        full.shape,
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Palette.nextLine),
        ),
      );
      expect(card('Aile').color, Palette.card);
      final fab = find.byType(FloatingActionButton);
      expect(tester.getSize(fab).height, 56);
      expect(
        tester.widget<FloatingActionButton>(fab).backgroundColor,
        Palette.burgundy,
      );
      for (final box in tester.widgetList<HeroBox>(find.byType(HeroBox))) {
        expect(box.color, isNull);
      }
      expect(find.byType(SummaryHero), findsOneWidget);
      // İki sütun: aynı satırdaki kartlar aynı yükseklikte.
      expect(
        tester.getSize(_tile('Aile')).height,
        tester.getSize(_tile('Masa 2')).height,
      );
      expect(
        tester.getTopLeft(_tile('Aile')).dy,
        tester.getTopLeft(_tile('Masa 2')).dy,
      );
    });

    testWidgets('sayı seçici: 56 dp, düğmeler 48 dp dokunma alanı', (
      tester,
    ) async {
      await openSeatingPage(tester, open: 'new');
      expect(tester.getSize(find.byType(CapacityStepper)).height, 56);
      for (final label in ['Kişi sayısını azalt', 'Kişi sayısını artır']) {
        expect(
          tester.getSize(find.bySemanticsLabel(label)),
          const Size(48, 48),
        );
      }
    });

    testWidgets('boş ekran çizimi en çok 210 dp; arkasında 220 dp hale', (
      tester,
    ) async {
      await openSeatingPage(tester);
      final drawing = find.descendant(
        of: find.byType(TableHalo),
        matching: find.byType(CustomPaint),
      );
      expect(tester.getSize(drawing).width, 210);
      expect(tester.getSize(drawing).height, closeTo(190, .01));
      expect(tester.getSize(find.byType(PiggyHalo)).width, 220);
    });
  });
}
