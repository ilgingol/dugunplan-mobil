import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/organizer_panel_screen.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/guests/presentation/guest_form_screen.dart';
import 'package:dugunplan/features/guests/presentation/guests_screen.dart';
import 'package:dugunplan/features/guests/presentation/widgets/envelope.dart';
import 'package:dugunplan/features/guests/presentation/widgets/guest_widgets.dart';
import 'package:dugunplan/features/guests/presentation/widgets/status_sheet.dart';
import 'package:dugunplan/features/seating/domain/seat_release.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import '../plan/fakes.dart';
import 'guests_helpers.dart';

Finder _rowChip(String name) =>
    find.byWidgetPredicate((w) => w is ResponseChip && w.guestName == name);

List<String> _shownNames(WidgetTester tester) => [
  for (final t in tester.widgetList<GuestRowTile>(find.byType(GuestRowTile)))
    t.row.guest.value.name,
];

List<String> _headers(WidgetTester tester) => [
  for (final h in tester.widgetList<LetterHeader>(find.byType(LetterHeader)))
    h.letter,
];

String _heroLabel(WidgetTester tester) =>
    tester.getSemantics(find.byType(GuestSummaryHero)).getSemanticsData().label;

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).first, text);
  await tester.pump();
}

Future<void> _pickFilter(WidgetTester tester, String name) async {
  final chip = find.descendant(
    of: find.byType(StatusFilterRow),
    matching: find.textContaining(name),
  );
  // Süzgeç satırı yatay kayar; çip önce görünür yapılır.
  await tester.ensureVisible(chip);
  await tester.pump();
  await tester.tap(chip);
  await tester.pump();
}

void main() {
  group('AC-7.4 S07 bağlantısı', () {
    testWidgets('Katılım kartı S10\'u çiftin yolunda açar; Sıradaki iş '
        'Yakında kalır', (tester) async {
      await openGuestsPage(tester, planOnly: true);
      expect(find.text('Henüz davetli yok.'), findsOneWidget);
      // P-8.9: Masa düzeni P08'de açıldı.
      expect(find.text('Yakında'), findsOneWidget);
      await tester.tap(find.text('Katılım'));
      await tester.pumpAndSettle();
      expect(find.byType(GuestsScreen), findsOneWidget);
      expect(locationOf(tester), '/dugunler/d1/davetliler');
    });

    testWidgets('karttaki Davetli ekle de S10\'u açar', (tester) async {
      await openGuestsPage(tester, planOnly: true);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Davetli ekle'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/dugunler/d1/davetliler');
    });

    testWidgets('organizatörde S10 organizatör yolunda açılır', (tester) async {
      await openGuestsPage(
        tester,
        role: UserRole.organizer,
        planOnly: true,
        prepare: fillGuests,
      );
      await tester.tap(find.text('Katılım'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/organizator/d1/davetliler');
    });
  });

  group('AC-7.6 yükleme ve hatalar', () {
    testWidgets('yer tutucu; önbellekten gelen boş görüntü göstermez, '
        'davetli içeren gösterir', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openGuestsPage(
        tester,
        prepare: (b) {
          b.guests.guests.initial = null;
          b.guests.rsvps.initial = null;
        },
      );
      expect(find.bySemanticsLabel('Davetliler yükleniyor'), findsOneWidget);
      b.guests.guests.emit(values<Guest>(const [], cache: true));
      await tester.pump();
      expect(find.bySemanticsLabel('Davetliler yükleniyor'), findsOneWidget);
      b.guests.guests.emit(values([konuk('k1', 'Ayşe')], cache: true));
      await tester.pumpAndSettle();
      expect(find.text('Ayşe'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('düğün belgesi gelmeden içerik gösterilmez', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openGuestsPage(
        tester,
        noDoc: true,
        settle: false,
        prepare: fillGuests,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(GuestRowTile), findsNothing);
      b.events.emitDoc(docOf(b.event));
      await tester.pumpAndSettle();
      expect(find.byType(GuestRowTile), findsNWidgets(6));
      semantics.dispose();
    });

    testWidgets('10 saniyede network hatası; Tekrar dene yalnız davetli '
        'aboneliklerini yeniden kurar', (tester) async {
      final b = await openGuestsPage(
        tester,
        settle: false,
        prepare: (b) {
          b.guests.guests.initial = null;
          b.guests.rsvps.initial = null;
        },
      );
      await tester.pump(const Duration(milliseconds: 9900));
      expect(find.textContaining('Davetliler yüklenemedi'), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Davetliler yüklenemedi. Bağlantını kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
      int eventListens() =>
          b.events.watched.where((k) => k == 'event:d1').length;
      final eventsBefore = eventListens();
      final guestListens = b.guests.guests.listenCount();
      b.guests.guests.initial = values(fullGuests());
      b.guests.rsvps.initial = values(fullRsvps());
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      expect(b.guests.guests.listenCount(), guestListens + 1);
      expect(eventListens(), eventsBefore);
      expect(find.byType(GuestRowTile), findsNWidgets(6));
    });

    testWidgets('yetki ve bilinmeyen hata metinleri', (tester) async {
      final b = await openGuestsPage(tester, prepare: fillGuests);
      b.guests.rsvps.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(
        find.text('Davetliler yüklenemedi. Bu bölümü görme yetkin yok.'),
        findsOneWidget,
      );
      expect(fab, findsNothing);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      b.guests.guests.fail(DataFailure.unknown);
      await tester.pumpAndSettle();
      expect(
        find.text('Davetliler yüklenemedi. Bir sorun oluştu.'),
        findsOneWidget,
      );
    });

    testWidgets('düğün belgesinde network hatası "Düğün yüklenemedi."', (
      tester,
    ) async {
      final b = await openGuestsPage(tester, prepare: fillGuests);
      b.events.failDoc(const EventException(EventFailure.network));
      await tester.pumpAndSettle();
      expect(find.text('Düğün yüklenemedi.'), findsOneWidget);
      expect(find.byType(GuestRowTile), findsNothing);
    });

    testWidgets('permission-denied başlangıç sayfasına döndürür', (
      tester,
    ) async {
      final b = await openGuestsPage(tester, prepare: fillGuests);
      b.events.failDoc(const EventException(EventFailure.permissionDenied));
      await tester.pumpAndSettle();
      expect(find.byType(EventsScreen), findsOneWidget);
      expect(stackOf(tester), ['/dugunler']);
    });

    testWidgets('belge yok organizatörü paneline döndürür', (tester) async {
      final o = await openGuestsPage(
        tester,
        role: UserRole.organizer,
        prepare: fillGuests,
      );
      o.events.emitDoc(docOf(null));
      await tester.pumpAndSettle();
      expect(find.byType(OrganizerPanelScreen), findsOneWidget);
    });
  });

  group('AC-7.6 boş görünüm', () {
    testWidgets('zarf, başlık, metin ve Davetli ekle; yüzen düğme yok', (
      tester,
    ) async {
      await openGuestsPage(tester);
      expect(find.byType(Envelope), findsOneWidget);
      expect(find.text('Henüz davetli yok'), findsOneWidget);
      expect(
        find.text(
          'Davetlilerini ekle; kimin geleceğini, kimden yanıt beklediğini '
          'burada takip et.',
        ),
        findsOneWidget,
      );
      expect(fab, findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Davetli ekle'));
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsOneWidget);
      expect(locationOf(tester), '/dugunler/d1/davetliler/yeni');
    });

    testWidgets('arşivde düğmesiz metin', (tester) async {
      await openGuestsPage(tester, event: wedding(archived: true));
      expect(
        find.text('Bu düğün arşivlendi. Davetliler yalnız görüntülenebilir.'),
        findsOneWidget,
      );
      expect(find.text('Bu düğün için davetli eklenmedi.'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Davetli ekle'), findsNothing);
    });
  });

  group('AC-7.6 dolu görünüm', () {
    testWidgets('özet sayıları, çip sayıları, harf başlıkları ve Türkçe sıra', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openGuestsPage(tester, prepare: fillGuests);
      expect(
        _heroLabel(tester),
        'Toplam 6 davetli, 3 geliyor, 2 bekliyor, 1 gelmiyor',
      );
      expect(_shownNames(tester), [
        'Aydın Kaya',
        'Ayşe Yılmaz',
        'Burak Demir',
        'Çağla Er',
        'Işık Can',
        'İlker Öz',
      ]);
      expect(_headers(tester), ['A', 'B', 'Ç', 'I', 'İ']);
      expect(find.text('Tümü 6'), findsOneWidget);
      expect(find.text('Geliyor 3'), findsOneWidget);
      expect(find.text('Bekliyor 2'), findsOneWidget);
      expect(find.text('Gelmiyor 1'), findsOneWidget);
      expect(find.text('6 kişi'), findsOneWidget);
      expect(find.text('Gelin tarafı · 0532 123 45 67'), findsOneWidget);
      expect(find.text('+90 533 987 65 43'), findsOneWidget);
      expect(find.text('Damat tarafı'), findsNWidgets(2));
      expect(
        find.bySemanticsLabel('Ayşe Yılmaz, Gelin tarafı, Geliyor'),
        findsOneWidget,
      );
      expect(fab, findsOneWidget);
      semantics.dispose();
    });

    testWidgets('yalnız bekleyen davetliler varken özet 0; çiplere katılır', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openGuestsPage(
        tester,
        prepare: (b) {
          b.guests.guests.initial = slist([
            s(konuk('n1', 'Deniz'), pending: true),
          ]);
          b.guests.rsvps.initial = slist([
            s(rsvp('n1', RsvpStatus.attending), pending: true),
          ]);
        },
      );
      expect(
        _heroLabel(tester),
        'Toplam 0 davetli, 0 geliyor, 0 bekliyor, 0 gelmiyor, '
        'sunucuya gönderilmeyi bekliyor',
      );
      expect(find.text('Geliyor 1'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Deniz, Geliyor, sunucuya gönderilmeyi bekliyor'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('onaylanmamış yanıt: satır yeni durumu gösterir, özet '
        'bekliyor sayar; bekleme etiketi', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openGuestsPage(tester, prepare: fillGuests);
      b.guests.rsvps.emit(
        slist([
          for (final r in fullRsvps())
            r.id == 'k1'
                ? s(rsvp('k1', RsvpStatus.declined), pending: true)
                : s(r),
        ]),
      );
      await tester.pumpAndSettle();
      expect(
        _heroLabel(tester),
        'Toplam 6 davetli, 2 geliyor, 3 bekliyor, 1 gelmiyor, '
        'sunucuya gönderilmeyi bekliyor',
      );
      expect(
        tester.widget<ResponseChip>(_rowChip('Ayşe Yılmaz')).status,
        RsvpStatus.declined,
      );
      expect(find.text('Gelmiyor 2'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('arama (Türkçe harfler), sonuç metni, eşleşme yok, temizleme', (
      tester,
    ) async {
      await openGuestsPage(tester, prepare: fillGuests);
      await _type(tester, 'ay');
      expect(_shownNames(tester), ['Aydın Kaya', 'Ayşe Yılmaz']);
      expect(find.text('“ay” için 2 sonuç'), findsOneWidget);
      expect(find.text('Tümü 2'), findsOneWidget);
      expect(_headers(tester), ['A']);
      await _type(tester, 'IŞIK');
      expect(_shownNames(tester), ['Işık Can']);
      // "i" ı ile eşleşmez: Aydın, Ayşe Yılmaz ve Işık Can dışarıda kalır.
      await _type(tester, 'i');
      expect(_shownNames(tester), ['Burak Demir', 'İlker Öz']);
      await _type(tester, 'zzz');
      expect(
        find.text('Aramanla ve süzgeçle eşleşen davetli yok.'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Aramayı temizle'));
      await tester.pump();
      expect(find.text('6 kişi'), findsOneWidget);
      expect(find.byTooltip('Aramayı temizle'), findsNothing);
    });

    testWidgets('süzgeç, arama ile birlikte; seçili çipe yeniden dokunmak '
        'değiştirmez; Tümü kaldırır', (tester) async {
      await openGuestsPage(tester, prepare: fillGuests);
      await _pickFilter(tester, 'Geliyor');
      expect(_shownNames(tester), ['Aydın Kaya', 'Ayşe Yılmaz', 'Çağla Er']);
      expect(find.text('3 kişi'), findsOneWidget);
      await _pickFilter(tester, 'Geliyor');
      expect(_shownNames(tester).length, 3);
      await _type(tester, 'ç');
      expect(_shownNames(tester), ['Çağla Er']);
      expect(find.text('“ç” için 1 sonuç'), findsOneWidget);
      await _pickFilter(tester, 'Gelmiyor');
      expect(
        find.text('Aramanla ve süzgeçle eşleşen davetli yok.'),
        findsOneWidget,
      );
      await _type(tester, '');
      await _pickFilter(tester, 'Tümü');
      expect(_shownNames(tester).length, 6);
    });

    testWidgets('satıra dokunmak düzenlemeyi, yüzen düğme yeniyi açar', (
      tester,
    ) async {
      await openGuestsPage(tester, prepare: fillGuests);
      await tester.tap(find.text('Burak Demir'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/dugunler/d1/davetliler/k3');
      await tester.tap(find.byTooltip('Kapat'));
      await tester.pumpAndSettle();
      await tester.tap(fab);
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/dugunler/d1/davetliler/yeni');
    });

    testWidgets('organizatörde çiftle aynı düğmeler', (tester) async {
      await openGuestsPage(
        tester,
        role: UserRole.organizer,
        prepare: fillGuests,
      );
      expect(fab, findsOneWidget);
      await tester.tap(_rowChip('Işık Can'));
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsOneWidget);
      await tester.tap(find.text('Bilgileri düzenle'));
      await tester.pumpAndSettle();
      expect(locationOf(tester), '/organizator/d1/davetliler/k5');
    });

    testWidgets('arşivde not; yüzen düğme yok; etiket ve satır dokunulamaz; '
        'arama çalışır', (tester) async {
      final semantics = tester.ensureSemantics();
      await openGuestsPage(
        tester,
        event: wedding(archived: true),
        prepare: fillGuests,
      );
      expect(
        find.text('Bu düğün arşivlendi. Davetliler yalnız görüntülenebilir.'),
        findsOneWidget,
      );
      expect(fab, findsNothing);
      expect(find.byIcon(Icons.expand_more), findsNothing);
      expect(find.bySemanticsLabel(RegExp('^Yanıtı değiştir')), findsNothing);
      await tester.tap(find.text('Burak Demir'));
      await tester.tap(_rowChip('Burak Demir'));
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsNothing);
      expect(locationOf(tester), '/dugunler/d1/davetliler');
      await _type(tester, 'bu');
      expect(_shownNames(tester), ['Burak Demir']);
      semantics.dispose();
    });

    testWidgets('SnackBar kullanılmaz', (tester) async {
      final b = await openGuestsPage(tester, prepare: fillGuests);
      await tester.tap(_rowChip('Işık Can'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Geliyor').last);
      await tester.pump();
      b.guests.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('AC-7.7 yanıt penceresi', () {
    Future<GuestSetup> openSheet(WidgetTester tester, String name) async {
      final b = await openGuestsPage(tester, prepare: fillGuests);
      await tester.tap(_rowChip(name));
      await tester.pumpAndSettle();
      return b;
    }

    Finder option(String status) => find.descendant(
      of: find.byType(StatusSheet),
      matching: find.widgetWithText(SheetOption, status),
    );

    testWidgets('ad, ipucu, üç seçenek; seçili seçenek işaretli', (
      tester,
    ) async {
      await openSheet(tester, 'Işık Can');
      expect(
        find.descendant(
          of: find.byType(StatusSheet),
          matching: find.text('Işık Can'),
        ),
        findsOneWidget,
      );
      expect(find.text('Yanıtı seç; hemen kaydedilir.'), findsOneWidget);
      expect(tester.widget<SheetOption>(option('Bekliyor')).selected, isTrue);
      expect(tester.widget<SheetOption>(option('Geliyor')).selected, isFalse);
    });

    testWidgets('seçili seçeneğe dokunmak yazmadan kapatır', (tester) async {
      final b = await openSheet(tester, 'Işık Can');
      await tester.tap(option('Bekliyor'));
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsNothing);
      expect(b.guests.writes, isEmpty);
    });

    testWidgets('seçim: yazma, gösterge, geri tuşu ve dışına dokunma '
        'kapatmaz; onayda kapanır', (tester) async {
      final b = await openSheet(tester, 'Işık Can');
      await tester.tap(option('Geliyor'));
      await tester.tap(option('Gelmiyor'), warnIfMissed: false);
      await tester.pump();
      expect(b.guests.writes.length, 1);
      expect(b.guests.lastWrite.kind, 'status');
      expect(b.guests.lastWrite.args, ('d1', 'k5', RsvpStatus.attending));
      expect(
        find.descendant(
          of: option('Geliyor'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.tapAt(const Offset(20, 20));
      await tester.pump();
      expect(find.byType(StatusSheet), findsOneWidget);
      b.guests.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsNothing);
    });

    testWidgets('10 saniyede onaysız da kapanır', (tester) async {
      await openSheet(tester, 'Işık Can');
      await tester.tap(option('Gelmiyor'));
      await tester.pump(const Duration(milliseconds: 9900));
      expect(find.byType(StatusSheet), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsNothing);
    });

    testWidgets('hata kutusu; pencere açık kalır ve yeniden denenir', (
      tester,
    ) async {
      final b = await openSheet(tester, 'Işık Can');
      await tester.tap(option('Gelmiyor'));
      await tester.pump();
      b.guests.lastWrite.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(find.text('Bu işlem için yetkin yok.'), findsOneWidget);
      expect(find.byType(StatusSheet), findsOneWidget);
      await tester.tap(option('Gelmiyor'));
      await tester.pump();
      expect(b.guests.writes.length, 2);
    });

    testWidgets('işlem yokken dışına dokunma kapatır', (tester) async {
      await openSheet(tester, 'Işık Can');
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsNothing);
    });

    testWidgets('davetli silinince ve düğün arşivlenince kapanır', (
      tester,
    ) async {
      final b = await openSheet(tester, 'Işık Can');
      b.guests.guests.emit(
        values([
          for (final g in fullGuests())
            if (g.id != 'k5') g,
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsNothing);

      await tester.tap(_rowChip('Burak Demir'));
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsOneWidget);
      b.events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(find.byType(StatusSheet), findsNothing);
      expect(fab, findsNothing);
    });
  });

  group('AC-8.8 masa bağlantısı', () {
    void prepare(GuestSetup b) {
      b.guests.guests.initial = values([
        konuk('k1', 'Ayşe Yılmaz', side: GuestSide.bride, table: 't1'),
        konuk('k2', 'Burak Demir', table: 'silinmis'),
        konuk('k3', 'Işık Can'),
      ]);
      b.guests.rsvps.initial = values([
        rsvp('k1', RsvpStatus.attending),
        rsvp('k2', RsvpStatus.attending),
        rsvp('k3', RsvpStatus.attending),
      ]);
      b.tables.tables.initial = values([
        SeatingTable(
          id: 't1',
          eventId: 'd1',
          label: 'Aile',
          capacity: 8,
          guestIds: const ['k1'],
        ),
      ]);
    }

    Finder option(String status) => find.descendant(
      of: find.byType(StatusSheet),
      matching: find.widgetWithText(SheetOption, status),
    );

    Future<GuestSetup> openSheet(
      WidgetTester tester,
      String name, {
      void Function(GuestSetup b)? extra,
    }) async {
      final b = await openGuestsPage(
        tester,
        prepare: (b) {
          prepare(b);
          extra?.call(b);
        },
      );
      await tester.tap(_rowChip(name));
      await tester.pumpAndSettle();
      return b;
    }

    testWidgets('satırda masa adı ve anlamsal etiketi; sahipsiz tableId '
        'adsız', (tester) async {
      final semantics = tester.ensureSemantics();
      await openGuestsPage(tester, prepare: prepare);
      expect(find.text('Gelin tarafı · Aile'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Ayşe Yılmaz, Gelin tarafı, Aile, Geliyor'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Burak Demir, Geliyor'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('masa akışı hatasında ekran değişmez', (tester) async {
      final b = await openGuestsPage(tester, prepare: prepare);
      b.tables.tables.fail(DataFailure.unknown);
      await tester.pumpAndSettle();
      expect(find.byType(GuestRowTile), findsNWidgets(3));
      expect(find.textContaining('yüklenemedi'), findsNothing);
    });

    testWidgets('masalı davetlide onay: Vazgeç yazmaz; onayda seat ile '
        'setStatus', (tester) async {
      final b = await openSheet(tester, 'Ayşe Yılmaz');
      await tester.tap(option('Gelmiyor'));
      await tester.pumpAndSettle();
      expect(find.text('Masadan çıkarılsın mı?'), findsOneWidget);
      expect(
        find.text('“Ayşe Yılmaz” için ayrılan koltuk (Aile) boşalacak.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(b.guests.writes, isEmpty);
      expect(find.byType(StatusSheet), findsOneWidget);
      await tester.tap(option('Gelmiyor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gelmiyor yap'));
      await tester.pump();
      expect(b.guests.lastWrite.args, ('d1', 'k1', RsvpStatus.declined));
      expect(b.guests.lastWrite.seat, const SeatRelease('t1'));
    });

    testWidgets('Geliyor\'a dokunmada ve masasız davetlide onay yok', (
      tester,
    ) async {
      final b = await openSheet(tester, 'Işık Can');
      await tester.tap(option('Bekliyor'));
      await tester.pump();
      expect(find.text('Masadan çıkarılsın mı?'), findsNothing);
      expect(b.guests.lastWrite.seat, isNull);
    });

    testWidgets('sahipsiz tableId\'de SeatRelease(null)', (tester) async {
      final b = await openSheet(tester, 'Burak Demir');
      await tester.tap(option('Bekliyor'));
      await tester.pumpAndSettle();
      expect(
        find.text('“Burak Demir” için ayrılan koltuk boşalacak.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Bekliyor yap'));
      await tester.pump();
      expect(b.guests.lastWrite.seat, const SeatRelease(null));
    });

    testWidgets('masa akışı gelmemişken ve hata vermişken onay açılmaz, '
        'yazılmaz', (tester) async {
      final b = await openSheet(
        tester,
        'Ayşe Yılmaz',
        extra: (b) => b.tables.tables.initial = null,
      );
      await tester.tap(option('Gelmiyor'));
      await tester.pumpAndSettle();
      expect(find.text('Masadan çıkarılsın mı?'), findsNothing);
      expect(
        find.text('Masa bilgisi yüklenemedi. Biraz sonra tekrar dene.'),
        findsOneWidget,
      );
      b.tables.tables.fail(DataFailure.network);
      await tester.pumpAndSettle();
      await tester.tap(option('Bekliyor'));
      await tester.pumpAndSettle();
      expect(find.text('Masadan çıkarılsın mı?'), findsNothing);
      expect(b.guests.writes, isEmpty);
    });
  });
}
