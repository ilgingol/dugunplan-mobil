import 'dart:math' as math;

import 'package:dugunplan/core/model/enums.dart';
import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/core/theme.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/budget/domain/budget_rules.dart';
import 'package:dugunplan/features/budget/presentation/widgets/budget_widgets.dart';
import 'package:dugunplan/features/budget/presentation/widgets/piggy_bank.dart';
import 'package:dugunplan/features/plan/presentation/widgets/plan_sections.dart';
import 'package:dugunplan/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import '../plan/fakes.dart';
import 'budget_helpers.dart';

typedef _Open = Future<void> Function(WidgetTester t, Size s, double x);

const _nb = '\u00A0';

final Map<String, _Open> _views = {
  'S08 dolu': (t, s, x) async {
    await openBudgetPage(t, prepare: fillBudget, size: s, textScale: x);
  },
  'S08 boş': (t, s, x) async {
    await openBudgetPage(t, size: s, textScale: x);
  },
  'S08 hedefsiz': (t, s, x) async {
    await openBudgetPage(
      t,
      prepare: (b) => fillBudget(b, targetLira: null),
      size: s,
      textScale: x,
    );
  },
  'S08 aşım': (t, s, x) async {
    await openBudgetPage(
      t,
      prepare: (b) {
        b.budgets.budgets.initial = sdoc(budget(100000));
        b.budgets.expenses.initial = values([
          gider('e1', 100000000, note: 'Çok uzun bir gider notu ' * 5),
          gider('e2', 99999999, category: ServiceCategory.invitation),
        ]);
      },
      size: s,
      textScale: x,
    );
  },
  'S08 süzgeçli': (t, s, x) async {
    await openBudgetPage(t, prepare: fillBudget, size: s, textScale: x);
    await t.tap(find.text('Yemek').first);
    await t.pumpAndSettle();
  },
  'S08 bekleyen': (t, sz, x) async {
    await openBudgetPage(
      t,
      prepare: (b) {
        b.budgets.budgets.initial = sdoc(budget(30000000), pending: true);
        b.budgets.expenses.initial = slist([
          s(gider('e1', 500), pending: true),
        ]);
      },
      size: sz,
      textScale: x,
    );
  },
  'S08 hata': (t, s, x) async {
    final b = await openBudgetPage(
      t,
      prepare: (b) => b.budgets.expenses.initial = null,
      size: s,
      textScale: x,
    );
    b.budgets.expenses.fail(DataFailure.network);
    await t.pumpAndSettle();
  },
  'S08 yükleniyor': (t, s, x) async {
    await openBudgetPage(
      t,
      prepare: (b) => b.budgets.expenses.initial = null,
      size: s,
      textScale: x,
    );
  },
  'S08 arşivli': (t, s, x) async {
    await openBudgetPage(
      t,
      event: wedding(archived: true),
      prepare: fillBudget,
      size: s,
      textScale: x,
    );
  },
  'S08 organizatör': (t, s, x) async {
    await openBudgetPage(
      t,
      role: UserRole.organizer,
      prepare: fillBudget,
      size: s,
      textScale: x,
    );
  },
  'S09 yeni': (t, s, x) async {
    await openBudgetPage(t, open: 'new', size: s, textScale: x);
  },
  'S09 düzenleme': (t, s, x) async {
    await openBudgetPage(
      t,
      open: 'e1',
      prepare: fillBudget,
      size: s,
      textScale: x,
    );
  },
  'S09 hatalı': (t, s, x) async {
    await openBudgetPage(t, open: 'new', size: s, textScale: x);
    await t.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await t.pumpAndSettle();
  },
  'hedef kutusu': (t, s, x) async {
    await openBudgetPage(t, prepare: fillBudget, size: s, textScale: x);
    await t.tap(find.text('Hedefi değiştir'));
    await t.pumpAndSettle();
    await t.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      '0',
    );
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();
  },
};

void main() {
  for (final size in const [Size(360, 800), Size(412, 915)]) {
    for (final scale in const [1.0, 1.3]) {
      for (final MapEntry(key: name, value: open) in _views.entries) {
        testWidgets('AC-6.5 $name $size × $scale taşmadan açılır', (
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
          for (final type in [DonutChart, PiggyBank, PlanBar]) {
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
          for (final row in find.byType(CategoryRow).evaluate()) {
            expect(
              tester.getSize(find.byWidget(row.widget)).height,
              greaterThanOrEqualTo(47.99),
            );
          }
          for (final row in find.byType(ExpenseRow).evaluate()) {
            expect(
              tester.getSize(find.byWidget(row.widget)).height,
              greaterThanOrEqualTo(55.99),
            );
          }
          semantics.dispose();
        });
      }
    }
  }

  group('AC-6.5 ölçü ve renkler', () {
    testWidgets('halka, satırlar, yüzen düğme, süzgeç etiketi', (tester) async {
      await openBudgetPage(
        tester,
        prepare: fillBudget,
        size: const Size(412, 1600),
      );
      // 412 dp'de geniş düzen (P-6.12): 140 dp halka, 18 dp kalınlık.
      expect(tester.getSize(find.byType(DonutChart)), const Size(140, 140));
      expect(tester.widget<DonutChart>(find.byType(DonutChart)).ring, 18);
      expect(DonutPainter.defaultRing, 14);
      expect(tester.getSize(fab).height, 56);
      final fabWidget = tester.widget<FloatingActionButton>(fab);
      expect(fabWidget.backgroundColor, const Color(0xff652e42));
      expect(fabWidget.foregroundColor, Colors.white);
      expect(
        fabWidget.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
      await tester.tap(find.text('Yemek').first);
      await tester.pumpAndSettle();
      final tag = find.descendant(
        of: find.byType(FilterTag),
        matching: find.byType(DecoratedBox),
      );
      expect(
        (tester.widget<DecoratedBox>(tag.first).decoration as BoxDecoration)
            .color,
        const Color(0xff652e42),
      );
      expect(tester.getSize(find.byType(FilterTag)).height, 48);
    });

    test('kategori renkleri ve simgeleri', () {
      expect(ServiceCategory.values.map(categoryColor).toList(), const [
        Color(0xff652e42),
        Color(0xffb88b4c),
        Color(0xff5e7c8a),
        Color(0xff8a6f9e),
        Color(0xffc98a8a),
        Color(0xff7a9a6a),
        Color(0xffd9b88f),
        Color(0xff9a8f94),
      ]);
      expect(ServiceCategory.values.map(categoryIcon).toList(), const [
        Icons.castle_outlined,
        Icons.restaurant_outlined,
        Icons.photo_camera_outlined,
        Icons.music_note_outlined,
        Icons.checkroom_outlined,
        Icons.local_florist_outlined,
        Icons.mail_outline,
        Icons.more_horiz,
      ]);
    });

    testWidgets('360 dp ve 1,3 ölçekte 100.000.000 ₺ kategori satırı '
        'taşmaz', (tester) async {
      await openBudgetPage(
        tester,
        size: const Size(360, 800),
        textScale: 1.3,
        prepare: (b) {
          b.budgets.budgets.initial = sdoc(budget(10000000000));
          b.budgets.expenses.initial = values([
            gider('e1', 100000000, category: ServiceCategory.invitation),
            gider('e2', 1, category: ServiceCategory.photo),
          ]);
        },
      );
      expect(tester.takeException(), isNull);
      final row = find.byType(CategoryRow).first;
      expect(
        find.descendant(of: row, matching: find.text('100.000.000$_nb₺')),
        findsOneWidget,
      );
      final rowRect = tester.getRect(row);
      final amountRect = tester.getRect(
        find.descendant(of: row, matching: find.byType(FittedBox)).first,
      );
      expect(amountRect.right, lessThanOrEqualTo(rowRect.right + .01));
    });

    testWidgets('kategori kutuları en az 56 dp; seçili kutu burgundy', (
      tester,
    ) async {
      await openBudgetPage(tester, open: 'new');
      await tester.tap(find.text('Müzik'));
      await tester.pump();
      final tiles = find.ancestor(
        of: find.byType(InkWell),
        matching: find.byType(Ink),
      );
      expect(tiles, findsNWidgets(8));
      for (final tile in tiles.evaluate()) {
        expect(
          tester.getSize(find.byWidget(tile.widget)).height,
          greaterThanOrEqualTo(55.99),
        );
      }
      // P-6.12: seçili kutu selectedBox zemin ve 2 dp burgundy çerçeve.
      final decorations = [
        for (final ink in tester.widgetList<Ink>(tiles))
          ink.decoration! as BoxDecoration,
      ];
      final selected = decorations.where(
        (d) => d.color == const Color(0xfffbf4f6),
      );
      expect(selected.length, 1);
      expect(
        selected.single.border,
        Border.all(color: const Color(0xff652e42), width: 2),
      );
      for (final d in decorations.where((d) => d != selected.single)) {
        expect(d.color, Colors.white);
        expect(d.border, Border.all(color: const Color(0xffece3e6)));
      }
      final boxes = tester.widgetList<CategoryIconBox>(
        find.byType(CategoryIconBox),
      );
      expect(boxes.length, 8);
      for (final b in boxes) {
        expect((b.box, b.icon), (32.0, 18.0));
      }
    });
  });

  group('AC-6.12 görünüm iyileştirmesi', () {
    double luminance(Color c) => c.computeLuminance();
    double contrast(Color a, Color b) {
      final x = luminance(a), y = luminance(b);
      return (math.max(x, y) + .05) / (math.min(x, y) + .05);
    }

    Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

    test('renkler ve özet kartındaki karşıtlık en az 4,5:1', () {
      expect(Palette.heroTop, const Color(0xff7a3a52));
      expect(Palette.heroBottom, const Color(0xff4f2234));
      expect(SummaryHero.gradient.colors, const [
        Color(0xff7a3a52),
        Color(0xff652e42),
        Color(0xff4f2234),
      ]);
      expect(SummaryHero.gradient.stops, const [0, .55, 1]);
      const bg = Palette.heroTop;
      for (final fg in [
        HeroSummaryBody.white,
        HeroSummaryBody.white85,
        HeroSummaryBody.white75,
        HeroSummaryBody.alert,
        over(Colors.white, over(Palette.card.withValues(alpha: .18), bg)),
      ]) {
        expect(
          contrast(over(fg, bg), bg),
          greaterThanOrEqualTo(4.5),
          reason: '$fg',
        );
      }
      // Kalan etiketi beyaz %18 zeminde beyaz yazıdır.
      expect(
        contrast(
          Colors.white,
          over(Palette.card.withValues(alpha: .18), Palette.heroTop),
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('özet kartı geçişli, köşe 20; çubuk altın geçiş', (
      tester,
    ) async {
      await openBudgetPage(tester, prepare: fillBudget);
      final hero = find.byType(SummaryHero);
      expect(hero, findsOneWidget);
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: hero, matching: find.byType(DecoratedBox)).first,
      );
      final d = box.decoration as BoxDecoration;
      expect(d.gradient, SummaryHero.gradient);
      expect(d.borderRadius, BorderRadius.circular(20));
      expect(d.border, isNull);
      expect(d.boxShadow!.single.blurRadius, 20);
      expect(d.boxShadow!.single.offset, const Offset(0, 8));
      expect(find.byType(HeroBar), findsOneWidget);
      expect(HeroSummaryBody.barFill.colors, const [
        Color(0xffd9b88f),
        Color(0xffb88b4c),
      ]);
      // Parıltı ve çubuk süstür.
      for (final type in [HeroBar]) {
        expect(
          find.descendant(
            of: find.byType(type),
            matching: find.byType(ExcludeSemantics),
            matchRoot: true,
          ),
          findsWidgets,
        );
      }
      expect(find.byType(BudgetSummaryBody), findsNothing);
      final change = find.widgetWithText(TextButton, 'Hedefi değiştir');
      expect(tester.getSize(change).height, greaterThanOrEqualTo(47.99));
    });

    testWidgets('gider simgeleri kategori renginde 36 dp kutuda', (
      tester,
    ) async {
      await openBudgetPage(
        tester,
        prepare: fillBudget,
        size: const Size(412, 1600),
      );
      final boxes = find.descendant(
        of: find.byType(ExpenseRow),
        matching: find.byType(CategoryIconBox),
      );
      expect(boxes, findsNWidgets(7));
      for (final element in boxes.evaluate()) {
        final b = element.widget as CategoryIconBox;
        expect(tester.getSize(find.byWidget(b)), const Size(36, 36));
        final c = tester.widget<Container>(
          find.descendant(
            of: find.byWidget(b),
            matching: find.byType(Container),
          ),
        );
        final color = categoryColor(b.category);
        expect(
          (c.decoration! as BoxDecoration).color,
          color.withValues(alpha: .13),
        );
        final icon = tester.widget<Icon>(
          find.descendant(of: find.byWidget(b), matching: find.byType(Icon)),
        );
        expect((icon.size, icon.color), (20.0, color));
      }
    });

    testWidgets('412 dp: iki sütun, adlar kısaltılmaz, satırlar 48 dp', (
      tester,
    ) async {
      await openBudgetPage(
        tester,
        prepare: fillBudget,
        size: const Size(412, 1600),
      );
      final rows = find.byType(CategoryRow);
      expect(rows, findsNWidgets(7));
      expect(
        tester.widgetList<CategoryRow>(rows).every((r) => r.twoLine),
        isTrue,
      );
      final first = tester.getRect(rows.at(0));
      final second = tester.getRect(rows.at(1));
      expect(second.left, greaterThan(first.right));
      expect(second.top, first.top);
      for (final element in rows.evaluate()) {
        final row = element.widget as CategoryRow;
        expect(
          tester.getSize(find.byWidget(row)).height,
          greaterThanOrEqualTo(47.99),
        );
        final name = find.descendant(
          of: find.byWidget(row),
          matching: find.text(categoryLabel(row.share.category)),
        );
        final paragraph = tester.renderObject<RenderParagraph>(name);
        expect(paragraph.didExceedMaxLines, isFalse, reason: '${row.share}');
      }
    });

    for (final (size, scale) in [
      (const Size(360, 800), 1.0),
      (const Size(412, 915), 1.3),
    ]) {
      testWidgets('$size × $scale: yan yana düzen', (tester) async {
        await openBudgetPage(
          tester,
          prepare: fillBudget,
          size: size,
          textScale: scale,
        );
        expect(tester.getSize(find.byType(DonutChart)), const Size(96, 96));
        expect(
          tester
              .widgetList<CategoryRow>(find.byType(CategoryRow))
              .any((r) => r.twoLine),
          isFalse,
        );
      });
    }

    testWidgets('kumbara halesi 220 dp, süs, yerleşimi değiştirmez', (
      tester,
    ) async {
      await openBudgetPage(tester);
      final halo = find.byType(PiggyHalo);
      expect(halo, findsOneWidget);
      expect(tester.getSize(halo), const Size(220, 220));
      expect(tester.getCenter(halo), tester.getCenter(find.byType(PiggyBank)));
      expect(
        find.descendant(of: halo, matching: find.byType(ExcludeSemantics)),
        findsOneWidget,
      );
      expect(PiggyHalo.gradient.colors, const [
        Color(0xfff7efe3),
        Color(0xfff7efe3),
        Color(0x00fcf9f6),
      ]);
      expect(PiggyHalo.gradient.stops, const [0, .55, .72]);
      // Kumbaranın kutusu haleyle büyümez.
      final stack = find.ancestor(of: halo, matching: find.byType(Stack)).first;
      expect(tester.getSize(stack), tester.getSize(find.byType(PiggyBank)));
    });

    testWidgets('S09 tutar serif 24 sp', (tester) async {
      await openBudgetPage(tester, open: 'new');
      final field = tester.widget<AccountField>(
        find.byType(AccountField).first,
      );
      expect(field.style?.fontFamily, 'serif');
      expect(field.style?.fontSize, 24);
      expect(field.style?.color, const Color(0xff282428));
    });
  });
}
