import 'dart:math' as math;

import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/core/theme.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/budget/presentation/widgets/budget_widgets.dart';
import 'package:dugunplan/features/budget/presentation/widgets/piggy_bank.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/guests/presentation/widgets/envelope.dart';
import 'package:dugunplan/features/guests/presentation/widgets/guest_widgets.dart';
import 'package:dugunplan/features/guests/presentation/widgets/status_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import '../plan/fakes.dart';
import 'guests_helpers.dart';

typedef _Open = Future<void> Function(WidgetTester t, Size s, double x);

final _longName = 'Ayşe ${'Uzunadlı' * 10}'.substring(0, 80);

void _fillLong(GuestSetup b) {
  b.guests.guests.initial = values([
    ...fullGuests(),
    konuk('k9', _longName, phone: '+905321234567', side: GuestSide.groom),
  ]);
  b.guests.rsvps.initial = values([
    ...fullRsvps(),
    rsvp('k9', RsvpStatus.declined),
  ]);
}

Future<void> _openSheet(WidgetTester t, String name) async {
  final chip = find.byWidgetPredicate(
    (w) => w is ResponseChip && w.guestName == name,
  );
  await t.ensureVisible(chip);
  await t.pumpAndSettle();
  await t.tap(chip);
  await t.pumpAndSettle();
}

final Map<String, _Open> _views = {
  'S10 dolu': (t, s, x) async {
    await openGuestsPage(t, prepare: _fillLong, size: s, textScale: x);
  },
  'S10 boş': (t, s, x) async {
    await openGuestsPage(t, size: s, textScale: x);
  },
  'S10 aramalı': (t, s, x) async {
    await openGuestsPage(t, prepare: _fillLong, size: s, textScale: x);
    await t.enterText(find.byType(TextField).first, 'ay');
    await t.pumpAndSettle();
  },
  'S10 süzgeçli': (t, s, x) async {
    await openGuestsPage(t, prepare: _fillLong, size: s, textScale: x);
    await t.tap(find.textContaining('Geliyor').first);
    await t.pumpAndSettle();
  },
  'S10 eşleşmesiz': (t, s, x) async {
    await openGuestsPage(t, prepare: _fillLong, size: s, textScale: x);
    await t.enterText(find.byType(TextField).first, 'zzzz');
    await t.pumpAndSettle();
  },
  'S10 bekleyen': (t, sz, x) async {
    await openGuestsPage(
      t,
      prepare: (b) {
        b.guests.guests.initial = slist([
          s(konuk('n1', _longName), pending: true),
          s(konuk('k1', 'Ayşe')),
        ]);
        b.guests.rsvps.initial = slist([
          s(rsvp('k1', RsvpStatus.declined), pending: true),
        ]);
      },
      size: sz,
      textScale: x,
    );
  },
  'S10 hata': (t, s, x) async {
    final b = await openGuestsPage(
      t,
      prepare: (b) => b.guests.guests.initial = null,
      size: s,
      textScale: x,
    );
    b.guests.guests.fail(DataFailure.network);
    await t.pumpAndSettle();
  },
  'S10 yükleniyor': (t, s, x) async {
    await openGuestsPage(
      t,
      prepare: (b) => b.guests.guests.initial = null,
      size: s,
      textScale: x,
    );
  },
  'S10 arşivli': (t, s, x) async {
    await openGuestsPage(
      t,
      event: wedding(archived: true),
      prepare: _fillLong,
      size: s,
      textScale: x,
    );
  },
  'yanıt penceresi': (t, s, x) async {
    final b = await openGuestsPage(
      t,
      prepare: _fillLong,
      size: s,
      textScale: x,
    );
    await _openSheet(t, _longName);
    await t.tap(find.widgetWithText(SheetOption, 'Geliyor'));
    await t.pump();
    b.guests.lastWrite.fail(DataFailure.network);
    await t.pumpAndSettle();
  },
  'S11 yeni': (t, s, x) async {
    await openGuestsPage(t, open: 'new', size: s, textScale: x);
  },
  'S11 düzenleme': (t, s, x) async {
    await openGuestsPage(
      t,
      open: 'k9',
      prepare: _fillLong,
      size: s,
      textScale: x,
    );
  },
  'S11 hatalı': (t, s, x) async {
    await openGuestsPage(t, open: 'new', size: s, textScale: x);
    await t.enterText(find.byType(TextFormField).at(1), '123');
    final save = find.widgetWithText(FilledButton, 'Kaydet');
    await t.ensureVisible(save);
    await t.pumpAndSettle();
    await t.tap(save);
    await t.pumpAndSettle();
  },
  'S11 uyarılı': (t, s, x) async {
    await openGuestsPage(
      t,
      open: 'new',
      prepare: _fillLong,
      size: s,
      textScale: x,
    );
    await t.enterText(find.byType(TextFormField).first, _longName);
    await t.pumpAndSettle();
  },
};

void main() {
  for (final size in const [Size(360, 800), Size(412, 915)]) {
    for (final scale in const [1.0, 1.3]) {
      for (final MapEntry(key: name, value: open) in _views.entries) {
        testWidgets('AC-7.5 $name $size × $scale taşmadan açılır', (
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
          for (final type in [Envelope, HeroAttendanceBar, GuestAvatar]) {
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
          for (final row in find.byType(GuestRowTile).evaluate()) {
            expect(
              tester.getSize(find.byWidget(row.widget)).height,
              greaterThanOrEqualTo(57.99),
            );
          }
          for (final pill in find.byType(FilterPill).evaluate()) {
            expect(tester.getSize(find.byWidget(pill.widget)).height, 48);
          }
          for (final chip in find.byType(ResponseChip).evaluate()) {
            final w = chip.widget as ResponseChip;
            if (w.onTap == null) continue;
            expect(
              tester.getSize(find.byWidget(w)).height,
              greaterThanOrEqualTo(47.99),
            );
          }
          for (final tile in find.byType(ResponseTile).evaluate()) {
            expect(
              tester.getSize(find.byWidget(tile.widget)).height,
              greaterThanOrEqualTo(71.99),
            );
          }
          for (final chip in find.byType(SideChip).evaluate()) {
            expect(tester.getSize(find.byWidget(chip.widget)).height, 48);
          }
          semantics.dispose();
        });
      }
    }
  }

  group('AC-7.5 ölçü ve renkler', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (math.max(x, y) + .05) / (math.min(x, y) + .05);
    }

    Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

    test('yeni renkler ve yanıt renkleri', () {
      expect(Palette.yesBox, const Color(0xffeaf2e3));
      expect(Palette.heroYes, const Color(0xffa9cc8c));
      expect(Palette.heroNo, const Color(0xffe3a9a9));
      expect(responseStyle(RsvpStatus.attending), (
        box: const Color(0xffeaf2e3),
        fore: const Color(0xff3b6d11),
        icon: Icons.check_circle_outline,
      ));
      expect(responseStyle(RsvpStatus.pending), (
        box: const Color(0xffefeaec),
        fore: const Color(0xff6b6266),
        icon: Icons.schedule,
      ));
      expect(responseStyle(RsvpStatus.declined), (
        box: const Color(0xfffbeeee),
        fore: const Color(0xff791f1f),
        icon: Icons.cancel_outlined,
      ));
    });

    test('karşıtlık: yanıt etiketleri, harf başlığı, özet kartı', () {
      for (final s in RsvpStatus.values) {
        final style = responseStyle(s);
        expect(contrast(style.fore, style.box), greaterThanOrEqualTo(4.5));
        // expand_more simgesi tam opak: 3:1 simge hedefini geçer.
        expect(contrast(style.fore, style.box), greaterThanOrEqualTo(3));
      }
      expect(
        contrast(Palette.dueText, Palette.card),
        greaterThanOrEqualTo(4.5),
      );
      const bg = Palette.heroTop;
      final white85 = Palette.card.withValues(alpha: .85);
      final white75 = Palette.card.withValues(alpha: .75);
      for (final fg in [Palette.card, white85, white75]) {
        expect(contrast(over(fg, bg), bg), greaterThanOrEqualTo(4.5));
      }
      // Kutu metinleri beyaz %12 bindirilmiş zemine göre ölçülür.
      final box = over(Palette.card.withValues(alpha: .12), bg);
      for (final fg in [Palette.card, white85]) {
        expect(contrast(over(fg, box), box), greaterThanOrEqualTo(4.5));
      }
    });

    testWidgets('satır 58 dp, etiket renkleri, yüzen düğme 56 dp, seçili '
        'çip #652E42, harf başlığı #8A5A1E', (tester) async {
      await openGuestsPage(
        tester,
        prepare: fillGuests,
        size: const Size(412, 1800),
      );
      expect(
        tester.getSize(find.byType(GuestRowTile).first).height,
        greaterThanOrEqualTo(58),
      );
      expect(tester.getSize(fab).height, 56);
      final fabWidget = tester.widget<FloatingActionButton>(fab);
      expect(fabWidget.backgroundColor, const Color(0xff652e42));
      expect(
        fabWidget.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
      final selected = find.descendant(
        of: find.widgetWithText(FilterPill, 'Tümü 6'),
        matching: find.byType(Container),
      );
      expect(
        (tester.widget<Container>(selected.first).decoration as BoxDecoration)
            .color,
        const Color(0xff652e42),
      );
      final header = tester.widget<Text>(
        find.descendant(
          of: find.byType(LetterHeader).first,
          matching: find.byType(Text),
        ),
      );
      expect(header.style!.color, const Color(0xff8a5a1e));
      final chip = find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is ResponseChip && w.status == RsvpStatus.declined,
        ),
        matching: find.byType(Container),
      );
      expect(
        (tester.widget<Container>(chip.first).decoration as BoxDecoration)
            .color,
        const Color(0xfffbeeee),
      );
      expect(tester.getSize(chip.first).height, 28);
      // Özet kartı P-6.12'deki zemini kullanır.
      expect(find.byType(SummaryHero), findsOneWidget);
    });

    testWidgets('özet çubuğu: parçalar 8 dp yüksek, oranlı, 2 dp aralı', (
      tester,
    ) async {
      await openGuestsPage(tester, prepare: fillGuests);
      final bar = tester.getRect(find.byType(HeroAttendanceBar));
      expect(bar.height, 8);
      final parts = find.descendant(
        of: find.byType(HeroAttendanceBar),
        matching: find.byType(ColoredBox),
      );
      final rects = [
        for (final e in parts.evaluate())
          tester.getRect(find.byWidget(e.widget)),
      ];
      expect(rects, hasLength(3));
      expect(
        [for (final e in parts.evaluate()) (e.widget as ColoredBox).color],
        [Palette.heroYes, Palette.card.withValues(alpha: .55), Palette.heroNo],
      );
      for (final r in rects) {
        expect(r.height, 8);
      }
      final usable = bar.width - 4;
      expect(rects[0].width, moreOrLessEquals(usable * 3 / 6, epsilon: .01));
      expect(rects[1].width, moreOrLessEquals(usable * 2 / 6, epsilon: .01));
      expect(rects[2].width, moreOrLessEquals(usable / 6, epsilon: .01));
      expect(rects[1].left - rects[0].right, moreOrLessEquals(2));
    });

    testWidgets('yanıt penceresi 360 dp ve 1,3 ölçekte hata kutusuyla '
        'kaydırılabilir', (tester) async {
      final b = await openGuestsPage(
        tester,
        prepare: _fillLong,
        size: const Size(360, 800),
        textScale: 1.3,
      );
      await _openSheet(tester, 'Işık Can');
      await tester.tap(find.widgetWithText(SheetOption, 'Geliyor'));
      await tester.pump();
      b.guests.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(ErrorBox), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(StatusSheet),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byType(StatusSheet)).height,
        lessThanOrEqualTo(800 * .9),
      );
      await tester.ensureVisible(find.text('Bilgileri düzenle'));
      await tester.pumpAndSettle();
      expect(find.text('Bilgileri düzenle').hitTestable(), findsOneWidget);
    });

    testWidgets('süzgeç satırı yatay kaydırılabilir', (tester) async {
      await openGuestsPage(
        tester,
        prepare: fillGuests,
        size: const Size(360, 800),
        textScale: 1.3,
      );
      final scroll = find.descendant(
        of: find.byType(StatusFilterRow),
        matching: find.byType(SingleChildScrollView),
      );
      expect(
        tester.widget<SingleChildScrollView>(scroll).scrollDirection,
        Axis.horizontal,
      );
    });

    testWidgets('zarf en çok 210 dp, arkasında 220 dp hale; S11 yanıt '
        'seçeneği 72 dp', (tester) async {
      await openGuestsPage(tester);
      expect(
        tester.getSize(find.byType(Envelope)).width,
        lessThanOrEqualTo(412),
      );
      final paint = find.descendant(
        of: find.byType(Envelope),
        matching: find.byType(CustomPaint),
      );
      expect(tester.getSize(paint).width, 210);
      expect(tester.getSize(find.byType(PiggyHalo)), const Size(220, 220));
      await tester.tap(find.widgetWithText(FilledButton, 'Davetli ekle'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(ResponseTile).first).height,
        greaterThanOrEqualTo(72),
      );
    });
  });
}
