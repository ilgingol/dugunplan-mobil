import 'dart:ui' show CheckedState;

import 'package:dugunplan/core/model/enums.dart';
import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/budget/domain/expense.dart';
import 'package:dugunplan/features/budget/presentation/budget_screen.dart';
import 'package:dugunplan/features/budget/presentation/expense_form_screen.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import '../events/fakes.dart';
import '../plan/fakes.dart';
import 'budget_helpers.dart';

const _nb = '\u00A0';

Finder get _save => find.widgetWithText(FilledButton, 'Kaydet');
Finder get _saving => find.widgetWithText(FilledButton, 'Kaydediliyor');
Finder get _delete => find.widgetWithText(TextButton, 'Gideri sil');
Finder get _closeButton => find.byTooltip('Kapat');

Finder _tile(String name) => find.bySemanticsLabel(name);

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<ButtonStyleButton>(button).onPressed != null;

bool _closeEnabled(WidgetTester tester) =>
    tester
        .widget<IconButton>(
          find.ancestor(of: _closeButton, matching: find.byType(IconButton)),
        )
        .onPressed !=
    null;

Future<void> _pickVenue(WidgetTester tester) async {
  await tester.tap(find.text('Mekân'));
  await tester.pump();
}

void main() {
  group('AC-6.8 yeni gider', () {
    testWidgets('başlık, alanlar, yardım metni; silme düğmesi yok', (
      tester,
    ) async {
      await openBudgetPage(tester, open: 'new');
      expect(find.text('Gider ekle'), findsOneWidget);
      expect(find.text('Kategori'), findsOneWidget);
      for (final name in [
        'Mekân',
        'Yemek',
        'Fotoğraf',
        'Müzik',
        'Kıyafet',
        'Çiçek',
        'Davetiye',
        'Diğer',
      ]) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      expect(field('Tutar'), findsOneWidget);
      expect(field('Not (isteğe bağlı)'), findsOneWidget);
      expect(
        find.text('Tutar 0\'dan büyük olmalı; kuruş yazılabilir (1.234,50).'),
        findsOneWidget,
      );
      expect(_delete, findsNothing);
      expect(find.byType(FormCard), findsNothing);
    });

    testWidgets('Kategori seç ve tutar hataları ilk gönderimde çıkar, '
        'yazdıkça güncellenir', (tester) async {
      final b = await openBudgetPage(tester, open: 'new');
      expect(find.text('Kategori seç.'), findsNothing);
      await tester.tap(_save);
      await tester.pump();
      expect(find.text('Kategori seç.'), findsOneWidget);
      expect(find.text('Tutarı yaz.'), findsOneWidget);
      await _pickVenue(tester);
      expect(find.text('Kategori seç.'), findsNothing);
      await tester.enterText(field('Tutar'), '12,345');
      await tester.pump();
      expect(
        find.text('Tutarı 1.250 veya 1.250,50 biçiminde yaz.'),
        findsOneWidget,
      );
      await tester.enterText(field('Tutar'), '0,00');
      await tester.pump();
      expect(find.text('Tutar 0\'dan büyük olmalı.'), findsOneWidget);
      await tester.enterText(field('Tutar'), '1000000000');
      await tester.pump();
      expect(
        find.text('Tutar en fazla 100.000.000 ₺ olabilir.'),
        findsOneWidget,
      );
      expect(b.budgets.writes, isEmpty);
    });

    testWidgets('kategori kutusu tek seçimli grup', (tester) async {
      final semantics = tester.ensureSemantics();
      await openBudgetPage(tester, open: 'new');
      await tester.tap(find.text('Yemek'));
      await tester.pump();
      final yemek = tester.getSemantics(_tile('Yemek')).getSemanticsData();
      expect(yemek.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(yemek.flagsCollection.isChecked, CheckedState.isTrue);
      final mekan = tester.getSemantics(_tile('Mekân')).getSemanticsData();
      expect(mekan.flagsCollection.isChecked, CheckedState.isFalse);
      semantics.dispose();
    });

    testWidgets('not sayacı ve 200 sınırı', (tester) async {
      await openBudgetPage(tester, open: 'new');
      expect(find.text('0/200'), findsOneWidget);
      await tester.enterText(field('Not (isteğe bağlı)'), 'a' * 250);
      await tester.pump();
      expect(fieldText(tester, 'Not (isteğe bağlı)').length, 200);
      expect(find.text('200/200'), findsOneWidget);
    });

    testWidgets('kırpılmış not, tek kimlik; onayda S08\'e dönüş', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, open: 'new');
      await _pickVenue(tester);
      await tester.enterText(field('Tutar'), '1.234,50');
      await tester.enterText(field('Not (isteğe bağlı)'), '  Kına gecesi  ');
      await tester.tap(_save);
      await tester.pump();
      expect(b.budgets.writes.length, 1);
      final saved = b.budgets.lastWrite.args as Expense;
      expect(saved.id, 'g1');
      expect(saved.eventId, 'd1');
      expect(saved.category, ServiceCategory.venue);
      expect(saved.amountKurus, 123450);
      expect(saved.note, 'Kına gecesi');
      expect(_saving, findsOneWidget);
      b.budgets.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
      expect(locationOf(tester), '/dugunler/d1/butce');
    });

    testWidgets('boş not yazılmaz; hata sonrası aynı kimlik, girilenler '
        'korunur', (tester) async {
      final b = await openBudgetPage(tester, open: 'new');
      await _pickVenue(tester);
      await tester.enterText(field('Tutar'), '500');
      await tester.enterText(field('Not (isteğe bağlı)'), '   ');
      await tester.tap(_save);
      await tester.pump();
      final first = b.budgets.lastWrite.args as Expense;
      expect(first.note, isNull);
      expect(first.toMap().containsKey('note'), isFalse);
      b.budgets.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      expect(fieldText(tester, 'Tutar'), '500');
      await tester.tap(_save);
      await tester.pump();
      expect(b.budgets.writes.length, 2);
      expect((b.budgets.lastWrite.args as Expense).id, first.id);
      b.budgets.lastWrite.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(find.text('Bu işlem için yetkin yok.'), findsOneWidget);
      await tester.tap(_save);
      await tester.pump();
      b.budgets.lastWrite.fail(DataFailure.unknown);
      await tester.pumpAndSettle();
      expect(find.text('Bir sorun oluştu. Tekrar dene.'), findsOneWidget);
    });

    testWidgets('10 saniyede onaysız da S08\'e dönülür', (tester) async {
      await openBudgetPage(tester, open: 'new');
      await _pickVenue(tester);
      await tester.enterText(field('Tutar'), '500');
      await tester.tap(_save);
      await tester.pump(const Duration(milliseconds: 9900));
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
    });

    testWidgets('işlem sürerken düğmeler devre dışı, alanlar düzenlenebilir; '
        'iki hızlı dokunuş tek yazma', (tester) async {
      final b = await openBudgetPage(tester, open: 'new');
      await _pickVenue(tester);
      await tester.enterText(field('Tutar'), '500');
      await tester.tap(_save);
      await tester.tap(_save, warnIfMissed: false);
      await tester.pump();
      expect(b.budgets.writes.length, 1);
      expect(_enabled(tester, _saving), isFalse);
      expect(_closeEnabled(tester), isFalse);
      await tester.enterText(field('Not (isteğe bağlı)'), 'Yeni not');
      await tester.pump();
      expect(fieldText(tester, 'Not (isteğe bağlı)'), 'Yeni not');
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
    });

    testWidgets('Kapat kaydetmeden kapatır', (tester) async {
      final b = await openBudgetPage(tester, open: 'new');
      await _pickVenue(tester);
      await tester.tap(_closeButton);
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
      expect(b.budgets.writes, isEmpty);
    });
  });

  group('AC-6.8 düzenleme', () {
    void prepare(BudgetSetup b) {
      b.budgets.expenses.initial = values([
        gider('e1', 60000, note: 'Kır bahçesi'),
        gider('e2', 500, category: ServiceCategory.music),
      ]);
    }

    testWidgets('ilk değerler; Kaydet yalnız değişiklikte etkin', (
      tester,
    ) async {
      await openBudgetPage(tester, open: 'e1', prepare: prepare);
      expect(find.text('Gideri düzenle'), findsOneWidget);
      expect(fieldText(tester, 'Tutar'), '60.000');
      expect(fieldText(tester, 'Not (isteğe bağlı)'), 'Kır bahçesi');
      expect(_enabled(tester, _save), isFalse);
      await tester.enterText(field('Tutar'), '60.000,00');
      await tester.pump();
      expect(_enabled(tester, _save), isFalse, reason: 'aynı kuruş');
      await tester.enterText(field('Not (isteğe bağlı)'), ' Kır bahçesi ');
      await tester.pump();
      expect(_enabled(tester, _save), isFalse, reason: 'aynı kırpılmış not');
      await tester.tap(find.text('Yemek'));
      await tester.pump();
      expect(_enabled(tester, _save), isTrue);
      await tester.tap(find.text('Mekân'));
      await tester.pump();
      expect(_enabled(tester, _save), isFalse);
      await tester.enterText(field('Tutar'), '61.000');
      await tester.pump();
      expect(_enabled(tester, _save), isTrue);
    });

    testWidgets('not silinince alan yazılmaz; aynı kimlikle kaydedilir', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, open: 'e1', prepare: prepare);
      await tester.enterText(field('Not (isteğe bağlı)'), '');
      await tester.pump();
      await tester.tap(_save);
      await tester.pump();
      final saved = b.budgets.lastWrite.args as Expense;
      expect(saved.id, 'e1');
      expect(saved.note, isNull);
      expect(saved.toMap().containsKey('note'), isFalse);
      expect(saved.amountKurus, 6000000);
      b.budgets.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(BudgetScreen), findsOneWidget);
    });

    testWidgets('yer tutucu; önbellekten gelen giderle hemen dolar; '
        'sonraki görüntüler yazılanı değiştirmez', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openBudgetPage(
        tester,
        open: 'e1',
        prepare: (b) => b.budgets.expenses.initial = null,
      );
      expect(find.bySemanticsLabel('Gider yükleniyor'), findsOneWidget);
      b.budgets.expenses.emit(values<Expense>(const [], cache: true));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Gider yükleniyor'), findsOneWidget);
      b.budgets.expenses.emit(
        values([gider('e1', 700, note: 'Davul')], cache: true),
      );
      await tester.pumpAndSettle();
      expect(fieldText(tester, 'Tutar'), '700');
      await tester.enterText(field('Tutar'), '800');
      b.budgets.expenses.emit(values([gider('e1', 900, note: 'Davul')]));
      await tester.pumpAndSettle();
      expect(fieldText(tester, 'Tutar'), '800');
      semantics.dispose();
    });

    testWidgets('gider bulunmadan akış hatası: hata metni ve Tekrar dene', (
      tester,
    ) async {
      final b = await openBudgetPage(
        tester,
        open: 'e1',
        prepare: (b) => b.budgets.expenses.initial = null,
      );
      b.budgets.expenses.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(
        find.text('Gider yüklenemedi. Bu bölümü görme yetkin yok.'),
        findsOneWidget,
      );
      b.budgets.expenses.initial = values([gider('e1', 700)]);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      expect(fieldText(tester, 'Tutar'), '700');
    });

    testWidgets('sunucuda gider yoksa sayfa kapanır', (tester) async {
      final b = await openBudgetPage(tester, open: 'e1', prepare: prepare);
      b.budgets.expenses.emit(values([gider('e2', 500)]));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
    });

    testWidgets('10 saniyede bulunamazsa sayfa kapanır', (tester) async {
      await openBudgetPage(
        tester,
        open: 'e9',
        settle: false,
        prepare: (b) => b.budgets.expenses.initial = values([
          gider('e1', 500),
        ], cache: true),
      );
      await tester.pump(const Duration(milliseconds: 9800));
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
    });
  });

  group('AC-6.8 silme', () {
    void prepare(BudgetSetup b) {
      b.budgets.expenses.initial = values([
        gider('e1', 28000, category: ServiceCategory.music, note: 'DJ'),
      ]);
    }

    testWidgets('onay metni; Vazgeç silmez', (tester) async {
      final b = await openBudgetPage(tester, open: 'e1', prepare: prepare);
      await tester.tap(_delete);
      await tester.pumpAndSettle();
      expect(find.text('Gideri sil?'), findsOneWidget);
      expect(
        find.text('“DJ” (28.000$_nb₺) silinecek. Bu işlem geri alınamaz.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(b.budgets.writes, isEmpty);
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
    });

    testWidgets('Sil: Siliniyor, düğmeler kapalı, onayda dönüş', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, open: 'e1', prepare: prepare);
      await tester.tap(_delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pump();
      expect(b.budgets.lastWrite.kind, 'delete');
      expect(b.budgets.lastWrite.args, 'e1');
      expect(find.text('Siliniyor'), findsOneWidget);
      expect(_closeEnabled(tester), isFalse);
      expect(_enabled(tester, _save), isFalse);
      // Silme yerelde görünür; sayfa onayı bekler.
      b.budgets.expenses.emit(values<Expense>(const []));
      await tester.pump();
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      b.budgets.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
    });

    testWidgets('silme hatası hata kutusunda; sayfa açık kalır', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, open: 'e1', prepare: prepare);
      await tester.tap(_delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pump();
      b.budgets.lastWrite.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(find.text('Bu işlem için yetkin yok.'), findsOneWidget);
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      expect(find.text('Gideri sil'), findsOneWidget);
    });
  });

  group('AC-6.8 düğün belgesi', () {
    testWidgets('arşivlenince sayfa kapanır', (tester) async {
      final b = await openBudgetPage(tester, open: 'new');
      b.events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(BudgetScreen), findsOneWidget);
    });

    testWidgets('network hatasında "Düğün yüklenemedi." görünümü', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, open: 'new');
      b.events.failDoc(const EventException(EventFailure.network));
      await tester.pumpAndSettle();
      expect(find.text('Düğün yüklenemedi.'), findsOneWidget);
    });

    testWidgets('permission-denied başlangıç sayfasına döndürür', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, open: 'new');
      b.events.failDoc(const EventException(EventFailure.permissionDenied));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(EventsScreen), findsOneWidget);
    });

    testWidgets('SnackBar kullanılmaz', (tester) async {
      final b = await openBudgetPage(tester, open: 'new');
      await _pickVenue(tester);
      await tester.enterText(field('Tutar'), '500');
      await tester.tap(_save);
      await tester.pump();
      b.budgets.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
