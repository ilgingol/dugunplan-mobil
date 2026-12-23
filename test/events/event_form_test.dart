import 'dart:async';

import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/domain/event_rules.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';
import 'package:dugunplan/features/events/presentation/event_form_screen.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/events/presentation/widgets/wedding_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import 'fakes.dart';

Future<FakeEventRepository> openForm(WidgetTester tester) async {
  final events = FakeEventRepository();
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(appUser()),
    events: events,
  );
  await tester.tap(find.widgetWithText(FilledButton, 'Düğün oluştur'));
  await tester.pumpAndSettle();
  expect(find.byType(EventFormScreen), findsOneWidget);
  return events;
}

Finder previewText(String text) =>
    find.descendant(of: find.byType(EventPreview), matching: find.text(text));

Future<void> pickDay(WidgetTester tester, String day) async {
  await tester.tap(field('Tarih'));
  await tester.pumpAndSettle();
  final dialog = find.byType(DatePickerDialog);
  await tester.tap(find.descendant(of: dialog, matching: find.text(day)));
  await tester.pump();
  final ok = MaterialLocalizations.of(tester.element(dialog)).okButtonLabel;
  await tester.tap(find.descendant(of: dialog, matching: find.text(ok)));
  await tester.pumpAndSettle();
}

Future<void> fill(WidgetTester tester) async {
  await tester.enterText(field('Başlık'), '  Ayşe ile Mert  ');
  await pickDay(tester, '20');
  await tester.enterText(field('Şehir'), ' İzmir ');
  await tester.pump();
}

Future<void> submit(WidgetTester tester) async {
  final button = find.byType(PrimaryButton);
  await tester.ensureVisible(button);
  await tester.tap(button);
}

void main() {
  testWidgets('AC-4.9 öğeler sırasıyla görünür', (tester) async {
    await openForm(tester);
    expect(find.widgetWithText(AppBar, 'Yeni düğün'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    final order = [
      find.text('Önizleme'),
      find.byType(EventPreview),
      find.text('Başlık'),
      find.text('Tarih'),
      find.text('Şehir'),
      find.text('Düğün tarihi oluşturduktan sonra değiştirilemez.'),
      find.widgetWithText(FilledButton, 'Düğünü oluştur'),
    ];
    final tops = [for (final f in order) tester.getTopLeft(f).dy];
    expect([...tops]..sort(), tops);
    expect(find.text('Gün seç'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('AC-4.9 önizleme canlı güncellenir; dört tarih satırı', (
    tester,
  ) async {
    await openForm(tester);
    expect(previewText('Düğününün adı'), findsOneWidget);
    expect(previewText('Tarih ve şehir'), findsOneWidget);
    // Tarih yokken bugünün mevsimi (Ocak → kış) ve kalan gün sütunu yok.
    final cover = tester.widget<CoverImage>(
      find.descendant(
        of: find.byType(EventPreview),
        matching: find.byType(CoverImage),
      ),
    );
    expect(cover.season, Season.winter);
    expect(find.byType(Countdown), findsNothing);

    await tester.enterText(field('Şehir'), 'İzmir');
    await tester.pump();
    expect(previewText('İzmir'), findsOneWidget);

    await tester.enterText(field('Başlık'), 'Ayşe ile Mert');
    await tester.pump();
    expect(previewText('Ayşe ile Mert'), findsOneWidget);

    await pickDay(tester, '20');
    expect(previewText('20 Ocak 2027, Çarşamba · İzmir'), findsOneWidget);
    expect(find.text('10'), findsOneWidget, reason: 'kalan gün');

    await tester.enterText(field('Şehir'), '');
    await tester.pump();
    expect(previewText('20 Ocak 2027, Çarşamba'), findsOneWidget);
  });

  testWidgets('AC-4.9 tarih seçicinin sınırları; vazgeçmek değiştirmez', (
    tester,
  ) async {
    await openForm(tester);
    await tester.tap(field('Tarih'));
    await tester.pumpAndSettle();
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.firstDate, DateTime(2027, 1, 10));
    expect(picker.lastDate, DateTime(2037, 1, 10));
    expect(picker.currentDate, DateTime(2027, 1, 10));
    expect(picker.initialDate, DateTime(2027, 1, 10));
    final cancel = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    ).cancelButtonLabel;
    await tester.tap(find.text(cancel));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'Tarih'), '');

    await pickDay(tester, '20');
    expect(fieldText(tester, 'Tarih'), '20 Ocak 2027');
    await tester.tap(field('Tarih'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DatePickerDialog>(find.byType(DatePickerDialog))
          .initialDate,
      DateTime(2027, 1, 20),
    );
    await tester.tap(find.text(cancel));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'Tarih'), '20 Ocak 2027');
  });

  testWidgets('AC-4.9 alan hataları ilk gönderimde çıkar', (tester) async {
    final events = await openForm(tester);
    expect(find.text('Tarih seç.'), findsNothing);
    await submit(tester);
    await tester.pump();
    expect(
      find.text('Başlık 2 ile 80 karakter arasında olmalı.'),
      findsOneWidget,
    );
    expect(find.text('Tarih seç.'), findsOneWidget);
    expect(
      find.text('Şehir 2 ile 40 karakter arasında olmalı.'),
      findsOneWidget,
    );
    expect(events.count('create'), 0);
    await tester.enterText(field('Başlık'), 'Ayşe ile Mert');
    await tester.pump();
    expect(
      find.text('Başlık 2 ile 80 karakter arasında olmalı.'),
      findsNothing,
    );
  });

  testWidgets('AC-4.9 Başlıkta sonraki Şehre geçer, tarih seçici açılmaz', (
    tester,
  ) async {
    await openForm(tester);
    await tester.tap(field('Başlık'));
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    final city = tester.widget<EditableText>(
      find.descendant(of: field('Şehir'), matching: find.byType(EditableText)),
    );
    expect(city.focusNode.hasFocus, isTrue);
  });

  testWidgets('AC-4.9 onayda düğün oluşturulur ve S05e dönülür', (
    tester,
  ) async {
    final events = await openForm(tester);
    final gate = Completer<void>();
    events.gates['create'] = gate;
    await fill(tester);
    await submit(tester);
    await tester.pump();
    expect(find.text('Oluşturuluyor'), findsOneWidget);
    final created = events.args['create']!.single! as WeddingEvent;
    expect(created.id, 'yeni1');
    expect(created.ownerUid, 'u1');
    expect(created.title, 'Ayşe ile Mert');
    expect(created.city, 'İzmir');
    expect(created.dateKey, '2027-01-20');
    expect(created.archived, isFalse);
    expect(created.hasOrganizer, isFalse);
    // İkinci dokunuş işlem başlatmaz.
    await submit(tester);
    await tester.pump();
    expect(events.count('create'), 1);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(EventFormScreen), findsNothing);
    expect(find.byType(EventsScreen), findsOneWidget);
  });

  testWidgets('AC-4.9 10 saniyede onay gelmezse S05e dönülür', (tester) async {
    final events = await openForm(tester);
    events.gates['create'] = Completer<void>();
    await fill(tester);
    await submit(tester);
    await tester.pump(const Duration(seconds: 9));
    expect(find.byType(EventFormScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(EventFormScreen), findsNothing);
    expect(find.byType(EventsScreen), findsOneWidget);
  });

  const texts = {
    EventFailure.network:
        'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
    EventFailure.permissionDenied: 'Bu işlem için yetkin yok.',
    EventFailure.unknown: 'Bir sorun oluştu. Tekrar dene.',
  };
  for (final MapEntry(key: failure, value: text) in texts.entries) {
    testWidgets('AC-4.9 ${failure.name} hata kutusunda; değerler korunur', (
      tester,
    ) async {
      final events = await openForm(tester);
      events.errors['create'] = EventException(failure);
      await fill(tester);
      await submit(tester);
      await tester.pumpAndSettle();
      expect(find.byType(EventFormScreen), findsOneWidget);
      expect(find.widgetWithText(ErrorBox, text), findsOneWidget);
      expect(fieldText(tester, 'Başlık'), '  Ayşe ile Mert  ');
      expect(fieldText(tester, 'Tarih'), '20 Ocak 2027');
      expect(fieldText(tester, 'Şehir'), ' İzmir ');
      expect(find.byType(SnackBar), findsNothing);
    });
  }
}
