import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/guests/presentation/guest_form_screen.dart';
import 'package:dugunplan/features/guests/presentation/guests_screen.dart';
import 'package:dugunplan/features/guests/presentation/widgets/guest_widgets.dart';
import 'package:dugunplan/features/seating/domain/seat_release.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import '../events/fakes.dart';
import '../plan/fakes.dart';
import 'guests_helpers.dart';

Finder get _save => find.widgetWithText(FilledButton, 'Kaydet');
Finder get _saving => find.widgetWithText(FilledButton, 'Kaydediliyor');
Finder get _saveNew =>
    find.widgetWithText(OutlinedButton, 'Kaydet ve yenisini ekle');
Finder get _delete => find.widgetWithText(TextButton, 'Davetliyi sil');
Finder get _closeButton => find.byTooltip('Kapat');
Finder get _name => field('Ad');
Finder get _phone => field('Telefon (isteğe bağlı)');

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<ButtonStyleButton>(button).onPressed != null;

bool _closeEnabled(WidgetTester tester) =>
    tester
        .widget<IconButton>(
          find.ancestor(of: _closeButton, matching: find.byType(IconButton)),
        )
        .onPressed !=
    null;

Finder _side(String label) => find.widgetWithText(SideChip, label);
Finder _response(String label) => find.widgetWithText(ResponseTile, label);

bool _sideSelected(WidgetTester tester, String label) =>
    tester.widget<SideChip>(_side(label)).selected;
bool _responseSelected(WidgetTester tester, String label) =>
    tester.widget<ResponseTile>(_response(label)).selected;

(Guest, RsvpStatus?) _saved(GuestSetup b) =>
    b.guests.lastWrite.args as (Guest, RsvpStatus?);

const _sameNote =
    'Listede “Ayşe Yılmaz” adında biri zaten var. Aynı kişi değilse yine de '
    'kaydedebilirsin.';

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

void main() {
  group('AC-7.8 yeni davetli', () {
    testWidgets('başlık, alanlar, ipucu; silme düğmesi yok; Bekliyor seçili', (
      tester,
    ) async {
      await openGuestsPage(tester, open: 'new');
      expect(find.text('Yeni davetli'), findsOneWidget);
      expect(_name, findsOneWidget);
      expect(_phone, findsOneWidget);
      expect(find.text('Taraf (isteğe bağlı)'), findsOneWidget);
      expect(find.text('Yanıt'), findsOneWidget);
      expect(find.text('05xx xxx xx xx'), findsOneWidget);
      expect(
        find.text('Her kişiyi ayrı ekle; aile için her kişi ayrı kayıt olur.'),
        findsOneWidget,
      );
      expect(_saveNew, findsOneWidget);
      expect(_delete, findsNothing);
      expect(_responseSelected(tester, 'Bekliyor'), isTrue);
      expect(find.text('0/80'), findsOneWidget);
    });

    testWidgets('ad ve telefon hataları ilk gönderimde çıkar, yazdıkça '
        'güncellenir', (tester) async {
      final b = await openGuestsPage(tester, open: 'new');
      await tester.enterText(_phone, '0532');
      await tester.pump();
      expect(find.text('Adı yaz.'), findsNothing);
      await _tapVisible(tester, _save);
      expect(find.text('Adı yaz.'), findsOneWidget);
      expect(
        find.text('Telefonu 10–15 rakamla yaz; başta + olabilir.'),
        findsOneWidget,
      );
      expect(b.guests.writes, isEmpty);
      await tester.enterText(_name, '   ');
      await tester.pump();
      expect(find.text('Adı yaz.'), findsOneWidget);
      await tester.enterText(_name, 'Ali');
      await tester.enterText(_phone, '0532 123 45 6a');
      await tester.pump();
      expect(find.text('Adı yaz.'), findsNothing);
      expect(
        find.text('Telefonu 10–15 rakamla yaz; başta + olabilir.'),
        findsOneWidget,
      );
      await tester.enterText(_phone, '');
      await tester.pump();
      expect(
        find.text('Telefonu 10–15 rakamla yaz; başta + olabilir.'),
        findsNothing,
      );
    });

    testWidgets('sayaç ve 80 sınırı', (tester) async {
      await openGuestsPage(tester, open: 'new');
      await tester.enterText(_name, 'a' * 90);
      await tester.pump();
      expect(fieldText(tester, 'Ad').length, 80);
      expect(find.text('80/80'), findsOneWidget);
    });

    testWidgets('aynı ad uyarısı: görünür, güncellenir, kaydı engellemez', (
      tester,
    ) async {
      final b = await openGuestsPage(tester, open: 'new', prepare: fillGuests);
      await tester.enterText(_name, '  ayşe   YILMAZ ');
      await tester.pump();
      expect(find.text(_sameNote), findsOneWidget);
      await tester.enterText(_name, 'Ayşe Yıl');
      await tester.pump();
      expect(find.text(_sameNote), findsNothing);
      await tester.enterText(_name, 'ayşe yılmaz');
      await tester.pump();
      await _tapVisible(tester, _save);
      expect(b.guests.writes.length, 1);
      expect(_saved(b).$1.name, 'ayşe yılmaz');
    });

    testWidgets('davetliler gelmemişse uyarı yoktur', (tester) async {
      await openGuestsPage(
        tester,
        open: 'new',
        prepare: (b) {
          fillGuests(b);
          b.guests.guests.initial = null;
        },
        settle: false,
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(_name, 'Ayşe Yılmaz');
      await tester.pump();
      expect(find.text(_sameNote), findsNothing);
    });

    testWidgets('taraf seçimi ve kaldırılması; yanıt tek seçimli', (
      tester,
    ) async {
      await openGuestsPage(tester, open: 'new');
      await _tapVisible(tester, _side('Gelin tarafı'));
      expect(_sideSelected(tester, 'Gelin tarafı'), isTrue);
      await _tapVisible(tester, _side('Ortak'));
      expect(_sideSelected(tester, 'Gelin tarafı'), isFalse);
      expect(_sideSelected(tester, 'Ortak'), isTrue);
      await _tapVisible(tester, _side('Ortak'));
      expect(_sideSelected(tester, 'Ortak'), isFalse);
      await _tapVisible(tester, _response('Geliyor'));
      expect(_responseSelected(tester, 'Geliyor'), isTrue);
      expect(_responseSelected(tester, 'Bekliyor'), isFalse);
      await _tapVisible(tester, _response('Geliyor'));
      expect(_responseSelected(tester, 'Geliyor'), isTrue);
    });

    testWidgets('collapse edilmiş ad, sıkıştırılmış telefon, taraf; tek '
        'kimlik; onayda S10\'a dönüş', (tester) async {
      final b = await openGuestsPage(tester, open: 'new');
      await tester.enterText(_name, '  Ayşe    Yılmaz ');
      await tester.enterText(_phone, '0532 123 45 67');
      await _tapVisible(tester, _side('Damat tarafı'));
      await _tapVisible(tester, _response('Geliyor'));
      await _tapVisible(tester, _save);
      expect(b.guests.writes.length, 1);
      final (guest, status) = _saved(b);
      expect(guest.id, 'n1');
      expect(guest.eventId, 'd1');
      expect(guest.name, 'Ayşe Yılmaz');
      expect(guest.phone, '05321234567');
      expect(guest.side, GuestSide.groom);
      expect(guest.tableId, isNull);
      expect(status, RsvpStatus.attending);
      expect(_saving, findsOneWidget);
      b.guests.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsNothing);
      expect(find.byType(GuestsScreen), findsOneWidget);
      expect(locationOf(tester), '/dugunler/d1/davetliler');
    });

    testWidgets('boş isteğe bağlı alanlar yazılmaz; hata sonrası aynı kimlik, '
        'girilenler korunur', (tester) async {
      final b = await openGuestsPage(tester, open: 'new');
      await tester.enterText(_name, 'Ali');
      await tester.enterText(_phone, '   ');
      await _tapVisible(tester, _save);
      final (first, status) = _saved(b);
      expect(first.toMap().keys, unorderedEquals(['eventId', 'name']));
      expect(status, RsvpStatus.pending);
      b.guests.lastWrite.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
      expect(fieldText(tester, 'Ad'), 'Ali');
      await _tapVisible(tester, _save);
      expect(b.guests.writes.length, 2);
      expect(_saved(b).$1.id, first.id);
    });

    testWidgets('Kaydet ve yenisini ekle: başarı satırı, boş alanlar, korunan '
        'taraf, Bekliyor, yeni kimlik ve odak', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openGuestsPage(tester, open: 'new');
      await tester.enterText(_name, 'Ayşe Yılmaz');
      await tester.enterText(_phone, '05321234567');
      await _tapVisible(tester, _side('Gelin tarafı'));
      await _tapVisible(tester, _response('Geliyor'));
      await _tapVisible(tester, _saveNew);
      expect(_saved(b).$1.id, 'n1');
      expect(
        find.widgetWithText(OutlinedButton, 'Kaydediliyor'),
        findsOneWidget,
      );
      b.guests.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsOneWidget);
      expect(find.text('“Ayşe Yılmaz” eklendi.'), findsOneWidget);
      expect(fieldText(tester, 'Ad'), '');
      expect(fieldText(tester, 'Telefon (isteğe bağlı)'), '');
      expect(_sideSelected(tester, 'Gelin tarafı'), isTrue);
      expect(_responseSelected(tester, 'Bekliyor'), isTrue);
      expect(find.text('Adı yaz.'), findsNothing);
      final focus = tester
          .widget<EditableText>(
            find.descendant(of: _name, matching: find.byType(EditableText)),
          )
          .focusNode;
      expect(focus.hasFocus, isTrue);
      await tester.enterText(_name, 'Mert Kaya');
      await _tapVisible(tester, _save);
      expect(find.text('“Ayşe Yılmaz” eklendi.'), findsNothing);
      final (second, status) = _saved(b);
      expect(second.id, 'n2');
      expect(second.side, GuestSide.bride);
      expect(status, RsvpStatus.pending);
      semantics.dispose();
    });

    testWidgets('10 saniyede onaysız da S10\'a dönülür', (tester) async {
      await openGuestsPage(tester, open: 'new');
      await tester.enterText(_name, 'Ali');
      await _tapVisible(tester, _save);
      await tester.pump(const Duration(milliseconds: 9900));
      expect(find.byType(GuestFormScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsNothing);
      expect(find.byType(GuestsScreen), findsOneWidget);
    });

    testWidgets('işlem sürerken düğmeler devre dışı, alanlar düzenlenebilir; '
        'iki hızlı dokunuş tek yazma; geri tuşu kapatmaz', (tester) async {
      final b = await openGuestsPage(tester, open: 'new');
      await tester.enterText(_name, 'Ali');
      await tester.ensureVisible(_save);
      await tester.pump();
      await tester.tap(_save);
      await tester.tap(_save, warnIfMissed: false);
      await tester.pump();
      expect(b.guests.writes.length, 1);
      expect(_enabled(tester, _saving), isFalse);
      expect(_enabled(tester, _saveNew), isFalse);
      expect(_closeEnabled(tester), isFalse);
      await tester.enterText(_name, 'Ali Can');
      await tester.pump();
      expect(fieldText(tester, 'Ad'), 'Ali Can');
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(GuestFormScreen), findsOneWidget);
    });

    testWidgets('Kapat kaydetmeden kapatır', (tester) async {
      final b = await openGuestsPage(tester, open: 'new');
      await tester.enterText(_name, 'Ali');
      await tester.tap(_closeButton);
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsNothing);
      expect(b.guests.writes, isEmpty);
    });
  });

  group('AC-7.8 düzenleme', () {
    void prepare(GuestSetup b) {
      b.guests.guests.initial = values([
        konuk('k1', 'Ayşe Yılmaz', phone: '05321234567', side: GuestSide.bride),
        konuk('k2', 'Mert Kaya', table: 't1'),
      ]);
      b.guests.rsvps.initial = values([
        rsvp('k1', RsvpStatus.attending),
        rsvp('k2', RsvpStatus.attending),
      ]);
      // P-8.9: k2'nin masası.
      b.tables.tables.initial = values([
        SeatingTable(
          id: 't1',
          eventId: 'd1',
          label: 'Aile',
          capacity: 8,
          guestIds: const ['k2'],
        ),
      ]);
    }

    testWidgets('ilk değerler; Kaydet yalnız değişiklikte etkin; ipucu ve '
        'Kaydet ve yenisini ekle yok', (tester) async {
      await openGuestsPage(tester, open: 'k1', prepare: prepare);
      expect(find.text('Davetliyi düzenle'), findsOneWidget);
      expect(fieldText(tester, 'Ad'), 'Ayşe Yılmaz');
      expect(fieldText(tester, 'Telefon (isteğe bağlı)'), '0532 123 45 67');
      expect(_sideSelected(tester, 'Gelin tarafı'), isTrue);
      expect(_responseSelected(tester, 'Geliyor'), isTrue);
      expect(_saveNew, findsNothing);
      expect(
        find.text('Her kişiyi ayrı ekle; aile için her kişi ayrı kayıt olur.'),
        findsNothing,
      );
      expect(_enabled(tester, _save), isFalse);
      await tester.enterText(_name, ' Ayşe  Yılmaz ');
      await tester.pump();
      expect(_enabled(tester, _save), isFalse);
      await tester.enterText(_phone, '05321234567');
      await tester.pump();
      expect(_enabled(tester, _save), isFalse);
      await _tapVisible(tester, _response('Bekliyor'));
      expect(_enabled(tester, _save), isTrue);
      await _tapVisible(tester, _response('Geliyor'));
      expect(_enabled(tester, _save), isFalse);
      await _tapVisible(tester, _side('Ortak'));
      expect(_enabled(tester, _save), isTrue);
    });

    testWidgets('aynı ad uyarısı kendisini saymaz', (tester) async {
      await openGuestsPage(tester, open: 'k1', prepare: prepare);
      expect(find.text(_sameNote), findsNothing);
      await tester.enterText(_name, 'Mert Kaya');
      await tester.pump();
      expect(find.textContaining('“Mert Kaya” adında'), findsOneWidget);
    });

    testWidgets('yalnız ad değişince yanıt yazılmaz; telefon ve taraf '
        'kaldırılır; aynı kimlik', (tester) async {
      final b = await openGuestsPage(tester, open: 'k1', prepare: prepare);
      await tester.enterText(_name, 'Ayşe Kaya');
      await tester.enterText(_phone, '');
      await _tapVisible(tester, _side('Gelin tarafı'));
      await _tapVisible(tester, _save);
      final (guest, status) = _saved(b);
      expect(guest.id, 'k1');
      expect(guest.name, 'Ayşe Kaya');
      expect(guest.toMap().keys, unorderedEquals(['eventId', 'name']));
      expect(status, isNull);
      b.guests.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(GuestsScreen), findsOneWidget);
    });

    testWidgets('P-8.9: masalı davetlinin yanıtı Geliyor\'dan çıkınca onaydan '
        'sonra koltuk boşalır', (tester) async {
      final b = await openGuestsPage(tester, open: 'k2', prepare: prepare);
      await _tapVisible(tester, _response('Bekliyor'));
      await _tapVisible(tester, _save);
      await tester.pumpAndSettle();
      expect(find.text('Masadan çıkarılsın mı?'), findsOneWidget);
      expect(
        find.text('“Mert Kaya” için ayrılan koltuk (Aile) boşalacak.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Bekliyor yap'));
      await tester.pump();
      final (guest, status) = _saved(b);
      expect(guest.tableId, isNull);
      expect(status, RsvpStatus.pending);
      expect(b.guests.lastWrite.seat, const SeatRelease('t1'));
    });

    testWidgets('P-8.9: Vazgeç\'te yazılmaz; yalnız ad değişince tableId '
        'korunur', (tester) async {
      final b = await openGuestsPage(tester, open: 'k2', prepare: prepare);
      await _tapVisible(tester, _response('Gelmiyor'));
      await _tapVisible(tester, _save);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(b.guests.writes, isEmpty);
      await _tapVisible(tester, _response('Geliyor'));
      await tester.enterText(find.byType(TextField).first, 'Mert Kaya Er');
      await _tapVisible(tester, _save);
      await tester.pump();
      final (guest, status) = _saved(b);
      expect(guest.tableId, 't1');
      expect(status, isNull);
      expect(b.guests.lastWrite.seat, isNull);
    });

    testWidgets('P-8.9: masa akışı görüntü vermemişse yazılmaz ve hata '
        'görünür', (tester) async {
      final b = await openGuestsPage(
        tester,
        open: 'k2',
        prepare: (b) {
          prepare(b);
          b.tables.tables.initial = null;
        },
      );
      await _tapVisible(tester, _response('Gelmiyor'));
      await _tapVisible(tester, _save);
      await tester.pumpAndSettle();
      expect(find.text('Masadan çıkarılsın mı?'), findsNothing);
      expect(
        find.text('Masa bilgisi yüklenemedi. Biraz sonra tekrar dene.'),
        findsOneWidget,
      );
      expect(b.guests.writes, isEmpty);
    });

    testWidgets('P-8.9: masalı davetli silinirken koltuk boşalır', (
      tester,
    ) async {
      final b = await openGuestsPage(tester, open: 'k2', prepare: prepare);
      await _tapVisible(tester, _delete);
      await tester.pumpAndSettle();
      expect(
        find.text(
          '“Mert Kaya” ve yanıtı silinecek; ayrılan koltuk (Aile) boşalacak. '
          'Bu işlem geri alınamaz.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Sil'));
      await tester.pump();
      expect(b.guests.lastWrite.args, ('k2', true));
      expect(b.guests.lastWrite.seat, const SeatRelease('t1'));
    });

    testWidgets('yanıt akışı davetliden sonra gelirken form bekler ve gerçek '
        'yanıtla dolar', (tester) async {
      final semantics = tester.ensureSemantics();
      final b = await openGuestsPage(
        tester,
        open: 'k1',
        prepare: (b) {
          prepare(b);
          b.guests.rsvps.initial = null;
        },
      );
      expect(find.bySemanticsLabel('Davetli yükleniyor'), findsOneWidget);
      b.guests.rsvps.emit(values<Rsvp>(const [], cache: true));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Davetli yükleniyor'), findsOneWidget);
      b.guests.rsvps.emit(values([rsvp('k1', RsvpStatus.declined)]));
      await tester.pumpAndSettle();
      expect(_responseSelected(tester, 'Gelmiyor'), isTrue);
      semantics.dispose();
    });

    testWidgets('sunucuda yanıtı olmayan davetli Bekliyor görünür; silmede '
        'hasRsvp false', (tester) async {
      final b = await openGuestsPage(
        tester,
        open: 'k1',
        prepare: (b) {
          prepare(b);
          b.guests.rsvps.initial = values<Rsvp>(const []);
        },
      );
      expect(_responseSelected(tester, 'Bekliyor'), isTrue);
      await _tapVisible(tester, _delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pump();
      expect(b.guests.lastWrite.args, ('k1', false));
    });

    testWidgets('önbellekten hemen dolar; sonraki görüntüler yazılanı '
        'değiştirmez', (tester) async {
      final b = await openGuestsPage(
        tester,
        open: 'k1',
        prepare: (b) {
          b.guests.guests.initial = values([
            konuk('k1', 'Ayşe Yılmaz'),
          ], cache: true);
          b.guests.rsvps.initial = values([
            rsvp('k1', RsvpStatus.attending),
          ], cache: true);
        },
      );
      expect(fieldText(tester, 'Ad'), 'Ayşe Yılmaz');
      await tester.enterText(_name, 'Ayşe Er');
      b.guests.guests.emit(values([konuk('k1', 'Başka Ad')]));
      await tester.pumpAndSettle();
      expect(fieldText(tester, 'Ad'), 'Ayşe Er');
    });

    testWidgets('davetli bulunmadan akış hatası: hata metni ve Tekrar dene', (
      tester,
    ) async {
      final b = await openGuestsPage(
        tester,
        open: 'k1',
        prepare: (b) {
          prepare(b);
          b.guests.guests.initial = null;
        },
      );
      b.guests.guests.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(
        find.text('Davetli yüklenemedi. Bu bölümü görme yetkin yok.'),
        findsOneWidget,
      );
      b.guests.guests.initial = values([konuk('k1', 'Ayşe Yılmaz')]);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      expect(fieldText(tester, 'Ad'), 'Ayşe Yılmaz');
    });

    testWidgets('sunucuda davetli yoksa sayfa kapanır', (tester) async {
      final b = await openGuestsPage(tester, open: 'k1', prepare: prepare);
      b.guests.guests.emit(values([konuk('k2', 'Mert Kaya')]));
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsNothing);
      expect(find.byType(GuestsScreen), findsOneWidget);
    });

    testWidgets('10 saniyede bulunamazsa sayfa kapanır', (tester) async {
      await openGuestsPage(
        tester,
        open: 'k9',
        settle: false,
        prepare: (b) {
          b.guests.guests.initial = values([konuk('k1', 'Ayşe')], cache: true);
        },
      );
      await tester.pump(const Duration(milliseconds: 9800));
      expect(find.byType(GuestFormScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsNothing);
      expect(find.byType(GuestsScreen), findsOneWidget);
    });
  });

  group('AC-7.8 silme', () {
    void prepare(GuestSetup b) {
      b.guests.guests.initial = values([konuk('k1', 'Ayşe Yılmaz')]);
      b.guests.rsvps.initial = values([rsvp('k1', RsvpStatus.attending)]);
    }

    testWidgets('onay metni; Vazgeç silmez', (tester) async {
      final b = await openGuestsPage(tester, open: 'k1', prepare: prepare);
      await _tapVisible(tester, _delete);
      await tester.pumpAndSettle();
      expect(find.text('Davetliyi sil?'), findsOneWidget);
      expect(
        find.text('“Ayşe Yılmaz” ve yanıtı silinecek. Bu işlem geri alınamaz.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(b.guests.writes, isEmpty);
    });

    testWidgets('Sil: Siliniyor, düğmeler kapalı, yerel silme sayfayı '
        'kapatmaz; onayda dönüş', (tester) async {
      final b = await openGuestsPage(tester, open: 'k1', prepare: prepare);
      await _tapVisible(tester, _delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pump();
      expect(b.guests.lastWrite.kind, 'delete');
      expect(b.guests.lastWrite.args, ('k1', true));
      expect(find.text('Siliniyor'), findsOneWidget);
      expect(_closeEnabled(tester), isFalse);
      expect(_enabled(tester, _save), isFalse);
      b.guests.guests.emit(values<Guest>(const []));
      await tester.pump();
      expect(find.byType(GuestFormScreen), findsOneWidget);
      b.guests.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsNothing);
      expect(find.byType(GuestsScreen), findsOneWidget);
    });

    testWidgets('silme hatası hata kutusunda; sayfa açık kalır', (
      tester,
    ) async {
      final b = await openGuestsPage(tester, open: 'k1', prepare: prepare);
      await _tapVisible(tester, _delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pump();
      b.guests.lastWrite.fail(DataFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(find.text('Bu işlem için yetkin yok.'), findsOneWidget);
      expect(find.byType(GuestFormScreen), findsOneWidget);
      expect(find.text('Davetliyi sil'), findsOneWidget);
    });
  });

  group('AC-7.8 düğün belgesi', () {
    testWidgets('arşivlenince sayfa kapanır', (tester) async {
      final b = await openGuestsPage(tester, open: 'new');
      b.events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsNothing);
      expect(find.byType(GuestsScreen), findsOneWidget);
    });

    testWidgets('network hatasında "Düğün yüklenemedi."', (tester) async {
      final b = await openGuestsPage(tester, open: 'new');
      b.events.failDoc(const EventException(EventFailure.network));
      await tester.pumpAndSettle();
      expect(find.text('Düğün yüklenemedi.'), findsOneWidget);
    });

    testWidgets('permission-denied başlangıç sayfasına döndürür', (
      tester,
    ) async {
      final b = await openGuestsPage(tester, open: 'new');
      b.events.failDoc(const EventException(EventFailure.permissionDenied));
      await tester.pumpAndSettle();
      expect(find.byType(GuestFormScreen), findsNothing);
      expect(find.byType(EventsScreen), findsOneWidget);
    });

    testWidgets('SnackBar kullanılmaz', (tester) async {
      final b = await openGuestsPage(tester, open: 'new');
      await tester.enterText(_name, 'Ali');
      await _tapVisible(tester, _save);
      b.guests.lastWrite.ack();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
