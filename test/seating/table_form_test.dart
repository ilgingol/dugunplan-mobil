import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:dugunplan/features/seating/presentation/seating_screen.dart';
import 'package:dugunplan/features/seating/presentation/table_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import '../plan/fakes.dart';
import 'seating_helpers.dart';

Finder get _save => find.widgetWithText(FilledButton, 'Kaydet');
Finder get _delete => find.widgetWithText(TextButton, 'Masayı sil');
Finder get _label => find.byType(TextField).first;

TextEditingController _labelController(WidgetTester tester) =>
    tester.widget<TextField>(_label).controller!;

int _capacity(WidgetTester tester) =>
    tester.widget<CapacityStepper>(find.byType(CapacityStepper)).value;

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

Future<void> _step(WidgetTester tester, String label, [int times = 1]) async {
  final f = find.bySemanticsLabel(label);
  for (var i = 0; i < times; i++) {
    await tester.tap(f);
    await tester.pump();
  }
}

void main() {
  group('AC-8.8 yeni masa', () {
    testWidgets('önerilen ad; masalar geç gelince bir kez güncellenir', (
      tester,
    ) async {
      final b = await openSeatingPage(
        tester,
        open: 'new',
        prepare: (b) => b.tables.tables.initial = null,
      );
      expect(find.text('Yeni masa'), findsOneWidget);
      expect(_labelController(tester).text, 'Masa 1');
      b.tables.tables.emit(values([masa('t1', 'Masa 1'), masa('t2', 'Aile')]));
      await tester.pumpAndSettle();
      expect(_labelController(tester).text, 'Masa 3');
      b.tables.tables.emit(values([masa('t1', 'Masa 3')]));
      await tester.pumpAndSettle();
      expect(_labelController(tester).text, 'Masa 3');
    });

    testWidgets('kullanıcı yazdıysa ad yenilenmez', (tester) async {
      final b = await openSeatingPage(
        tester,
        open: 'new',
        prepare: (b) => b.tables.tables.initial = null,
      );
      await tester.enterText(_label, 'Gençler');
      await tester.pump();
      b.tables.tables.emit(values([masa('t1', 'Masa 1')]));
      await tester.pumpAndSettle();
      expect(_labelController(tester).text, 'Gençler');
    });

    testWidgets('ad hataları: boş, aynı ad; yazdıkça güncellenir; 30 sınırı', (
      tester,
    ) async {
      final b = await openSeatingPage(
        tester,
        open: 'new',
        prepare: (b) => b.tables.tables.initial = values([masa('t1', 'Aile')]),
      );
      await tester.enterText(_label, '   ');
      await _tapVisible(tester, _save);
      expect(find.text('Masa adını yaz.'), findsOneWidget);
      await tester.enterText(_label, ' aile ');
      await tester.pump();
      expect(find.text('Bu adda bir masa var.'), findsOneWidget);
      await tester.enterText(_label, 'x' * 40);
      await tester.pump();
      expect(_labelController(tester).text.length, 30);
      expect(find.text('30/30'), findsOneWidget);
      expect(b.tables.writes, isEmpty);
    });

    testWidgets('sayı seçici: 10\'dan başlar, 1 ve 30 sınırı, anlamsal '
        'eylemler', (tester) async {
      final semantics = tester.ensureSemantics();
      await openSeatingPage(tester, open: 'new');
      expect(_capacity(tester), 10);
      expect(find.bySemanticsLabel('Kişi sayısı, 10 kişi'), findsOneWidget);
      await _step(tester, 'Kişi sayısını azalt', 12);
      expect(_capacity(tester), 1);
      await _step(tester, 'Kişi sayısını artır', 35);
      expect(_capacity(tester), 30);
      final node = tester.getSemantics(
        find.bySemanticsLabel('Kişi sayısı, 30 kişi'),
      );
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.decrease),
        isTrue,
      );
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.increase),
        isFalse,
      );
      semantics.dispose();
    });

    testWidgets('tek kimlik, collapse edilmiş ad, boş guestIds; hatada aynı '
        'kimlik; onayda kapanır', (tester) async {
      final b = await openSeatingPage(tester, open: 'new');
      await tester.enterText(_label, '  Gelin   ailesi ');
      await _step(tester, 'Kişi sayısını azalt', 2);
      await _tapVisible(tester, _save);
      final table = b.tables.lastWrite.args as SeatingTable;
      expect(table.id, 't1');
      expect(table.label, 'Gelin ailesi');
      expect(table.capacity, 8);
      expect(table.guestIds, isEmpty);
      expect(find.text('Kaydediliyor'), findsOneWidget);
      await tester.tap(
        find.widgetWithText(FilledButton, 'Kaydediliyor'),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(b.tables.writes.length, 1);
      b.tables.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bağlantı'), findsOneWidget);
      expect(_labelController(tester).text, '  Gelin   ailesi ');
      await _tapVisible(tester, _save);
      expect((b.tables.lastWrite.args as SeatingTable).id, 't1');
      b.tables.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(TableFormScreen), findsNothing);
      expect(find.byType(SeatingScreen), findsOneWidget);
    });

    testWidgets('10 saniyede onaysız da kapanır', (tester) async {
      await openSeatingPage(tester, open: 'new');
      await _tapVisible(tester, _save);
      await tester.pump(const Duration(milliseconds: 10100));
      await tester.pumpAndSettle();
      expect(find.byType(TableFormScreen), findsNothing);
    });

    testWidgets('Kapat yazmadan kapatır; arşivli belgede kapanır', (
      tester,
    ) async {
      final b = await openSeatingPage(tester, open: 'new');
      await tester.tap(find.byTooltip('Kapat'));
      await tester.pumpAndSettle();
      expect(find.byType(TableFormScreen), findsNothing);
      expect(b.tables.writes, isEmpty);
      final b2 = await openSeatingPage(tester, open: 'new');
      b2.events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(find.byType(TableFormScreen), findsNothing);
    });
  });

  group('AC-8.8 düzenleme', () {
    void prepare(SeatingSetup b) {
      fillSeating(b);
    }

    testWidgets('ilk değerler; Kaydet yalnız değişiklikte; updateTable '
        'guestIds yazmaz', (tester) async {
      final b = await openSeatingPage(tester, open: 't1', prepare: prepare);
      expect(find.text('Masayı düzenle'), findsOneWidget);
      expect(_labelController(tester).text, 'Aile');
      expect(_capacity(tester), 8);
      expect(tester.widget<FilledButton>(_save).onPressed, isNull);
      await tester.enterText(_label, 'Gelin ailesi');
      await tester.pump();
      await _tapVisible(tester, _save);
      expect(b.tables.lastWrite.kind, 'update');
      expect(b.tables.lastWrite.args, ('t1', 'Gelin ailesi', 8));
    });

    testWidgets('kendi adı aynı ad sayılmaz', (tester) async {
      await openSeatingPage(tester, open: 't1', prepare: prepare);
      await _step(tester, 'Kişi sayısını artır');
      await _tapVisible(tester, _save);
      expect(find.text('Bu adda bir masa var.'), findsNothing);
    });

    testWidgets('oturan sayısının altına inilemez; oturan artınca değer '
        'yükselir', (tester) async {
      final b = await openSeatingPage(tester, open: 't1', prepare: prepare);
      await _step(tester, 'Kişi sayısını azalt', 10);
      expect(_capacity(tester), 2);
      b.tables.tables.emit(
        values([
          masa('t1', 'Aile', capacity: 8, guests: ['k1', 'k2', 'k8']),
        ]),
      );
      await tester.pumpAndSettle();
      expect(_capacity(tester), 3);
    });

    testWidgets('düzenlemede permissionDenied özel metni', (tester) async {
      final b = await openSeatingPage(tester, open: 't1', prepare: prepare);
      await _step(tester, 'Kişi sayısını artır');
      await _tapVisible(tester, _save);
      b.tables.lastWrite.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Kaydedilemedi. Masadaki kişi sayısı değişmiş olabilir; tekrar dene.',
        ),
        findsOneWidget,
      );
      expect(find.byType(TableFormScreen), findsOneWidget);
    });

    testWidgets('masa silinince ve 10 saniyede bulunamayınca kapanır', (
      tester,
    ) async {
      final b = await openSeatingPage(tester, open: 't1', prepare: prepare);
      b.tables.tables.emit(values([masa('t3', 'Masa 10')]));
      await tester.pumpAndSettle();
      expect(find.byType(TableFormScreen), findsNothing);
      await openSeatingPage(
        tester,
        open: 't1',
        settle: false,
        prepare: (b) => b.tables.tables.initial = null,
      );
      await tester.pump(const Duration(milliseconds: 10100));
      await tester.pumpAndSettle();
      expect(find.byType(TableFormScreen), findsNothing);
    });

    testWidgets('önbellekten hemen dolar; akış hatasında hata metni', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final b = await openSeatingPage(
        tester,
        open: 't1',
        prepare: (b) => b.tables.tables.initial = null,
      );
      expect(find.bySemanticsLabel('Masa yükleniyor'), findsOneWidget);
      b.tables.tables.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(
        find.text('Masa yüklenemedi. Bağlantını kontrol edip tekrar dene.'),
        findsOneWidget,
      );
      b.tables.tables.initial = values([masa('t1', 'Aile')], cache: true);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      expect(_labelController(tester).text, 'Aile');
      semantics.dispose();
    });
  });

  group('AC-8.8 silme', () {
    testWidgets('iki metin, Vazgeç, Sil ve guestIds ile deleteTable', (
      tester,
    ) async {
      final b = await openSeatingPage(tester, open: 't3', prepare: fillSeating);
      await _tapVisible(tester, _delete);
      await tester.pumpAndSettle();
      expect(
        find.text('“Masa 10” silinecek. Bu işlem geri alınamaz.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(b.tables.writes, isEmpty);
      await tester.tap(find.byTooltip('Kapat'));
      await tester.pumpAndSettle();

      final c = await openSeatingPage(tester, open: 't1', prepare: fillSeating);
      await _tapVisible(tester, _delete);
      await tester.pumpAndSettle();
      expect(
        find.text(
          '“Aile” silinecek; oturan 2 kişi masasız kalır. Davetliler '
          'silinmez. Bu işlem geri alınamaz.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Sil'));
      await tester.pump();
      final (id, ids) = c.tables.lastWrite.args as (String, List<String>);
      expect(c.tables.lastWrite.kind, 'delete');
      expect(id, 't1');
      expect(ids, ['k1', 'k2']);
      expect(find.text('Siliniyor'), findsOneWidget);
      c.tables.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bağlantı'), findsOneWidget);
      expect(find.byType(TableFormScreen), findsOneWidget);
    });

    testWidgets('yerel silme sayfayı kapatmaz; onayda kapanır', (tester) async {
      final b = await openSeatingPage(tester, open: 't3', prepare: fillSeating);
      await _tapVisible(tester, _delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pump();
      b.tables.tables.emit(
        slist([
          for (final t in fullTables())
            if (t.id != 't3') s(t),
        ]),
      );
      await tester.pump();
      expect(find.byType(TableFormScreen), findsOneWidget);
      b.tables.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(TableFormScreen), findsNothing);
    });
  });
}
