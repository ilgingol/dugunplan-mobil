import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/events/presentation/widgets/wedding_cover.dart';
import 'package:dugunplan/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import 'fakes.dart';
import 'plan_helpers.dart';

typedef _Open = Future<void> Function(WidgetTester t, Size s, double x);

final Map<String, _Open> _views = {
  'Yakında': (t, s, x) async {
    await openPlan(t, sections: null, size: s, textScale: x);
  },
  'dolu bütün bölümler': (t, s, x) async {
    await openPlan(t, prepare: fillAll, size: s, textScale: x);
  },
  'boş bölümler': (t, s, x) async {
    await openPlan(t, size: s, textScale: x);
  },
  'aşım': (t, s, x) async {
    await openPlan(
      t,
      size: s,
      textScale: x,
      prepare: (p) {
        fillAll(p);
        p.budgets.expenses.initial = values([expense('e1', 1234567890)]);
      },
    );
  },
  'geciken görev': (t, s, x) async {
    await openPlan(
      t,
      size: s,
      textScale: x,
      prepare: (p) => fillAll(p, lateDue: '2026-12-01'),
    );
  },
  'bütün görevler bitti': (t, s, x) async {
    await openPlan(
      t,
      size: s,
      textScale: x,
      prepare: (p) => p.tasks.tasks.initial = values([
        task('t1', 'A', done: true),
        task('t2', 'B', done: true),
      ]),
    );
  },
  'bölüm hatası': (t, s, x) async {
    final p = await openPlan(
      t,
      size: s,
      textScale: x,
      prepare: (p) => p.holdAll(),
    );
    p.tasks.tasks.fail(DataFailure.network);
    p.budgets.budgets.fail(DataFailure.permissionDenied);
    p.guests.guests.fail(DataFailure.unknown);
    await t.pumpAndSettle();
  },
  'yükleniyor': (t, s, x) async {
    await openPlan(t, size: s, textScale: x, prepare: (p) => p.holdAll());
  },
  'organizatör': (t, s, x) async {
    await openPlan(t, role: UserRole.organizer, size: s, textScale: x);
  },
  'arşivli': (t, s, x) async {
    await openPlan(
      t,
      event: wedding(archived: true, organizer: selin),
      size: s,
      textScale: x,
      prepare: fillAll,
    );
  },
};

Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(PlanCard));

BoxDecoration _cardDecoration(WidgetTester tester, Finder card) =>
    tester
            .widget<Ink>(find.descendant(of: card, matching: find.byType(Ink)))
            .decoration!
        as BoxDecoration;

Color? _stripColor(WidgetTester tester, Finder card) {
  final strip = find.descendant(
    of: find.descendant(of: card, matching: find.byType(Positioned)),
    matching: find.byType(DecoratedBox),
  );
  return (tester.widget<DecoratedBox>(strip.first).decoration as BoxDecoration)
      .color;
}

void main() {
  for (final size in const [Size(360, 800), Size(412, 915)]) {
    for (final scale in const [1.0, 1.3]) {
      for (final MapEntry(key: name, value: open) in _views.entries) {
        testWidgets('AC-5.6 S07 $name $size × $scale taşmadan açılır', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await open(tester, size, scale);
          expect(tester.takeException(), isNull);
          for (final button in [
            ...tester.widgetList(find.byType(FilledButton)),
            ...tester.widgetList(find.byType(OutlinedButton)),
            ...tester.widgetList(find.byType(IconButton)),
          ]) {
            final rect = tester.getRect(find.byWidget(button));
            expect(rect.height, greaterThanOrEqualTo(47.99), reason: '$button');
            expect(rect.width, greaterThanOrEqualTo(47.99), reason: '$button');
          }
          for (final element in find.byType(PlanCard).evaluate()) {
            final card = element.widget as PlanCard;
            expect(
              tester.getSize(find.byWidget(card)).height,
              greaterThanOrEqualTo(47.99),
            );
            if (card.onTap != null) expect(card.label, isNotNull);
          }
          // Çubuklar, süs simgeleri ve kapak anlamsal ağaçta yoktur.
          for (final type in [PlanBar, StackedBar, CoverImage]) {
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
          // Süs simgelerinin anlamsal etiketi yoktur.
          for (final icon in tester.widgetList<Icon>(
            find.descendant(
              of: find.byType(PlanCard),
              matching: find.byType(Icon),
            ),
          )) {
            expect(icon.semanticLabel, isNull);
          }
          final gearFinder = find.byTooltip('Düğün ayarları');
          if (gearFinder.evaluate().isNotEmpty) {
            // IconButton adını tooltip ile anlamsal düğüme verir.
            final data = tester.getSemantics(gearFinder).getSemanticsData();
            expect(data.tooltip, 'Düğün ayarları');
            expect(data.flagsCollection.isButton, isTrue);
          }
          semantics.dispose();
        });
      }
    }
  }

  group('AC-5.6 ölçü ve renkler', () {
    testWidgets('AC-5.13 yığılmış çubuğun parçaları 8 dp ve orantılı', (
      tester,
    ) async {
      await openPlan(tester, prepare: fillAll, size: const Size(412, 1400));
      final bar = tester.getRect(find.byType(StackedBar));
      final parts = [
        for (final e
            in find
                .descendant(
                  of: find.byType(StackedBar),
                  matching: find.byType(ColoredBox),
                )
                .evaluate())
          tester.getRect(find.byWidget(e.widget)),
      ];
      expect(parts, hasLength(3));
      for (final r in parts) {
        expect(r.height, 8);
      }
      // fillAll: 64 geliyor, 44 bekliyor, 12 gelmiyor.
      expect(parts[0].width, moreOrLessEquals(bar.width * 64 / 120));
      expect(parts[1].width, moreOrLessEquals(bar.width * 44 / 120));
      expect(parts[2].width, moreOrLessEquals(bar.width * 12 / 120));
      expect(parts[0].left, moreOrLessEquals(bar.left));
      expect(parts[2].right, moreOrLessEquals(bar.right));
    });

    testWidgets('kart, çubuk, şerit ve parça renkleri', (tester) async {
      await openPlan(tester, prepare: fillAll, size: const Size(412, 1400));
      final budgetCard = _card('Bütçe');
      final d = _cardDecoration(tester, budgetCard);
      expect(d.borderRadius, BorderRadius.circular(16));
      expect(d.border, Border.all(color: const Color(0xffece3e6)));
      expect(d.color, Colors.white);
      expect(
        find.descendant(
          of: budgetCard,
          matching: find.byWidgetPredicate(
            (w) => w is Padding && w.padding == const EdgeInsets.all(12),
          ),
        ),
        findsOneWidget,
      );
      expect(tester.getSize(find.byType(PlanBar)).height, 8);
      expect(tester.getSize(find.byType(StackedBar)).height, 8);
      expect(
        tester.widget<PlanBar>(find.byType(PlanBar)).color,
        const Color(0xff652e42),
      );
      final segments = tester
          .widgetList<ColoredBox>(
            find.descendant(
              of: find.byType(StackedBar),
              matching: find.byType(ColoredBox),
            ),
          )
          .map((b) => b.color)
          .toList();
      expect(segments, const [
        Color(0xff3b6d11),
        Color(0xffd9cfd2),
        Color(0xffc98a8a),
      ]);
      final next = _card('Sıradaki iş');
      expect(
        _cardDecoration(tester, next).border,
        Border.all(color: const Color(0xffe6d3b3)),
      );
      expect(
        (_cardDecoration(tester, next).gradient! as LinearGradient).colors,
        const [Color(0xfffffbf4), Colors.white],
      );
      expect(_stripColor(tester, next), const Color(0xffb88b4c));
      expect(
        tester
            .getSize(
              find.descendant(of: next, matching: find.byType(Positioned)),
            )
            .width,
        3,
      );
    });

    testWidgets('gecikmede şerit ve çizgi kırmızı; aşım çubuğu', (
      tester,
    ) async {
      await openPlan(
        tester,
        size: const Size(412, 1400),
        prepare: (p) {
          fillAll(p, lateDue: '2027-01-08');
          p.budgets.expenses.initial = values([expense('e1', 32400000)]);
        },
      );
      final next = _card('Sıradaki iş');
      expect(
        _cardDecoration(tester, next).border,
        Border.all(color: const Color(0xffebc9c9)),
      );
      expect(_stripColor(tester, next), const Color(0xffa32d2d));
      expect(
        tester.widget<PlanBar>(find.byType(PlanBar)).color,
        const Color(0xffa32d2d),
      );
    });

    testWidgets('yer tutucular 92, 84, 84 ve 56 dp', (tester) async {
      await openPlan(tester, prepare: (p) => p.holdAll());
      final heights = [
        for (final box in tester.widgetList<SkeletonBox>(
          find.byType(SkeletonBox),
        ))
          (box.height, box.radius),
      ];
      expect(heights, const [
        (92.0, 16.0),
        (84.0, 16.0),
        (84.0, 16.0),
        (56.0, 16.0),
      ]);
    });

    testWidgets('Yakında etiketi', (tester) async {
      await openPlan(tester, sections: null);
      final chip = find.byType(SoonChip).first;
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: chip, matching: find.byType(DecoratedBox)),
      );
      expect((box.decoration as BoxDecoration).color, const Color(0xffefeaec));
      final text = tester.widget<Text>(
        find.descendant(of: chip, matching: find.text('Yakında')),
      );
      expect(text.style!.fontSize, 12);
      expect(text.style!.color, const Color(0xff6b6266));
      // Yakında kartının simgesi soluk renkte.
      final icon = tester.widget<Icon>(find.byIcon(Icons.checklist_outlined));
      expect(icon.color, const Color(0xffb9aeb2));
    });

    testWidgets('dişli 24 dp, sağında 4 dp', (tester) async {
      await openPlan(tester);
      final icon = tester.widget<Icon>(find.byIcon(Icons.settings_outlined));
      expect(icon.size, 24);
      final button = find.widgetWithIcon(IconButton, Icons.settings_outlined);
      final right = tester.getTopRight(button).dx;
      expect(tester.getSize(find.byType(AppBar)).width - right, 4);
      expect(tester.getSize(button), const Size(48, 48));
    });
  });
}
