import 'package:dugunplan/core/model/enums.dart';
import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/budget/domain/budget.dart';
import 'package:dugunplan/features/budget/domain/expense.dart';
import 'package:dugunplan/features/budget/presentation/budget_screen.dart';
import 'package:dugunplan/features/budget/presentation/expense_form_screen.dart';
import 'package:dugunplan/features/budget/presentation/widgets/piggy_bank.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/organizer_panel_screen.dart';
import 'package:dugunplan/features/plan/presentation/plan_links.dart';
import 'package:flutter/material.dart';

import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import '../events/fakes.dart';
import '../plan/fakes.dart';
import 'budget_helpers.dart';

const _nb = '\u00A0';
const _pending = 'Sunucuya gönderilmeyi bekliyor';
const _archivedNote = 'Bu düğün arşivlendi. Bütçe yalnız görüntülenebilir.';

String tl(String amount) => '$amount$_nb₺';

Finder _button<T extends Widget>(String text) => find.widgetWithText(T, text);

Finder get _changeTarget => find.text('Hedefi değiştir');

Future<void> _emitBoth(
  BudgetSetup b, {
  SyncedDoc<Budget>? budgetDoc,
  List<Synced<Expense>> items = const [],
  bool cache = false,
}) async {
  b.budgets.budgets.emit(budgetDoc ?? sdoc<Budget>(null, cache: cache));
  b.budgets.expenses.emit(slist(items, cache: cache));
}

void main() {
  group('AC-6.4 S07 bağlantısı', () {
    testWidgets('S07 Bütçe kartı rakamları gösterir ve çiftte S08\'i açar', (
      tester,
    ) async {
      await openBudgetPage(tester, planOnly: true, prepare: fillBudget);
      expect(find.text('${tl('186.000')} / ${tl('300.000')}'), findsOneWidget);
      // P-7.9: Katılım P07'de, P-8.9: Masa düzeni P08'de açıldı; Sıradaki
      // iş kalır.
      expect(find.text('Yakında'), findsOneWidget);
      await tester.tap(find.text('Bütçe'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/dugunler/d1/butce');
      expect(find.byType(BudgetScreen), findsOneWidget);
    });

    testWidgets('organizatörde S08 kendi yolunda açılır', (tester) async {
      await openBudgetPage(
        tester,
        role: UserRole.organizer,
        planOnly: true,
        prepare: fillBudget,
      );
      await tester.tap(find.text('Bütçe'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/organizator/d1/butce');
      expect(find.byType(BudgetScreen), findsOneWidget);
    });

    testWidgets('S07\'deki Hedef belirle S08\'i açar', (tester) async {
      await openBudgetPage(tester, planOnly: true);
      await tester.tap(find.text('Hedef belirle'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/dugunler/d1/butce');
    });

    testWidgets('rol yokken açıcı bir şey yapmaz', (tester) async {
      await pumpApp(tester, auth: FakeAuthRepository());
      final before = locationOf(tester);
      openBudget(tester.element(find.byType(Navigator).first), 'd1');
      await tester.pumpAndSettle();
      expect(locationOf(tester), before);
      expect(find.byType(BudgetScreen), findsNothing);
    });

    test('varsayılan harita Bütçe, Katılım ve Masa düzenini içerir', () {
      expect(defaultPlanLinks.keys, [
        PlanSection.budget,
        PlanSection.guests,
        PlanSection.tables,
      ]);
    });
  });

  group('AC-6.6 yükleme ve hata', () {
    testWidgets('yer tutucu, etiketi ve sunucu görüntüsüyle gösterilme', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final b = await openBudgetPage(
        tester,
        prepare: (b) {
          b.budgets.budgets.initial = null;
          b.budgets.expenses.initial = null;
        },
      );
      expect(find.bySemanticsLabel('Bütçe yükleniyor'), findsOneWidget);
      b.budgets.budgets.emit(sdoc(budget(30000000)));
      await tester.pumpAndSettle();
      // İki akıştan da sunucu görüntüsü gerekir.
      expect(find.bySemanticsLabel('Bütçe yükleniyor'), findsOneWidget);
      b.budgets.expenses.emit(values<Expense>(const []));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Bütçe yükleniyor'), findsNothing);
      expect(find.text('${tl('0')} / ${tl('300.000')}'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('önbellekten boş görüntü yer tutucuyu değiştirmez; dolu '
        'görüntü hemen gösterilir', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openBudgetPage(
        tester,
        prepare: (b) {
          b.budgets.budgets.initial = null;
          b.budgets.expenses.initial = null;
        },
      );
      await _emitBoth(b, cache: true);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Bütçe yükleniyor'), findsOneWidget);
      b.budgets.expenses.emit(values([gider('e1', 500)], cache: true));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Bütçe yükleniyor'), findsNothing);
      expect(find.text('${tl('500')} harcandı'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('düğün belgesi gelmeden içerik gösterilmez', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openBudgetPage(tester, noDoc: true, prepare: fillBudget);
      expect(find.bySemanticsLabel('Bütçe yükleniyor'), findsOneWidget);
      expect(fab, findsNothing);
      b.events.emitDoc(docOf(b.event, cache: true));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Bütçe yükleniyor'), findsNothing);
      expect(fab, findsOneWidget);
      semantics.dispose();
    });

    testWidgets('10 saniyede network hatası; sonradan gelen görüntü yerini '
        'alır', (tester) async {
      final b = await openBudgetPage(
        tester,
        settle: false,
        prepare: (b) {
          b.budgets.budgets.initial = null;
          b.budgets.expenses.initial = null;
        },
      );
      const network = 'Bütçe yüklenemedi. Bağlantını kontrol edip tekrar dene.';
      await tester.pump(const Duration(milliseconds: 9800));
      expect(find.text(network), findsNothing);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text(network), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off), findsOneWidget);
      await _emitBoth(b, budgetDoc: sdoc(budget(100000)));
      await tester.pumpAndSettle();
      expect(find.text(network), findsNothing);
      expect(find.text('${tl('0')} / ${tl('1.000')}'), findsOneWidget);
    });

    for (final (failure, text) in [
      (
        DataFailure.network,
        'Bütçe yüklenemedi. Bağlantını kontrol edip tekrar dene.',
      ),
      (
        DataFailure.permissionDenied,
        'Bütçe yüklenemedi. Bu bölümü görme yetkin yok.',
      ),
      (DataFailure.unknown, 'Bütçe yüklenemedi. Bir sorun oluştu.'),
    ]) {
      testWidgets('hata metni: ${failure.name}', (tester) async {
        final b = await openBudgetPage(
          tester,
          prepare: (b) => b.budgets.expenses.initial = null,
        );
        b.budgets.expenses.fail(failure);
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
        expect(_button<OutlinedButton>('Tekrar dene'), findsOneWidget);
        expect(fab, findsNothing);
      });
    }

    testWidgets('Tekrar dene yalnız bütçe aboneliklerini yeniden kurar', (
      tester,
    ) async {
      final b = await openBudgetPage(
        tester,
        prepare: (b) => b.budgets.expenses.initial = null,
      );
      // S07 ve S08 birer kez dinler.
      expect(b.budgets.budgets.listenCount(), 2);
      final docWatches = b.events.watched.where((k) => k == 'event:d1').length;
      b.budgets.expenses.fail(DataFailure.network);
      await tester.pumpAndSettle();
      b.budgets.expenses.initial = values([gider('e1', 500)]);
      await tester.tap(_button<OutlinedButton>('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(b.budgets.budgets.listenCount(), 3);
      expect(b.budgets.expenses.listenCount(), 3);
      expect(b.events.watched.where((k) => k == 'event:d1').length, docWatches);
      expect(find.text('${tl('500')} harcandı'), findsOneWidget);
    });

    testWidgets('düğün belgesinde network hatası "Düğün yüklenemedi." verir; '
        'Tekrar dene her şeyi yeniden kurar', (tester) async {
      final b = await openBudgetPage(tester, prepare: fillBudget);
      b.events.failDoc(const EventException(EventFailure.network));
      await tester.pumpAndSettle();
      expect(find.text('Düğün yüklenemedi.'), findsOneWidget);
      expect(fab, findsNothing);
      final listens = b.budgets.expenses.listenCount();
      await tester.tap(_button<FilledButton>('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('Düğün yüklenemedi.'), findsNothing);
      expect(b.budgets.expenses.listenCount(), listens + 1);
      expect(find.text('${tl('186.000')} / ${tl('300.000')}'), findsOneWidget);
    });

    testWidgets('permission-denied sayfayı kapatır', (tester) async {
      final b = await openBudgetPage(tester, prepare: fillBudget);
      b.events.failDoc(const EventException(EventFailure.permissionDenied));
      await tester.pumpAndSettle();
      expect(find.byType(BudgetScreen), findsNothing);
      expect(find.byType(EventsScreen), findsOneWidget);
    });

    testWidgets('sunucudan "belge yok" organizatörde panele döndürür', (
      tester,
    ) async {
      final b = await openBudgetPage(
        tester,
        role: UserRole.organizer,
        prepare: fillBudget,
      );
      b.events.emitDoc(docOf(null));
      await tester.pumpAndSettle();
      expect(find.byType(BudgetScreen), findsNothing);
      expect(find.byType(OrganizerPanelScreen), findsOneWidget);
    });
  });

  group('AC-6.6 durumlar', () {
    testWidgets('boş ve hedefsiz: kumbara, metin ve iki düğme', (tester) async {
      await openBudgetPage(tester);
      expect(find.byType(PiggyBank), findsOneWidget);
      expect(find.text('Henüz gider yok'), findsOneWidget);
      expect(
        find.text(
          'Hedefini belirle; harcamaları ekledikçe paranın nereye gittiğini '
          'burada gör.',
        ),
        findsOneWidget,
      );
      expect(_button<FilledButton>('Hedef belirle'), findsOneWidget);
      expect(_button<OutlinedButton>('Gider ekle'), findsOneWidget);
      expect(fab, findsNothing);
      await tester.tap(_button<OutlinedButton>('Gider ekle'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/dugunler/d1/butce/yeni');
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
    });

    testWidgets('arşivde boş görünüm düğmesizdir', (tester) async {
      await openBudgetPage(tester, event: wedding(archived: true));
      expect(find.text(_archivedNote), findsOneWidget);
      expect(find.text('Bu düğün için gider kaydedilmedi.'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(fab, findsNothing);
    });

    testWidgets('hedef var, gider yok', (tester) async {
      await openBudgetPage(
        tester,
        prepare: (b) => b.budgets.budgets.initial = sdoc(budget(30000000)),
      );
      expect(find.text('${tl('0')} / ${tl('300.000')}'), findsOneWidget);
      expect(find.text('%0 harcandı'), findsOneWidget);
      expect(
        find.text('Henüz gider yok. İlk giderini ekleyerek başla.'),
        findsOneWidget,
      );
      expect(_changeTarget, findsOneWidget);
      expect(fab, findsOneWidget);
      expect(find.byType(PiggyBank), findsNothing);
    });

    testWidgets('hedef var, gider yok, arşivli', (tester) async {
      await openBudgetPage(
        tester,
        event: wedding(archived: true),
        prepare: (b) => b.budgets.budgets.initial = sdoc(budget(30000000)),
      );
      expect(find.text('Henüz gider yok.'), findsOneWidget);
      expect(_changeTarget, findsNothing);
      expect(fab, findsNothing);
    });

    testWidgets('hedef yok, gider var', (tester) async {
      await openBudgetPage(
        tester,
        prepare: (b) => fillBudget(b, targetLira: null),
      );
      expect(find.text('${tl('186.000')} harcandı'), findsOneWidget);
      expect(
        find.text('Hedef belirlenmediği için oran gösterilmez.'),
        findsOneWidget,
      );
      // P-6.12: koyu özet kartında beyaz hap düğme.
      expect(_button<FilledButton>('Hedef belirle'), findsOneWidget);
      expect(_changeTarget, findsNothing);
      expect(fab, findsOneWidget);
    });

    testWidgets('hedef yok ve yalnız bekleyen gider: 0 ₺ harcandı', (
      tester,
    ) async {
      await openBudgetPage(
        tester,
        prepare: (b) => b.budgets.expenses.initial = slist([
          s(gider('e1', 500), pending: true),
        ]),
      );
      expect(find.text('${tl('0')} harcandı'), findsOneWidget);
      expect(find.text(_pending), findsOneWidget);
      expect(find.byType(PiggyBank), findsNothing);
    });

    testWidgets('%62 ve kalan', (tester) async {
      final semantics = tester.ensureSemantics();
      await openBudgetPage(tester, prepare: fillBudget);
      expect(find.text('${tl('186.000')} / ${tl('300.000')}'), findsOneWidget);
      expect(find.text('%62 harcandı'), findsOneWidget);
      expect(find.text('${tl('114.000')} kaldı'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          '${tl('186.000')} harcandı, hedef ${tl('300.000')}, yüzde 62, '
          '${tl('114.000')} kaldı',
        ),
        findsOneWidget,
      );
      expect(find.text('Giderler'), findsNothing); // Text.rich içinde
      expect(find.text('Giderler · 7'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('aşım', (tester) async {
      await openBudgetPage(
        tester,
        prepare: (b) => fillBudget(b, targetLira: 100000),
      );
      expect(find.text('Bütçe ${tl('86.000')} aşıldı'), findsOneWidget);
      expect(find.text('%186'), findsOneWidget);
    });

    testWidgets('hedef kaydedilirken özet kartında bekleme etiketi', (
      tester,
    ) async {
      await openBudgetPage(
        tester,
        prepare: (b) =>
            b.budgets.budgets.initial = sdoc(budget(30000000), pending: true),
      );
      expect(find.text(_pending), findsOneWidget);
    });
  });

  group('AC-6.6 kategoriler ve süzgeç', () {
    testWidgets('sıra, yüzdeler ve ipucu', (tester) async {
      final semantics = tester.ensureSemantics();
      await openBudgetPage(tester, prepare: fillBudget);
      final labels = [
        'Mekân, ${tl('60.000')}, yüzde 32',
        'Yemek, ${tl('45.000')}, yüzde 24',
        'Fotoğraf, ${tl('32.000')}, yüzde 17',
        'Müzik, ${tl('28.000')}, yüzde 15',
        'Kıyafet, ${tl('12.000')}, yüzde 6',
        'Çiçek, ${tl('4.500')}, yüzde 2',
        'Davetiye, ${tl('4.500')}, yüzde 2',
      ];
      // Okuma sırası: yukarıdan aşağı, aynı satırda soldan sağa (P-6.13).
      var last = const Offset(-1, -1);
      for (final label in labels) {
        final finder = find.bySemanticsLabel(label);
        expect(finder, findsOneWidget, reason: label);
        final at = tester.getTopLeft(finder);
        expect(
          at.dy > last.dy || (at.dy == last.dy && at.dx > last.dx),
          isTrue,
          reason: label,
        );
        last = at;
      }
      expect(
        find.text('Kategoriye dokununca yalnız onun giderleri listelenir.'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('tek kategoride ipucu yoktur', (tester) async {
      await openBudgetPage(
        tester,
        prepare: (b) => b.budgets.expenses.initial = values([gider('e1', 100)]),
      );
      expect(
        find.text('Kategoriye dokununca yalnız onun giderleri listelenir.'),
        findsNothing,
      );
    });

    testWidgets('seçme, aynı satırla ve etiketle kaldırma', (tester) async {
      final semantics = tester.ensureSemantics();
      await openBudgetPage(tester, prepare: fillBudget);
      final yemek = find.bySemanticsLabel('Yemek, ${tl('45.000')}, yüzde 24');
      await tester.tap(yemek);
      await tester.pumpAndSettle();
      expect(find.text('Akşam yemeği'), findsOneWidget);
      expect(find.text('Kır bahçesi'), findsNothing);
      expect(find.bySemanticsLabel('Süzgeci kaldır: Yemek'), findsOneWidget);
      expect(find.text('Giderler · 7'), findsNothing);
      expect(
        find.text('Kategoriye dokununca yalnız onun giderleri listelenir.'),
        findsNothing,
      );
      final row = tester.getSemantics(yemek);
      expect(
        row.getSemanticsData().flagsCollection.isSelected,
        Tristate.isTrue,
      );
      await tester.tap(yemek);
      await tester.pumpAndSettle();
      expect(find.text('Kır bahçesi'), findsOneWidget);
      expect(find.bySemanticsLabel('Süzgeci kaldır: Yemek'), findsNothing);

      await tester.tap(yemek);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Süzgeci kaldır: Yemek'));
      await tester.pumpAndSettle();
      expect(find.text('Kır bahçesi'), findsOneWidget);
      expect(find.text('Giderler · 7'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('seçili kategorinin onaylı gideri kalmayınca süzgeç kalkar', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final b = await openBudgetPage(tester, prepare: fillBudget);
      await tester.tap(
        find.bySemanticsLabel('Yemek, ${tl('45.000')}, yüzde 24'),
      );
      await tester.pumpAndSettle();
      b.budgets.expenses.emit(
        values(
          fullExpenses()
              .where((e) => e.category != ServiceCategory.catering)
              .toList(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Süzgeci kaldır: Yemek'), findsNothing);
      expect(find.text('Kır bahçesi'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('AC-6.6 bekleyen gider', () {
    testWidgets('listede etiketle görünür, toplamlara ve halkaya katılmaz', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openBudgetPage(
        tester,
        prepare: (b) {
          b.budgets.budgets.initial = sdoc(budget(30000000));
          b.budgets.expenses.initial = slist([
            s(gider('e1', 60000, note: 'Kır bahçesi')),
            s(
              gider('e2', 45000, category: ServiceCategory.catering),
              pending: true,
            ),
          ]);
        },
      );
      expect(find.text('${tl('60.000')} / ${tl('300.000')}'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Mekân, ${tl('60.000')}, yüzde 100'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp(r'^Yemek, .*yüzde')), findsNothing);
      expect(
        find.bySemanticsLabel('Yemek, Yemek, ${tl('45.000')}, $_pending'),
        findsOneWidget,
      );
      expect(find.text(_pending), findsOneWidget);
      expect(find.text('Giderler · 2'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('AC-6.6 roller ve arşiv', () {
    testWidgets('organizatörde düğmeler ve düzenleme çiftle aynı', (
      tester,
    ) async {
      await openBudgetPage(
        tester,
        role: UserRole.organizer,
        prepare: fillBudget,
      );
      expect(fab, findsOneWidget);
      expect(_changeTarget, findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsNWidgets(7));
      await tester.tap(find.text('Kır bahçesi'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/organizator/d1/butce/e1');
      expect(find.text('Gideri düzenle'), findsOneWidget);
    });

    testWidgets('yüzen düğme yeni gideri açar', (tester) async {
      await openBudgetPage(tester, prepare: fillBudget);
      await tester.tap(fab);
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/dugunler/d1/butce/yeni');
      expect(find.text('Gider ekle'), findsWidgets);
    });

    testWidgets('arşivde not var; yüzen düğme, Hedefi değiştir ve ok yok; '
        'satırlar dokunulamaz; süzgeç çalışır', (tester) async {
      final semantics = tester.ensureSemantics();
      await openBudgetPage(
        tester,
        event: wedding(archived: true),
        prepare: fillBudget,
      );
      expect(find.text(_archivedNote), findsOneWidget);
      expect(fab, findsNothing);
      expect(_changeTarget, findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
      await tester.tap(find.text('Kır bahçesi'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/dugunler/d1/butce');
      await tester.tap(
        find.bySemanticsLabel('Yemek, ${tl('45.000')}, yüzde 24'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kır bahçesi'), findsNothing);
      semantics.dispose();
    });

    testWidgets('açıkken arşivlenince yazma düğmeleri kalkar', (tester) async {
      final b = await openBudgetPage(tester, prepare: fillBudget);
      expect(fab, findsOneWidget);
      b.events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(fab, findsNothing);
      expect(find.text(_archivedNote), findsOneWidget);
    });
  });

  group('AC-6.7 hedef kutusu', () {
    Finder amountField() => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );

    testWidgets('dört hata metni; yazdıkça güncellenir', (tester) async {
      final b = await openBudgetPage(tester);
      await tester.tap(_button<FilledButton>('Hedef belirle'));
      await tester.pumpAndSettle();
      expect(find.text('Bütçe hedefi'), findsOneWidget);
      expect(
        find.text(
          'Düğün için harcamayı planladığın toplam tutar. İstediğin zaman '
          'değiştirebilirsin.',
        ),
        findsOneWidget,
      );
      expect(find.text('Tutarı yaz.'), findsNothing);
      await tester.tap(find.text('Kaydet'));
      await tester.pump();
      expect(find.text('Tutarı yaz.'), findsOneWidget);
      await tester.enterText(amountField(), '1.25');
      await tester.pump();
      expect(
        find.text('Tutarı 1.250 veya 1.250,50 biçiminde yaz.'),
        findsOneWidget,
      );
      await tester.enterText(amountField(), '0');
      await tester.pump();
      expect(find.text('Tutar 0\'dan büyük olmalı.'), findsOneWidget);
      await tester.enterText(amountField(), '100.000.001');
      await tester.pump();
      expect(
        find.text('Tutar en fazla 100.000.000 ₺ olabilir.'),
        findsOneWidget,
      );
      expect(b.budgets.writes, isEmpty);
    });

    testWidgets('kaydetme: Kaydediliyor, dışına dokunma ve geri tuşu '
        'kapatmaz, onayda kapanır', (tester) async {
      final b = await openBudgetPage(tester);
      await tester.tap(_button<FilledButton>('Hedef belirle'));
      await tester.pumpAndSettle();
      await tester.enterText(amountField(), '250.000');
      await tester.tap(find.text('Kaydet'));
      await tester.pump();
      expect(b.budgets.writes.length, 1);
      expect(b.budgets.lastWrite.kind, 'setTarget');
      expect(b.budgets.lastWrite.args, ('d1', 25000000));
      expect(find.text('Kaydediliyor'), findsOneWidget);
      await tester.tap(find.text('Kaydediliyor'));
      await tester.tap(find.text('Vazgeç'));
      await tester.pump();
      expect(b.budgets.writes.length, 1);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      b.budgets.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('ilk değer ve 10 saniyede kapanma', (tester) async {
      final b = await openBudgetPage(tester, prepare: fillBudget);
      await tester.tap(_changeTarget);
      await tester.pumpAndSettle();
      final field = tester.widget<TextFormField>(amountField());
      expect(field.controller!.text, '300.000');
      await tester.enterText(amountField(), '320.000');
      await tester.tap(find.text('Kaydet'));
      await tester.pump(const Duration(seconds: 9));
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(b.budgets.lastWrite.args, ('d1', 32000000));
    });

    testWidgets('hata kutusu; kutu açık kalır ve yeniden denenebilir', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, prepare: fillBudget);
      await tester.tap(_changeTarget);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet'));
      await tester.pump();
      b.budgets.lastWrite.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(find.text('Bu işlem için yetkin yok.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('Kaydet'));
      await tester.pump();
      expect(b.budgets.writes.length, 2);
      b.budgets.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Vazgeç ve işlem yokken geri tuşu yazmadan kapatır', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, prepare: fillBudget);
      await tester.tap(_changeTarget);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(_changeTarget);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
      expect(b.budgets.writes, isEmpty);
    });
  });
}
