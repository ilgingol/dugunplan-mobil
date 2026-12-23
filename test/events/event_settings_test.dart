import 'dart:async';

import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/domain/organizer_code.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';
import 'package:dugunplan/features/events/presentation/event_form_screen.dart';
import 'package:dugunplan/features/events/presentation/event_screen.dart';
import 'package:dugunplan/features/events/presentation/event_settings_view.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/plan/presentation/plan_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import 'fakes.dart';

const _bad = 'Bu kod etkin bir organizatöre ait değil. Kodu kontrol et.';
const _late =
    'Değişiklik henüz sunucuya ulaşmadı. İnternet gelince gönderilecek.';

typedef Opened = (FakeEventRepository, FakeOrganizerCodeRepository);

Future<Opened> openSettings(
  WidgetTester tester, {
  WeddingEvent? event,
  FakeOrganizerCodeRepository? codes,
}) async {
  final e = event ?? wedding();
  final events = FakeEventRepository(
    owned: listOf([e]),
    docs: {e.id: docOf(e)},
  );
  final codeRepo = codes ?? FakeOrganizerCodeRepository();
  codeRepo.lookups['7K3Q9XMP'] = selin;
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(appUser()),
    events: events,
    codes: codeRepo,
    size: const Size(412, 1400),
  );
  // P-5.10: kart S07'yi açar; ayarlar S07'deki dişliden açılır.
  await tester.tap(find.text(e.title));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Düğün ayarları'));
  await tester.pumpAndSettle();
  expect(find.byType(EventSettingsView), findsOneWidget);
  return (events, codeRepo);
}

Finder get saveButton => find.widgetWithText(FilledButton, 'Kaydet');
Finder get addButton =>
    find.widgetWithText(FilledButton, 'Organizatör olarak ekle');

bool enabled(WidgetTester tester, Finder button) =>
    tester.widget<ButtonStyleButton>(button).onPressed != null;

Future<void> typeCode(WidgetTester tester, String text) async {
  await tester.enterText(field('Organizatör kodu'), text);
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('AC-4.10 kilitli tarih kutusunun kesik çizgisi zeminin üstünde '
      'görünür', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: const SizedBox(
                width: 300,
                child: LockedDateBox(date: '12 Haziran 2027'),
              ),
            ),
          ),
        ),
      ),
    );
    final outer = tester.getRect(find.byKey(key));
    final box = tester.getRect(
      find
          .descendant(
            of: find.byType(LockedDateBox),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      final size = (image.width, image.height);
      image.dispose();
      return (data!, size);
    });
    final (data, (width, _)) = bytes!;
    // Kutunun üst kenarındaki iki satırda beyaz olmayan pikselleri say.
    var dashed = 0;
    final top = (box.top - outer.top).round();
    for (var y = top; y <= top + 1; y++) {
      for (
        var x = (box.left - outer.left + 20).round();
        x < (box.right - outer.left - 20).round();
        x++
      ) {
        final i = (y * width + x) * 4;
        if (data.getUint8(i) < 250 ||
            data.getUint8(i + 1) < 250 ||
            data.getUint8(i + 2) < 250) {
          dashed++;
        }
      }
    }
    expect(dashed, greaterThan(50));
  });

  testWidgets('AC-4.10 öğeler ve kilitli tarih', (tester) async {
    final handle = tester.ensureSemantics();
    await openSettings(tester);
    expect(find.widgetWithText(AppBar, 'Düğün ayarları'), findsOneWidget);
    expect(find.byType(EventPreview), findsOneWidget);
    expect(fieldText(tester, 'Başlık'), 'Ayşe ile Mert');
    expect(fieldText(tester, 'Şehir'), 'İzmir');
    expect(find.byType(LockedDateBox), findsOneWidget);
    expect(
      find.bySemanticsLabel('Tarih, 12 Haziran 2027, değiştirilemez'),
      findsOneWidget,
    );
    await tester.tap(find.byType(LockedDateBox));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(find.text('Organizatör'), findsOneWidget);
    expect(find.text('Örnek: 7K3Q-9XMP'), findsOneWidget);
    expect(
      find.text(
        '8 karakterlik kodu organizatörün kendi panelinden sana gönderir.',
      ),
      findsOneWidget,
    );
    expect(find.text('Düğünü arşivle'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    handle.dispose();
  });

  testWidgets('AC-4.10 Kaydet yalnız geçerli değişiklikte etkin', (
    tester,
  ) async {
    await openSettings(tester);
    expect(enabled(tester, saveButton), isFalse);
    await tester.enterText(field('Başlık'), 'Ayşe ile Mert ');
    await tester.pump();
    expect(enabled(tester, saveButton), isFalse, reason: 'kırpılınca aynı');
    await tester.enterText(field('Başlık'), 'Yeni başlık');
    await tester.pump();
    expect(enabled(tester, saveButton), isTrue);
    expect(
      find.descendant(
        of: find.byType(EventPreview),
        matching: find.text('Yeni başlık'),
      ),
      findsOneWidget,
    );
    await tester.enterText(field('Başlık'), 'Y');
    await tester.pump();
    expect(enabled(tester, saveButton), isFalse);
    expect(
      find.text('Başlık 2 ile 80 karakter arasında olmalı.'),
      findsOneWidget,
    );
    await tester.enterText(field('Başlık'), '');
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(EventPreview),
        matching: find.text('Düğününün adı'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC-4.10 kaydetme onayı, süre aşımı ve geç onay', (tester) async {
    final (events, _) = await openSettings(tester);
    final gate = Completer<void>();
    events.gates['updateDetails'] = gate;
    await tester.enterText(field('Şehir'), ' Ankara ');
    await tester.pump();
    await tester.tap(saveButton);
    await tester.pump();
    expect(find.text('Kaydediliyor'), findsOneWidget);
    expect(events.args['updateDetails'], ['d1', 'Ayşe ile Mert', ' Ankara ']);
    expect(enabled(tester, addButton), isFalse);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Kaydediliyor'), findsNothing);
    expect(find.widgetWithText(InfoNote, _late), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(InfoNote, 'Değişiklikler kaydedildi.'),
      findsOneWidget,
    );
  });

  testWidgets('AC-4.10 onay gelince not; Şehirde bitti kaydeder', (
    tester,
  ) async {
    final (events, _) = await openSettings(tester);
    await tester.enterText(field('Şehir'), 'Ankara');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(events.count('updateDetails'), 1);
    expect(
      find.widgetWithText(InfoNote, 'Değişiklikler kaydedildi.'),
      findsOneWidget,
    );
  });

  testWidgets('AC-4.10 kaydetme hatası form kartında', (tester) async {
    final (events, _) = await openSettings(tester);
    events.errors['updateDetails'] = const EventException(
      EventFailure.permissionDenied,
    );
    await tester.enterText(field('Şehir'), 'Ankara');
    await tester.pump();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ErrorBox, 'Bu işlem için yetkin yok.'),
      findsOneWidget,
    );
  });

  testWidgets('AC-4.10 canlı güncelleme düzenlenen alanı ezmez', (
    tester,
  ) async {
    final (events, _) = await openSettings(tester);
    await tester.enterText(field('Başlık'), 'Benim başlığım');
    await tester.pump();
    events.emitDoc(
      docOf(wedding().copyWith(title: 'Başka cihaz', city: 'Bursa')),
    );
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'Başlık'), 'Benim başlığım');
    expect(fieldText(tester, 'Şehir'), 'Bursa');
  });

  group('AC-4.10 organizatör kodu', () {
    testWidgets('kod kendiliğinden kontrol edilir, organizatör görünür', (
      tester,
    ) async {
      final (_, codes) = await openSettings(tester);
      final gate = Completer<void>();
      codes.gates['lookup'] = gate;
      expect(enabled(tester, addButton), isFalse);
      await typeCode(tester, '7k3q-9xmp');
      expect(fieldText(tester, 'Organizatör kodu'), '7K3Q-9XMP');
      expect(codes.args['lookup'], ['7K3Q9XMP']);
      expect(find.text('Kod kontrol ediliyor'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Kod kontrol ediliyor'), findsNothing);
      final row = find.widgetWithText(OrganizerRow, 'Selin Kaya');
      expect(row, findsOneWidget);
      expect(tester.widget<OrganizerRow>(row).subtitle, 'Organizatör');
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(enabled(tester, addButton), isTrue);
    });

    testWidgets('bulunamayan kod alan hatası verir', (tester) async {
      final (_, codes) = await openSettings(tester);
      await typeCode(tester, 'ABCDEFGH');
      await tester.pumpAndSettle();
      expect(codes.count('lookup'), 1);
      expect(find.text(_bad), findsOneWidget);
      expect(enabled(tester, addButton), isFalse);
    });

    testWidgets('kendi uid’sine ait kod alan hatası verir', (tester) async {
      final (_, codes) = await openSettings(tester);
      codes.lookups['AAAABBBB'] = const OrganizerCode(
        code: 'AAAABBBB',
        uid: 'u1',
        displayName: 'Ayşe Yılmaz',
      );
      await typeCode(tester, 'AAAABBBB');
      await tester.pumpAndSettle();
      expect(find.text(_bad), findsOneWidget);
      expect(find.byType(OrganizerRow), findsNothing);
    });

    testWidgets('9 karakterlik geçersiz giriş lookup yapmadan hata verir', (
      tester,
    ) async {
      final (_, codes) = await openSettings(tester);
      await typeCode(tester, '0K3Q-9XMP');
      expect(codes.count('lookup'), 0);
      expect(find.text(_bad), findsOneWidget);
      await typeCode(tester, '7K3Q');
      expect(find.text(_bad), findsNothing);
    });

    testWidgets('paylaşım metni yapıştırılınca koda dönüşür', (tester) async {
      final (_, codes) = await openSettings(tester);
      await typeCode(tester, 'DüğünPlan organizatör kodum: 7K3Q-9XMP');
      expect(fieldText(tester, 'Organizatör kodu'), '7K3Q-9XMP');
      expect(codes.args['lookup'], ['7K3Q9XMP']);
    });

    testWidgets('alan yalnız harf, rakam ve tire alır; en çok 9', (
      tester,
    ) async {
      await openSettings(tester);
      await typeCode(tester, 'ab cd*efgh');
      expect(fieldText(tester, 'Organizatör kodu'), 'ABCDEFGH');
      await typeCode(tester, 'ABCD-EFGHJ');
      expect(fieldText(tester, 'Organizatör kodu'), 'ABCD-EFGH');
    });

    const lookupTexts = {
      EventFailure.network:
          'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
      EventFailure.permissionDenied: 'Bu işlem için yetkin yok.',
      EventFailure.unknown: 'Bir sorun oluştu. Tekrar dene.',
    };
    for (final MapEntry(key: failure, value: text) in lookupTexts.entries) {
      testWidgets('lookup ${failure.name} hatası kart hata kutusunda', (
        tester,
      ) async {
        final (_, codes) = await openSettings(tester);
        codes.errors['lookup'] = EventException(failure);
        await typeCode(tester, '7K3Q9XMP');
        await tester.pumpAndSettle();
        expect(find.widgetWithText(ErrorBox, text), findsOneWidget);
        expect(find.text(_bad), findsNothing);
        expect(enabled(tester, addButton), isFalse);
        await typeCode(tester, '7K3Q');
        expect(find.byType(ErrorBox), findsNothing);
      });
    }

    testWidgets('alan değişince eski lookup sonucu yok sayılır', (
      tester,
    ) async {
      final (_, codes) = await openSettings(tester);
      final gate = Completer<void>();
      codes.gates['lookup'] = gate;
      await typeCode(tester, '7K3Q9XMP');
      await typeCode(tester, '7K3Q9XM');
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(OrganizerRow), findsNothing);
      expect(enabled(tester, addButton), isFalse);
    });

    testWidgets('ekleme: Ekleniyor, onay notu', (tester) async {
      final (events, _) = await openSettings(tester);
      final gate = Completer<void>();
      events.gates['assignOrganizer'] = gate;
      await typeCode(tester, '7K3Q9XMP');
      await tester.pumpAndSettle();
      await tester.tap(addButton);
      await tester.pump();
      expect(find.text('Ekleniyor'), findsOneWidget);
      expect(events.args['assignOrganizer'], ['d1', selin]);
      expect(enabled(tester, saveButton), isFalse);
      // İkinci dokunuş işlem başlatmaz.
      await tester.tap(find.text('Ekleniyor'), warnIfMissed: false);
      await tester.pump();
      expect(events.count('assignOrganizer'), 1);
      events.emitDoc(docOf(wedding(organizer: selin), pending: true));
      gate.complete();
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(InfoNote, 'Organizatör eklendi.'),
        findsOneWidget,
      );
      final row = tester.widget<OrganizerRow>(find.byType(OrganizerRow));
      expect(row.subtitle, 'Bu düğünün organizatörü');
      expect(row.check, isFalse);
    });

    testWidgets('ekleme süre aşımında gecikme notu', (tester) async {
      final (events, _) = await openSettings(tester);
      events.gates['assignOrganizer'] = Completer<void>();
      await typeCode(tester, '7K3Q9XMP');
      await tester.pumpAndSettle();
      await tester.tap(addButton);
      await tester.pump(const Duration(seconds: 10));
      await tester.pump();
      expect(find.widgetWithText(InfoNote, _late), findsOneWidget);
    });

    testWidgets('permissionDenied atama alan hatası verir', (tester) async {
      final (events, _) = await openSettings(tester);
      events.errors['assignOrganizer'] = const EventException(
        EventFailure.permissionDenied,
      );
      await typeCode(tester, '7K3Q9XMP');
      await tester.pumpAndSettle();
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      expect(find.text(_bad), findsOneWidget);
      expect(find.byType(ErrorBox), findsNothing);
    });

    testWidgets('network atama hatası kart hata kutusunda', (tester) async {
      final (events, _) = await openSettings(tester);
      events.errors['assignOrganizer'] = const EventException(
        EventFailure.network,
      );
      await typeCode(tester, '7K3Q9XMP');
      await tester.pumpAndSettle();
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(
          ErrorBox,
          'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('kaldırma: Kaldırılıyor, not ve boş kod alanı', (tester) async {
      final (events, _) = await openSettings(
        tester,
        event: wedding(organizer: selin),
      );
      expect(find.text('Bu düğünün organizatörü'), findsOneWidget);
      expect(field('Organizatör kodu'), findsNothing);
      final gate = Completer<void>();
      events.gates['removeOrganizer'] = gate;
      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Organizatörü kaldır'),
      );
      await tester.pump();
      expect(find.text('Kaldırılıyor'), findsOneWidget);
      expect(events.args['removeOrganizer'], ['d1']);
      events.emitDoc(docOf(wedding(), pending: true));
      gate.complete();
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(InfoNote, 'Organizatör kaldırıldı.'),
        findsOneWidget,
      );
      expect(fieldText(tester, 'Organizatör kodu'), '');
    });
  });

  group('AC-4.10 arşivleme', () {
    testWidgets('Vazgeçte değişiklik yok', (tester) async {
      final (events, _) = await openSettings(tester);
      await tester.tap(find.text('Düğünü arşivle'));
      await tester.pumpAndSettle();
      expect(find.text('Düğünü arşivle?'), findsOneWidget);
      expect(
        find.text(
          'Arşivlenen düğün listende kalır, ama bilgileri değiştirilemez ve planlama yapılamaz.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(events.count('archive'), 0);
      expect(find.byType(EventScreen), findsOneWidget);
    });

    testWidgets('Arşivle çağrılır ve sayfa S07ye döner', (tester) async {
      final (events, _) = await openSettings(tester);
      await tester.tap(find.text('Düğünü arşivle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arşivle'));
      await tester.pumpAndSettle();
      expect(events.args['archive'], ['d1']);
      events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(find.byType(EventSettingsView), findsNothing);
      expect(find.byType(PlanView), findsOneWidget);
      expect(
        find.text('Bu düğün arşivlendi. Plan yalnız görüntülenebilir.'),
        findsOneWidget,
      );
      expect(find.byType(EventsScreen), findsNothing);
    });

    testWidgets('onay 10 saniyede gelmezse de sayfa kapanır', (tester) async {
      final (events, _) = await openSettings(tester);
      events.gates['archive'] = Completer<void>();
      await tester.tap(find.text('Düğünü arşivle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arşivle'));
      await tester.pump(const Duration(seconds: 9));
      expect(find.byType(EventScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(EventSettingsView), findsNothing);
      expect(find.byType(PlanView), findsOneWidget);
    });

    testWidgets('hata olursa sayfa açık kalır, hata form kartında', (
      tester,
    ) async {
      final (events, _) = await openSettings(tester);
      events.errors['archive'] = const EventException(EventFailure.unknown);
      await tester.tap(find.text('Düğünü arşivle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arşivle'));
      await tester.pumpAndSettle();
      expect(find.byType(EventScreen), findsOneWidget);
      expect(
        find.widgetWithText(ErrorBox, 'Bir sorun oluştu. Tekrar dene.'),
        findsOneWidget,
      );
    });
  });
}
