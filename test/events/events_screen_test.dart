import 'package:dugunplan/features/account/presentation/profile_screen.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/event_form_screen.dart';
import 'package:dugunplan/features/events/presentation/event_screen.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import 'fakes.dart';

Future<FakeEventRepository> openEvents(
  WidgetTester tester, {
  EventListSnapshot? owned,
  bool noSnapshot = false,
  DateTime Function()? now,
  bool settle = true,
}) async {
  final events = FakeEventRepository(owned: owned)
    ..owned = noSnapshot ? null : (owned ?? listOf(const []));
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(appUser()),
    events: events,
    now: now,
    settle: settle,
  );
  return events;
}

/// Ekrandaki kartların başlıkları, yukarıdan aşağı.
List<String> cardTitles(WidgetTester tester) {
  final finder = find.byWidgetPredicate(
    (w) => w is EventHeroCard || w is EventCard,
  );
  final widgets = finder.evaluate().map((e) => e.widget).toList();
  final tops = finder.evaluate().map((e) {
    final box = e.renderObject! as RenderBox;
    return box.localToGlobal(Offset.zero).dy;
  }).toList();
  final order = List.generate(widgets.length, (i) => i)
    ..sort((a, b) => tops[a].compareTo(tops[b]));
  return [
    for (final i in order)
      switch (widgets[i]) {
        final EventHeroCard w => 'büyük:${w.item.event.title}',
        final EventCard w => w.item.event.title,
        _ => '',
      },
  ];
}

void main() {
  final soon = wedding(id: 'a', title: 'Nişan', dateKey: '2027-03-20');
  final later = wedding(id: 'b', title: 'Düğün', dateKey: '2027-06-12');
  final latest = wedding(id: 'c', title: 'Kına', dateKey: '2027-10-02');
  final past = wedding(id: 'p', title: 'Eski', dateKey: '2026-12-01');
  final archivedOld = wedding(
    id: 'x1',
    title: 'Arşiv eski',
    dateKey: '2026-05-01',
    archived: true,
  );
  final archivedNew = wedding(
    id: 'x2',
    title: 'Arşiv yeni',
    dateKey: '2026-09-01',
    archived: true,
  );

  testWidgets('AC-4.8 öğeler sırasıyla görünür', (tester) async {
    await openEvents(
      tester,
      owned: listOf([latest, past, soon, later, archivedOld]),
    );
    expect(find.widgetWithText(AppBar, 'Düğünlerim'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(find.byType(InitialsButton), findsOneWidget);
    expect(cardTitles(tester), ['büyük:Nişan', 'Düğün', 'Kına', 'Eski']);
    expect(find.text('Arşivlenen düğünler (1)'), findsOneWidget);
    final archiveTop = tester.getTopLeft(find.byType(ArchiveRow)).dy;
    final buttonTop = tester
        .getTopLeft(find.widgetWithText(FilledButton, 'Düğün oluştur'))
        .dy;
    final lastCard = tester.getBottomLeft(find.byType(EventCard).last).dy;
    expect(archiveTop - lastCard, closeTo(14, .01));
    expect(
      buttonTop - tester.getBottomLeft(find.byType(ArchiveRow)).dy,
      closeTo(16, .01),
    );
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('AC-4.8 büyük kart yoksa yalnız küçük kartlar', (tester) async {
    await openEvents(tester, owned: listOf([past]));
    expect(find.byType(EventHeroCard), findsNothing);
    expect(find.byType(EventCard), findsOneWidget);
    expect(find.text('Geçti'), findsOneWidget);
    expect(find.text('İlk düğününü oluştur'), findsNothing);
  });

  testWidgets('AC-4.8 Bugün, Geçti ve binlik ayraçsız sayı', (tester) async {
    await openEvents(
      tester,
      owned: listOf([
        wedding(id: 't', title: 'Bugünkü', dateKey: '2027-01-10'),
        wedding(id: 'f', title: 'Uzak', dateKey: '2030-11-18'),
        past,
      ]),
    );
    expect(cardTitles(tester).first, 'büyük:Bugünkü');
    expect(
      find.descendant(
        of: find.byType(EventHeroCard),
        matching: find.text('Bugün'),
      ),
      findsOneWidget,
    );
    expect(find.text('gün kaldı'), findsNothing);
    expect(find.text('1408'), findsOneWidget);
    expect(find.text('Geçti'), findsOneWidget);
  });

  testWidgets('AC-4.8 tarih satırı ve anlamsal etiketler', (tester) async {
    final handle = tester.ensureSemantics();
    await openEvents(
      tester,
      owned: listOf([
        later,
        wedding(id: 't', title: 'Bugünkü', dateKey: '2027-01-10'),
        past,
      ]),
    );
    expect(
      find.bySemanticsLabel('Bugünkü, 10 Ocak 2027, Pazar, İzmir, bugün'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Düğün, 12 Haziran 2027, Cumartesi, İzmir, 153 gün kaldı',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Eski, 1 Aralık 2026, Salı, İzmir, günü geçti'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('AC-4.8 tarih satırı biçimleri', (tester) async {
    await openEvents(tester, owned: listOf([soon, later]));
    expect(find.text('20 Mart 2027, Cumartesi · İzmir'), findsOneWidget);
    expect(find.text('12 Haziran 2027 · İzmir'), findsOneWidget);
  });

  testWidgets('AC-4.8 organizatör ve bekleme etiketleri', (tester) async {
    final assigned = wedding(id: 'o', title: 'Atanmış', organizer: selin);
    final events = await openEvents(tester, owned: listOf([assigned, latest]));
    expect(find.text('Organizatör: Selin Kaya'), findsOneWidget);
    events.emitOwned(listOf([assigned, latest], pending: {'o', 'c'}));
    await tester.pumpAndSettle();
    expect(find.text('Organizatör: Selin Kaya'), findsNothing);
    final pendingInHero = find.descendant(
      of: find.byType(EventHeroCard),
      matching: find.text('Sunucuya gönderilmeyi bekliyor'),
    );
    final pendingInCard = find.descendant(
      of: find.byType(EventCard),
      matching: find.text('Sunucuya gönderilmeyi bekliyor'),
    );
    expect(pendingInHero, findsOneWidget);
    expect(pendingInCard, findsOneWidget);
  });

  testWidgets('AC-4.8 arşiv satırı açılır, sıralı ve %60 opak', (tester) async {
    await openEvents(tester, owned: listOf([later, archivedOld, archivedNew]));
    expect(find.text('Arşivlenen düğünler (2)'), findsOneWidget);
    expect(find.text('Arşiv yeni'), findsNothing);
    expect(find.byIcon(Icons.expand_more), findsOneWidget);
    await tester.tap(find.byType(ArchiveRow));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.expand_less), findsOneWidget);
    expect(cardTitles(tester), ['büyük:Düğün', 'Arşiv yeni', 'Arşiv eski']);
    for (final title in ['Arşiv yeni', 'Arşiv eski']) {
      expect(
        find.ancestor(
          of: find.text(title),
          matching: find.byWidgetPredicate(
            (w) => w is Opacity && w.opacity == .6,
          ),
        ),
        findsOneWidget,
      );
    }
    await tester.tap(find.byType(ArchiveRow));
    await tester.pumpAndSettle();
    expect(find.text('Arşiv yeni'), findsNothing);
  });

  testWidgets('AC-4.8 boş durum ve arşiv satırı', (tester) async {
    await openEvents(tester, owned: listOf([archivedOld]));
    expect(find.byType(EmptyArch), findsOneWidget);
    expect(find.text('İlk düğününü oluştur'), findsOneWidget);
    expect(
      find.text('Başlığı, tarihi ve şehri girerek planlamaya başla.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Düğün oluştur'), findsOneWidget);
    expect(find.text('Arşivlenen düğünler (1)'), findsOneWidget);
    final button = tester.getBottomLeft(
      find.widgetWithText(FilledButton, 'Düğün oluştur'),
    );
    expect(
      tester.getTopLeft(find.byType(ArchiveRow)).dy - button.dy,
      closeTo(14, .01),
    );
  });

  testWidgets('AC-4.8 boş liste', (tester) async {
    await openEvents(tester);
    expect(find.text('İlk düğününü oluştur'), findsOneWidget);
    expect(find.byType(ArchiveRow), findsNothing);
  });

  group('AC-4.8 yükleniyor', () {
    testWidgets('yer tutucu ve anlamsal etiket', (tester) async {
      final handle = tester.ensureSemantics();
      await openEvents(tester, noSnapshot: true);
      expect(find.byType(ListSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel('Düğünler yükleniyor'), findsOneWidget);
      expect(find.byType(SkeletonBox), findsNWidgets(2));
      handle.dispose();
    });

    testWidgets('önbellekten boş liste yükleniyor kalır, dolu liste görünür', (
      tester,
    ) async {
      final events = await openEvents(tester, noSnapshot: true);
      events.emitOwned(listOf(const [], cache: true));
      await tester.pump();
      expect(find.byType(ListSkeleton), findsOneWidget);
      events.emitOwned(listOf([later], cache: true));
      await tester.pumpAndSettle();
      expect(find.byType(EventHeroCard), findsOneWidget);
      await tester.pump(const Duration(seconds: 11));
      expect(find.text('Düğünler yüklenemedi.'), findsNothing);
    });

    testWidgets('10 saniyede yanıt yoksa hata; sonraki görüntü yerini alır', (
      tester,
    ) async {
      final events = await openEvents(tester, noSnapshot: true, settle: false);
      await tester.pump();
      await tester.pump();
      expect(find.byType(ListSkeleton), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 9900));
      expect(find.byType(ListSkeleton), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text('Düğünler yüklenemedi.'), findsOneWidget);
      expect(
        find.text(
          'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.wifi_off), findsOneWidget);
      events.emitOwned(listOf([later]));
      await tester.pumpAndSettle();
      expect(find.text('Düğünler yüklenemedi.'), findsNothing);
      expect(find.byType(EventHeroCard), findsOneWidget);
    });

    const texts = {
      EventFailure.network:
          'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
      EventFailure.permissionDenied: 'Bu işlem için yetkin yok.',
      EventFailure.unknown: 'Bir sorun oluştu. Tekrar dene.',
    };
    for (final MapEntry(key: failure, value: text) in texts.entries) {
      testWidgets('akış hatası ${failure.name} ve Tekrar dene', (tester) async {
        final events = await openEvents(tester, noSnapshot: true);
        events.failOwned(EventException(failure));
        await tester.pumpAndSettle();
        expect(find.text('Düğünler yüklenemedi.'), findsOneWidget);
        expect(find.text(text), findsOneWidget);
        expect(
          find.byIcon(
            failure == EventFailure.network
                ? Icons.wifi_off
                : Icons.error_outline,
          ),
          findsOneWidget,
        );
        events.owned = listOf([later]);
        await tester.tap(find.widgetWithText(FilledButton, 'Tekrar dene'));
        await tester.pumpAndSettle();
        expect(events.watched, ['owned:u1', 'owned:u1']);
        expect(find.byType(EventHeroCard), findsOneWidget);
      });
    }

    testWidgets('Tekrar dene yükleniyor durumuna döner', (tester) async {
      final events = await openEvents(tester, noSnapshot: true);
      events.failOwned(const EventException(EventFailure.unknown));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Tekrar dene'));
      await tester.pump();
      expect(find.byType(ListSkeleton), findsOneWidget);
    });
  });

  testWidgets('AC-4.8 karta dokununca düğün sayfası, düğmeyle form açılır', (
    tester,
  ) async {
    final events = await openEvents(tester, owned: listOf([later]));
    events.docs['b'] = docOf(later);
    await tester.tap(find.byType(EventHeroCard));
    await tester.pumpAndSettle();
    expect(find.byType(EventScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Düğün oluştur'));
    await tester.pumpAndSettle();
    expect(find.byType(EventFormScreen), findsOneWidget);
  });

  testWidgets('AC-4.8 baş harf düğmesi S04ü açar', (tester) async {
    await openEvents(tester);
    expect(find.text('AY'), findsOneWidget);
    await tester.tap(find.byType(InitialsButton));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('AC-4.8 uygulama ön plana dönünce bugün yeniden hesaplanır', (
    tester,
  ) async {
    var now = DateTime.utc(2027, 1, 10, 9);
    await openEvents(tester, owned: listOf([later]), now: () => now);
    expect(find.text('153'), findsOneWidget);
    now = DateTime.utc(2027, 1, 12, 9);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('151'), findsOneWidget);
  });

  testWidgets('AC-4.8 düğmeler en az 48 dp', (tester) async {
    await openEvents(tester, owned: listOf([later, archivedOld]));
    expect(
      tester.getSize(find.byType(ArchiveRow)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byType(InitialsButton)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byType(PrimaryButton)).height,
      greaterThanOrEqualTo(48),
    );
  });
}
