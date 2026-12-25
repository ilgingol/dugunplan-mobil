import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/organizer_panel_screen.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:dugunplan/features/seating/presentation/seating_screen.dart';
import 'package:dugunplan/features/seating/presentation/table_form_screen.dart';
import 'package:dugunplan/features/seating/presentation/widgets/seating_sheets.dart';
import 'package:dugunplan/features/seating/presentation/widgets/seating_widgets.dart';
import 'package:dugunplan/features/seating/presentation/widgets/table_drawing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import '../guests/guests_helpers.dart';
import '../plan/fakes.dart';
import 'seating_helpers.dart';

Finder get _fab => find.byType(FloatingActionButton);

Finder _tile(String label) => find.byWidgetPredicate(
  (w) => w is TableTile && w.view.table.value.label == label,
);

List<String> _tileLabels(WidgetTester tester) => [
  for (final t in tester.widgetList<TableTile>(find.byType(TableTile)))
    t.view.table.value.label,
];

List<String> _rowLabels(WidgetTester tester) => [
  for (final t in tester.widgetList<TableListRow>(find.byType(TableListRow)))
    t.view.table.value.label,
];

String _heroLabel(WidgetTester tester) => tester
    .getSemantics(find.byType(SeatingSummaryHero))
    .getSemanticsData()
    .label;

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

Future<SeatingSetup> _openTable(WidgetTester tester, String label) async {
  final b = await openSeatingPage(tester, prepare: fillSeating);
  await _tapVisible(tester, _tile(label));
  await tester.pumpAndSettle();
  return b;
}

Finder _inSheet<T>(Finder f) =>
    find.descendant(of: find.byType(T), matching: f);

void main() {
  group('AC-8.4 S07 bağlantısı', () {
    testWidgets('Masa düzeni kartı S12\'yi çiftin yolunda açar; Sıradaki iş '
        'Yakında kalır', (tester) async {
      await openSeatingPage(tester, planOnly: true);
      expect(find.text('Yakında'), findsOneWidget);
      await tester.ensureVisible(find.text('Masa düzeni'));
      await tester.tap(find.text('Masa düzeni'));
      await tester.pumpAndSettle();
      expect(find.byType(SeatingScreen), findsOneWidget);
      expect(locationOf(tester), '/dugunler/d1/masalar');
    });

    testWidgets('organizatörde S12 organizatör yolunda açılır', (tester) async {
      await openSeatingPage(tester, role: UserRole.organizer, planOnly: true);
      await tester.ensureVisible(find.text('Masa düzeni'));
      await tester.tap(find.text('Masa düzeni'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/organizator/d1/masalar');
    });
  });

  group('AC-8.6 yükleme ve hatalar', () {
    testWidgets('yer tutucu; önbellekten gelen boş görüntü göstermez, masa '
        'içeren gösterir', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openSeatingPage(
        tester,
        prepare: (b) => b.tables.tables.initial = null,
      );
      expect(find.bySemanticsLabel('Masa düzeni yükleniyor'), findsOneWidget);
      b.tables.tables.emit(values<SeatingTable>(const [], cache: true));
      await tester.pump();
      expect(find.bySemanticsLabel('Masa düzeni yükleniyor'), findsOneWidget);
      b.tables.tables.emit(values([masa('t1', 'Aile')], cache: true));
      await tester.pumpAndSettle();
      expect(_tile('Aile'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('düğün belgesi gelmeden içerik gösterilmez', (tester) async {
      final b = await openSeatingPage(
        tester,
        noDoc: true,
        settle: false,
        prepare: fillSeating,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TableTile), findsNothing);
      b.events.emitDoc(docOf(b.event));
      await tester.pumpAndSettle();
      expect(find.byType(TableTile), findsNWidgets(3));
    });

    testWidgets('10 saniyede network hatası; Tekrar dene yalnız masa, davetli '
        've yanıt aboneliklerini yeniden kurar', (tester) async {
      final b = await openSeatingPage(
        tester,
        settle: false,
        prepare: (b) => b.tables.tables.initial = null,
      );
      await tester.pump(const Duration(milliseconds: 9900));
      expect(find.textContaining('Masa düzeni yüklenemedi'), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Masa düzeni yüklenemedi. Bağlantını kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
      int eventListens() =>
          b.events.watched.where((k) => k == 'event:d1').length;
      final eventsBefore = eventListens();
      final tables = b.tables.tables.listenCount();
      final guests = b.guests.guests.listenCount();
      final rsvps = b.guests.rsvps.listenCount();
      fillSeating(b);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      expect(b.tables.tables.listenCount(), tables + 1);
      expect(b.guests.guests.listenCount(), guests + 1);
      expect(b.guests.rsvps.listenCount(), rsvps + 1);
      expect(eventListens(), eventsBefore);
      expect(find.byType(TableTile), findsNWidgets(3));
    });

    testWidgets('yetki ve bilinmeyen hata metinleri', (tester) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      b.guests.rsvps.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(
        find.text('Masa düzeni yüklenemedi. Bu bölümü görme yetkin yok.'),
        findsOneWidget,
      );
      expect(_fab, findsNothing);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      b.tables.tables.fail(DataFailure.unknown);
      await tester.pumpAndSettle();
      expect(
        find.text('Masa düzeni yüklenemedi. Bir sorun oluştu.'),
        findsOneWidget,
      );
    });

    testWidgets('düğün belgesinde network hatası "Düğün yüklenemedi."', (
      tester,
    ) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      b.events.failDoc(const EventException(EventFailure.network));
      await tester.pumpAndSettle();
      expect(find.text('Düğün yüklenemedi.'), findsOneWidget);
      expect(find.byType(TableTile), findsNothing);
    });

    testWidgets('permission-denied başlangıç sayfasına döndürür', (
      tester,
    ) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      b.events.failDoc(const EventException(EventFailure.permissionDenied));
      await tester.pumpAndSettle();
      expect(find.byType(EventsScreen), findsOneWidget);
      expect(stackOf(tester), ['/dugunler']);
    });

    testWidgets('belge yok organizatörü paneline döndürür', (tester) async {
      final o = await openSeatingPage(
        tester,
        role: UserRole.organizer,
        prepare: fillSeating,
      );
      o.events.emitDoc(docOf(null));
      await tester.pumpAndSettle();
      expect(find.byType(OrganizerPanelScreen), findsOneWidget);
    });
  });

  group('AC-8.6 boş görünüm', () {
    testWidgets('çizim, başlık, metin ve Masa ekle; yüzen düğme yok', (
      tester,
    ) async {
      await openSeatingPage(tester);
      expect(find.byType(TableHalo), findsOneWidget);
      expect(find.text('Henüz masa yok'), findsOneWidget);
      expect(
        find.text(
          'Masaları ekle, “Geliyor” diyen davetlileri boş koltuklara '
          'yerleştir.',
        ),
        findsOneWidget,
      );
      expect(_fab, findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Masa ekle'));
      await tester.pumpAndSettle();
      expect(find.byType(TableFormScreen), findsOneWidget);
      expect(locationOf(tester), '/dugunler/d1/masalar/yeni');
    });

    testWidgets('arşivde düğmesiz metin', (tester) async {
      await openSeatingPage(tester, event: wedding(archived: true));
      expect(
        find.text('Bu düğün arşivlendi. Masa düzeni yalnız görüntülenebilir.'),
        findsOneWidget,
      );
      expect(find.text('Bu düğün için masa eklenmedi.'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Masa ekle'), findsNothing);
    });
  });

  group('AC-8.6 dolu görünüm', () {
    testWidgets('özet sayıları, şerit ve masa sırası', (tester) async {
      final semantics = tester.ensureSemantics();
      await openSeatingPage(tester, prepare: fillSeating);
      expect(
        _heroLabel(tester),
        'Toplam 16 koltuk, 4 kişi yerleşti, 2 kişi masasız, 12 boş koltuk',
      );
      expect(
        find.bySemanticsLabel('2 kişi henüz masada değil'),
        findsOneWidget,
      );
      expect(_tileLabels(tester), ['Aile', 'Masa 2', 'Masa 10']);
      expect(find.bySemanticsLabel('Masa 2, 2 / 2 kişi, dolu'), findsOneWidget);
      expect(find.bySemanticsLabel('Aile, 2 / 8 kişi'), findsOneWidget);
      expect(find.text('Dolu'), findsOneWidget);
      expect(_fab, findsOneWidget);
      semantics.dispose();
    });

    testWidgets('özet yalnız onaylı veriyle; bekleme etiketi', (tester) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      b.tables.tables.emit(
        slist([
          for (final t in fullTables()) s(t),
          s(masa('t9', 'Yeni', capacity: 5), pending: true),
        ]),
      );
      await tester.pumpAndSettle();
      final hero = tester.widget<SeatingSummaryHero>(
        find.byType(SeatingSummaryHero),
      );
      expect((hero.totals.seats, hero.totals.hasPending), (16, true));
      expect(find.byType(TableTile), findsNWidgets(4));
      expect(find.text('Sunucuya gönderilmeyi bekliyor'), findsWidgets);
    });

    testWidgets('masasız yoksa şerit yok', (tester) async {
      await openSeatingPage(
        tester,
        prepare: (b) {
          fillSeating(b);
          b.guests.rsvps.initial = values([
            for (final r in seatingRsvps())
              if (r.guestId != 'k8' && r.guestId != 'k9') r,
          ]);
        },
      );
      expect(find.byType(UnseatedStrip), findsNothing);
    });

    testWidgets('Plan ve Liste aynı masaları aynı sırayla gösterir', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openSeatingPage(tester, prepare: fillSeating);
      await tester.tap(find.bySemanticsLabel('Liste görünümü'));
      await tester.pumpAndSettle();
      expect(find.byType(TableTile), findsNothing);
      expect(_rowLabels(tester), ['Aile', 'Masa 2', 'Masa 10']);
      expect(find.bySemanticsLabel('Masa 2, 2 / 2 kişi, dolu'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Plan görünümü'));
      await tester.pumpAndSettle();
      expect(_tileLabels(tester), ['Aile', 'Masa 2', 'Masa 10']);
      semantics.dispose();
    });

    testWidgets('organizatörde çiftle aynı düğmeler', (tester) async {
      await openSeatingPage(
        tester,
        role: UserRole.organizer,
        prepare: fillSeating,
      );
      expect(_fab, findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Yerleştir'), findsOneWidget);
      await tester.tap(_fab);
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/organizator/d1/masalar/yeni');
    });

    testWidgets('arşivde not; yüzen düğme ve Yerleştir yok; pencere yalnız '
        'görüntüler', (tester) async {
      await openSeatingPage(
        tester,
        event: wedding(archived: true),
        prepare: fillSeating,
      );
      expect(
        find.text('Bu düğün arşivlendi. Masa düzeni yalnız görüntülenebilir.'),
        findsOneWidget,
      );
      expect(_fab, findsNothing);
      expect(find.byType(UnseatedStrip), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Yerleştir'), findsNothing);
      await _tapVisible(tester, _tile('Aile'));
      await tester.pumpAndSettle();
      expect(find.byType(TableSheet), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.swap_horiz), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.text('Kişi ekle'), findsNothing);
    });

    testWidgets('SnackBar kullanılmaz', (tester) async {
      final b = await _openTable(tester, 'Aile');
      await tester.tap(find.byTooltip('Masadan çıkar: Ayşe Yılmaz'));
      await tester.pump();
      b.tables.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('AC-8.7 masa penceresi', () {
    testWidgets('oturanlar, satır bilgisi ve Kişi ekle', (tester) async {
      await _openTable(tester, 'Aile');
      expect(
        _inSheet<TableSheet>(find.text('2 / 8 kişi · 6 boş koltuk')),
        findsOneWidget,
      );
      expect(_inSheet<TableSheet>(find.text('Aydın Kaya')), findsOneWidget);
      expect(_inSheet<TableSheet>(find.text('Damat tarafı')), findsOneWidget);
      expect(find.byTooltip('Başka masaya taşı: Ayşe Yılmaz'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Kişi ekle'), findsOneWidget);
    });

    testWidgets('boş masa metni; dolu masada Kişi ekle yok', (tester) async {
      await _openTable(tester, 'Masa 10');
      expect(find.text('Bu masada henüz kimse yok.'), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      await _tapVisible(tester, _tile('Masa 2'));
      await tester.pumpAndSettle();
      expect(
        _inSheet<TableSheet>(find.text('2 / 2 kişi · Dolu')),
        findsOneWidget,
      );
      expect(find.text('Kişi ekle'), findsNothing);
    });

    testWidgets('aday yoksa "Yerleştirilecek kişi yok."', (tester) async {
      final b = await openSeatingPage(
        tester,
        prepare: (b) {
          fillSeating(b);
          b.guests.rsvps.initial = values([
            for (final r in seatingRsvps())
              if (r.guestId != 'k8' && r.guestId != 'k9') r,
          ]);
        },
      );
      expect(b.tables.writes, isEmpty);
      await _tapVisible(tester, _tile('Aile'));
      await tester.pumpAndSettle();
      expect(find.text('Yerleştirilecek kişi yok.'), findsOneWidget);
    });

    testWidgets('Masadan çıkar: onaysız yazılır, düğmeler kapalı, onayda '
        'açılır', (tester) async {
      final b = await _openTable(tester, 'Aile');
      await tester.tap(find.byTooltip('Masadan çıkar: Ayşe Yılmaz'));
      await tester.pump();
      expect(b.tables.lastWrite.kind, 'unseat');
      expect(b.tables.lastWrite.args, ('k1', 't1'));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(
        find.byTooltip('Masadan çıkar: Aydın Kaya'),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(b.tables.writes.length, 1);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(TableSheet), findsOneWidget);
      b.tables.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(TableSheet), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.tap(find.byTooltip('Masadan çıkar: Aydın Kaya'));
      await tester.pump();
      expect(b.tables.writes.length, 2);
    });

    testWidgets('Masadan çıkar: 10 saniyede düğmeler açılır; hata kutusu', (
      tester,
    ) async {
      final b = await _openTable(tester, 'Aile');
      await tester.tap(find.byTooltip('Masadan çıkar: Ayşe Yılmaz'));
      await tester.pump(const Duration(milliseconds: 10100));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.tap(find.byTooltip('Masadan çıkar: Aydın Kaya'));
      await tester.pump();
      b.tables.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(
        _inSheet<TableSheet>(find.textContaining('Bağlantı')),
        findsOneWidget,
      );
    });

    testWidgets('düzenle pencereyi kapatıp masa formunu açar', (tester) async {
      await _openTable(tester, 'Aile');
      await tester.tap(find.byTooltip('Masayı düzenle'));
      await tester.pumpAndSettle();
      expect(find.byType(TableSheet), findsNothing);
      expect(locationOf(tester), '/dugunler/d1/masalar/t1');
    });

    testWidgets('masa silinince ve düğün arşivlenince kapanır', (tester) async {
      final b = await _openTable(tester, 'Aile');
      b.tables.tables.emit(
        values([
          for (final t in fullTables())
            if (t.id != 't1') t,
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TableSheet), findsNothing);
      await _tapVisible(tester, _tile('Masa 10'));
      await tester.pumpAndSettle();
      b.events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(find.byType(TableSheet), findsNothing);
    });
  });

  group('AC-8.7 kişi ekleme', () {
    Future<SeatingSetup> openPicker(
      WidgetTester tester, {
      void Function(SeatingSetup b)? prepare,
      String table = 'Aile',
    }) async {
      final b = await openSeatingPage(tester, prepare: prepare ?? fillSeating);
      await _tapVisible(tester, _tile(table));
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.widgetWithText(OutlinedButton, 'Kişi ekle'),
      );
      await tester.pumpAndSettle();
      return b;
    }

    Finder pick(String name) => find.byWidgetPredicate(
      (w) => w is SeatPickRow && w.row.guest.value.name == name,
    );

    testWidgets('adaylar, arama, çoklu seçim, bilgi satırı ve ekrandaki '
        'sırayla seatGuests', (tester) async {
      final b = await openPicker(tester);
      expect(find.byType(SeatPickerSheet), findsOneWidget);
      expect(find.text('Aile · 6 boş koltuk'), findsOneWidget);
      expect(find.byType(SeatPickRow), findsNWidgets(2));
      expect(
        find.text('Bir seferde en çok 5 kişi yerleştirilir.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Yerleştir'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(pick('Ece Tan'));
      await tester.pump();
      await tester.enterText(
        _inSheet<SeatPickerSheet>(find.byType(TextField)),
        'den',
      );
      await tester.pump();
      expect(find.byType(SeatPickRow), findsOneWidget);
      await tester.tap(pick('Deniz Su'));
      await tester.pump();
      await tester.enterText(
        _inSheet<SeatPickerSheet>(find.byType(TextField)),
        '',
      );
      await tester.pump();
      expect(find.text('2 kişi seçildi · 4 boş koltuk kalır'), findsOneWidget);
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Yerleştir (2)'),
      );
      expect(b.tables.lastWrite.kind, 'seat');
      final (tableId, ids) = b.tables.lastWrite.args as (String, List<String>);
      expect(tableId, 't1');
      expect(ids, ['k8', 'k9']);
      expect(find.text('Yerleştiriliyor'), findsOneWidget);
      b.tables.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(SeatPickerSheet), findsNothing);
      expect(find.byType(TableSheet), findsOneWidget);
    });

    testWidgets('m = free: 1 boş koltukta ikinci seçim kapalı', (tester) async {
      await openPicker(
        tester,
        prepare: (b) {
          fillSeating(b);
          b.tables.tables.initial = values([
            masa('t1', 'Aile', capacity: 3, guests: ['k1', 'k2']),
          ]);
        },
      );
      await tester.tap(pick('Deniz Su'));
      await tester.pump();
      expect(tester.widget<SeatPickRow>(pick('Ece Tan')).onChanged, isNull);
      expect(find.text('1 kişi seçildi · 0 boş koltuk kalır'), findsOneWidget);
    });

    testWidgets('hata ve özel permissionDenied metni; seçim korunur; '
        '10 saniyede kapanır', (tester) async {
      final b = await openPicker(tester);
      await tester.tap(pick('Deniz Su'));
      await tester.pump();
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Yerleştir (1)'),
      );
      b.tables.lastWrite.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Yerleştirilemedi. Masa dolmuş veya değişmiş olabilir; listeyi '
          'kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
      expect(tester.widget<SeatPickRow>(pick('Deniz Su')).selected, isTrue);
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Yerleştir (1)'),
      );
      await tester.pump(const Duration(milliseconds: 10100));
      await tester.pumpAndSettle();
      expect(find.byType(SeatPickerSheet), findsNothing);
    });

    testWidgets('aday düşer; masa dolunca kapanır', (tester) async {
      final b = await openPicker(tester);
      await tester.tap(pick('Deniz Su'));
      await tester.pump();
      b.guests.rsvps.emit(
        values([
          for (final r in seatingRsvps())
            r.guestId == 'k8' ? rsvp('k8', RsvpStatus.pending) : r,
        ]),
      );
      await tester.pumpAndSettle();
      expect(pick('Deniz Su'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Yerleştir'), findsOneWidget);
      b.tables.tables.emit(
        values([
          masa('t1', 'Aile', capacity: 2, guests: ['k1', 'k2']),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SeatPickerSheet), findsNothing);
    });
  });

  group('AC-8.7 masa seçme', () {
    Finder row(String label) => find.byWidgetPredicate(
      (w) => w is TablePickRow && w.view.table.value.label == label,
    );

    testWidgets('taşıma: kendi masası yok, dolu masa seçilemez, moveGuest', (
      tester,
    ) async {
      final b = await _openTable(tester, 'Aile');
      await tester.tap(find.byTooltip('Başka masaya taşı: Ayşe Yılmaz'));
      await tester.pumpAndSettle();
      expect(find.byType(TablePickerSheet), findsOneWidget);
      expect(find.text('Ayşe Yılmaz · şu an Aile'), findsOneWidget);
      expect(row('Aile'), findsNothing);
      expect(tester.widget<TablePickRow>(row('Masa 2')).onTap, isNull);
      await tester.tap(row('Masa 10'));
      await tester.pump();
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Taşı'));
      expect(b.tables.lastWrite.kind, 'move');
      expect(b.tables.lastWrite.args, ('k1', 't1', 't3'));
      expect(find.text('Taşınıyor'), findsOneWidget);
      b.tables.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(TablePickerSheet), findsNothing);
      expect(find.byType(TableSheet), findsOneWidget);
    });

    testWidgets('yerleştirme: Devam kişi ekleme penceresini açar', (
      tester,
    ) async {
      await openSeatingPage(tester, prepare: fillSeating);
      await tester.tap(find.widgetWithText(TextButton, 'Yerleştir'));
      await tester.pumpAndSettle();
      expect(find.text('Masa seç'), findsOneWidget);
      expect(find.text('2 kişi henüz masada değil'), findsWidgets);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Devam'))
            .onPressed,
        isNull,
      );
      await tester.tap(row('Masa 10'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Devam'));
      await tester.pumpAndSettle();
      expect(find.byType(TablePickerSheet), findsNothing);
      expect(find.byType(SeatPickerSheet), findsOneWidget);
      expect(find.text('Masa 10 · 6 boş koltuk'), findsOneWidget);
    });

    testWidgets('boş koltuk yok metni', (tester) async {
      await openSeatingPage(
        tester,
        prepare: (b) {
          fillSeating(b);
          b.tables.tables.initial = values([
            masa('t2', 'Masa 2', capacity: 2, guests: ['k4', 'k7']),
          ]);
        },
      );
      await tester.tap(find.widgetWithText(TextButton, 'Yerleştir'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Boş koltuk yok. Yeni masa ekle veya bir masanın kişi sayısını '
          'artır.',
        ),
        findsOneWidget,
      );
    });
  });

  group('AC-8.5 çizimler', () {
    testWidgets('masa çizimleri anlamsal ağaçta yok', (tester) async {
      final semantics = tester.ensureSemantics();
      await openSeatingPage(tester, prepare: fillSeating);
      for (final e in find.byType(TableDrawing).evaluate()) {
        expect(
          find.descendant(
            of: find.byWidget(e.widget),
            matching: find.byType(ExcludeSemantics),
          ),
          findsWidgets,
        );
      }
      semantics.dispose();
    });
  });

  group('AC-8.12 bekleyen yazmada özet', () {
    (int, int, int, int, bool) totals(WidgetTester tester) {
      final t = tester
          .widget<SeatingSummaryHero>(find.byType(SeatingSummaryHero))
          .totals;
      return (t.seats, t.occupied, t.seated, t.unseated, t.hasPending);
    }

    const opened = (16, 4, 4, 2, false);
    const held = (16, 4, 4, 2, true);
    const pendingText = 'Sunucuya gönderilmeyi bekliyor';

    List<Synced<SeatingTable>> tablesWith(
      Map<String, SeatingTable> pending, {
      Set<String> removed = const {},
    }) => [
      for (final t in fullTables())
        if (!removed.contains(t.id))
          pending.containsKey(t.id) ? s(pending[t.id]!, pending: true) : s(t),
    ];

    List<Synced<Guest>> guestsWith(Map<String, Guest> pending) => [
      for (final g in seatingGuests())
        pending.containsKey(g.id) ? s(pending[g.id]!, pending: true) : s(g),
    ];

    testWidgets('bekleyen yerleştirmede sayılar son onaylı kalır; onayla '
        'güncellenir', (tester) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      expect(totals(tester), opened);
      final aile = masa('t1', 'Aile', capacity: 8, guests: ['k1', 'k2', 'k8']);
      final deniz = konuk('k8', 'Deniz Su', side: GuestSide.both, table: 't1');
      b.tables.tables.emit(slist(tablesWith({'t1': aile})));
      b.guests.guests.emit(slist(guestsWith({'k8': deniz})));
      await tester.pumpAndSettle();
      expect(totals(tester), held);
      expect(find.text(pendingText), findsWidgets);
      // Masa kartı bekleyenler dahil güncel veriyi gösterir.
      expect(find.text('3/8'), findsOneWidget);
      b.tables.tables.emit(
        values([for (final t in fullTables()) t.id == 't1' ? aile : t]),
      );
      b.guests.guests.emit(
        values([for (final g in seatingGuests()) g.id == 'k8' ? deniz : g]),
      );
      await tester.pumpAndSettle();
      expect(totals(tester), (16, 5, 5, 1, false));
      expect(find.text(pendingText), findsNothing);
    });

    testWidgets('bekleyen taşımada sayılar değişmez', (tester) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      b.tables.tables.emit(
        slist(
          tablesWith({
            't1': masa('t1', 'Aile', capacity: 8, guests: ['k2']),
            't3': masa('t3', 'Masa 10', capacity: 6, guests: ['k1']),
          }),
        ),
      );
      b.guests.guests.emit(
        slist(
          guestsWith({
            'k1': konuk(
              'k1',
              'Ayşe Yılmaz',
              side: GuestSide.bride,
              table: 't3',
            ),
          }),
        ),
      );
      await tester.pumpAndSettle();
      expect(totals(tester), held);
    });

    testWidgets('oturanı olan masanın bekleyen silinmesinde sayılar değişmez', (
      tester,
    ) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      b.tables.tables.emit(slist(tablesWith(const {}, removed: {'t2'})));
      b.guests.guests.emit(
        slist(
          guestsWith({
            'k4': konuk('k4', 'Çağla Er'),
            'k7': konuk('k7', 'Zehra Ak'),
          }),
        ),
      );
      await tester.pumpAndSettle();
      expect(totals(tester), held);
      expect(find.byType(TableTile), findsNWidgets(2));
    });

    testWidgets('masa silinirken davetliler önce de gelse sonra da gelse ara '
        'durum saklanmaz; onayla yeni sayılar', (tester) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      final freed = {
        'k4': konuk('k4', 'Çağla Er'),
        'k7': konuk('k7', 'Zehra Ak'),
      };
      // Önce masa listesi: t2 çıkmış, k4 ve k7 hâlâ t2'yi gösteriyor.
      b.tables.tables.emit(slist(tablesWith(const {}, removed: {'t2'})));
      await tester.pump();
      expect(totals(tester), opened);
      b.guests.guests.emit(slist(guestsWith(freed)));
      await tester.pumpAndSettle();
      expect(totals(tester), held);
      b.guests.guests.emit(
        values([for (final g in seatingGuests()) freed[g.id] ?? g]),
      );
      await tester.pumpAndSettle();
      expect(totals(tester), (14, 2, 2, 4, false));
    });

    testWidgets('oturanı olmayan masanın silinmesi özeti hemen değiştirir', (
      tester,
    ) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      b.tables.tables.emit(slist(tablesWith(const {}, removed: {'t3'})));
      await tester.pumpAndSettle();
      expect(totals(tester), (10, 4, 4, 2, false));
      expect(find.text(pendingText), findsNothing);
    });

    testWidgets('bekleyen veriyle açılan sayfada P-8.1 hesabı kullanılır', (
      tester,
    ) async {
      await openSeatingPage(
        tester,
        prepare: (b) {
          fillSeating(b);
          b.tables.tables.initial = slist(
            tablesWith({
              't1': masa('t1', 'Aile', capacity: 8, guests: ['k1', 'k2', 'k8']),
            }),
          );
        },
      );
      // t1 bekleyen: kapasitesi ve oturanları sayılmaz.
      expect(totals(tester), (8, 2, 2, 4, true));
    });

    testWidgets('masalar önce gelir, davetliler bekleyenle sonra gelir: sıfır '
        'saklanmaz', (tester) async {
      final b = await openSeatingPage(
        tester,
        prepare: (b) {
          b.tables.tables.initial = values(fullTables(), cache: true);
          b.guests.guests.initial = null;
          b.guests.rsvps.initial = null;
        },
      );
      expect(find.byType(SeatingSummaryHero), findsOneWidget);
      b.guests.guests.emit(
        slist(guestsWith({'k9': konuk('k9', 'Ece Tan', table: 't3')})),
      );
      b.guests.rsvps.emit(values(seatingRsvps()));
      await tester.pumpAndSettle();
      // Saklanan değer yok: P-8.1 hesabı (bekleyen k9 gelecek sayılmaz).
      // Sıfırlar (16, 4, 0, 0) gösterilmez.
      expect(totals(tester), (16, 4, 4, 1, true));
    });

    testWidgets('Tekrar dene sonrası saklanan değer kullanılmaz', (
      tester,
    ) async {
      final b = await openSeatingPage(tester, prepare: fillSeating);
      expect(totals(tester), opened);
      b.guests.rsvps.fail(DataFailure.network);
      await tester.pumpAndSettle();
      b.tables.tables.initial = slist(
        tablesWith({
          't1': masa('t1', 'Aile', capacity: 8, guests: ['k1', 'k2', 'k8']),
        }),
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      expect(totals(tester), (8, 2, 2, 4, true));
    });
  });
}
