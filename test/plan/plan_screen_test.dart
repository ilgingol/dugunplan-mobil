import 'package:dugunplan/core/model/synced.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/budget/domain/budget.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/domain/event_rules.dart';
import 'package:dugunplan/features/events/presentation/event_screen.dart';
import 'package:dugunplan/features/events/presentation/event_settings_view.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/organizer_panel_screen.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/events/presentation/widgets/wedding_cover.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/plan/presentation/plan_links.dart';
import 'package:dugunplan/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:dugunplan/features/tasks/domain/plan_task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import '../events/router_test.dart' show routerOf, stack;
import 'fakes.dart';
import 'plan_helpers.dart';

const _archivedNote = 'Bu düğün arşivlendi. Plan yalnız görüntülenebilir.';
const _organizerNote = 'Düğün bilgilerini yalnız çift değiştirebilir.';
const _pending = 'Sunucuya gönderilmeyi bekliyor';
const _nb = '\u00A0';

Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(PlanCard));

Finder _skeleton(String label) => find.bySemanticsLabel(label);

void main() {
  group('AC-5.5 notlar ve dişli', () {
    testWidgets('çiftte dişli var, not yok', (tester) async {
      await openPlan(tester);
      expect(find.widgetWithText(AppBar, 'Plan özeti'), findsOneWidget);
      expect(gear, findsOneWidget);
      expect(find.text(_organizerNote), findsNothing);
      expect(find.text(_archivedNote), findsNothing);
    });

    testWidgets('organizatörde dişli yok, organizatör notu var', (
      tester,
    ) async {
      await openPlan(tester, role: UserRole.organizer);
      expect(gear, findsNothing);
      expect(find.text(_organizerNote), findsOneWidget);
      expect(find.byType(EventSettingsView), findsNothing);
      expect(find.text('Düzenle'), findsNothing);
    });

    testWidgets('arşivli düğünde arşiv notu kartın üstünde, dişli yok', (
      tester,
    ) async {
      await openPlan(tester, event: wedding(archived: true));
      expect(gear, findsNothing);
      expect(find.text(_archivedNote), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(_archivedNote)).dy,
        lessThan(tester.getTopLeft(find.byType(EventHeroCard)).dy),
      );
    });

    testWidgets('S07 açıkken arşivlenince not gelir, dişli kalkar', (
      tester,
    ) async {
      final p = await openPlan(tester);
      expect(gear, findsOneWidget);
      p.events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(find.text(_archivedNote), findsOneWidget);
      expect(gear, findsNothing);
    });

    testWidgets('dişli ayarları açar', (tester) async {
      await openPlan(tester);
      await tester.tap(gear);
      await tester.pumpAndSettle();
      expect(find.byType(EventSettingsView), findsOneWidget);
      expect(stack(tester), [
        '/dugunler',
        '/dugunler/d1',
        '/dugunler/d1/ayarlar',
      ]);
    });
  });

  group('AC-5.8 büyük kart', () {
    testWidgets('dokunulamaz; ışık kimlikten; organizatör etiketi', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openPlan(tester, event: wedding(organizer: selin));
      final card = tester.widget<BannerCard>(find.byType(BannerCard));
      expect(card.onTap, isNull);
      expect(card.light, coverLightOf('d1'));
      expect(
        tester
            .widget<CoverImage>(
              find.descendant(
                of: find.byType(EventHeroCard),
                matching: find.byType(CoverImage),
              ),
            )
            .light,
        CoverLight.morning,
      );
      expect(find.text('Organizatör: Selin Kaya'), findsOneWidget);
      expect(find.text('12 Haziran 2027, Cumartesi · İzmir'), findsOneWidget);
      expect(find.text('153'), findsOneWidget);
      final node = tester.getSemantics(find.byType(BannerCard));
      expect(
        node.label,
        cardSemantics('Ayşe ile Mert', '2027-06-12', 'İzmir', 153),
      );
      expect(node.getSemanticsData().flagsCollection.isButton, isFalse);
      semantics.dispose();
    });

    testWidgets('bekleyen yazmada bekleme etiketi', (tester) async {
      await openPlan(tester, pendingDoc: true);
      expect(find.text(_pending), findsOneWidget);
    });

    testWidgets('organizatör görünümünde etiket yok', (tester) async {
      await openPlan(tester, role: UserRole.organizer);
      expect(find.text('Organizatör: Selin Kaya'), findsNothing);
    });

    testWidgets('Bugün ve Geçti', (tester) async {
      await openPlan(tester, event: wedding(dateKey: '2027-01-10'));
      expect(find.text('Bugün'), findsOneWidget);
    });

    testWidgets('Geçti', (tester) async {
      await openPlan(tester, event: wedding(dateKey: '2026-12-01'));
      expect(find.text('Geçti'), findsOneWidget);
    });

    testWidgets('uygulama ön plana dönünce bugün yeniden hesaplanır', (
      tester,
    ) async {
      var now = DateTime.utc(2027, 1, 10, 9);
      await openPlan(
        tester,
        now: () => now,
        prepare: (p) => p.tasks.tasks.initial = values([
          task('t1', 'Fotoğrafçıyla görüş', due: '2027-01-13'),
        ]),
      );
      expect(find.text('153'), findsOneWidget);
      expect(find.text('3 gün sonra · 13 Ocak'), findsOneWidget);
      now = DateTime.utc(2027, 1, 12, 9);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('151'), findsOneWidget);
      expect(find.text('Yarın · 13 Ocak'), findsOneWidget);
    });
  });

  group('AC-5.9 Yakında', () {
    testWidgets('boş haritada dört kart, metinler, dokunulamaz, okuma yok', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final p = await openPlan(tester, sections: null);
      expect(find.byType(SoonChip), findsNWidgets(4));
      expect(find.text('Görev listesi yakında eklenecek.'), findsOneWidget);
      expect(find.text('Bütçe takibi yakında eklenecek.'), findsOneWidget);
      expect(find.text('Davetli listesi yakında eklenecek.'), findsOneWidget);
      for (final card in tester.widgetList<PlanCard>(find.byType(PlanCard))) {
        expect(card.onTap, isNull);
        expect(card.soon, isTrue);
      }
      for (final title in ['Sıradaki iş', 'Bütçe', 'Katılım', 'Masa düzeni']) {
        expect(find.bySemanticsLabel('$title, yakında'), findsOneWidget);
        await tester.tap(_card(title), warnIfMissed: false);
      }
      await tester.pumpAndSettle();
      expect(p.links.opened, isEmpty);
      for (final feed in p.feeds) {
        expect(feed.listenCount(), 0);
      }
      semantics.dispose();
    });

    testWidgets('haritada olmayan bölüm okuma yapmaz', (tester) async {
      final p = await openPlan(tester, sections: {PlanSection.budget});
      expect(find.byType(SoonChip), findsNWidgets(3));
      expect(p.budgets.budgets.listenCount(), 1);
      expect(p.budgets.expenses.listenCount(), 1);
      expect(p.tasks.tasks.listenCount(), 0);
      expect(p.guests.guests.listenCount(), 0);
      expect(p.tables.tables.listenCount(), 0);
    });
  });

  group('AC-5.8 yükleme kuralları', () {
    testWidgets('yer tutucular, etiketleri ve sunucu görüntüsüyle gösterilme', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final p = await openPlan(tester, prepare: (p) => p.holdAll());
      for (final label in [
        'Görevler yükleniyor',
        'Bütçe yükleniyor',
        'Katılım yükleniyor',
        'Masa düzeni yükleniyor',
      ]) {
        expect(_skeleton(label), findsOneWidget, reason: label);
      }
      p.tasks.tasks.emit(values([task('t1', 'Fotoğrafçıyla görüş')]));
      await tester.pumpAndSettle();
      expect(_skeleton('Görevler yükleniyor'), findsNothing);
      expect(find.text('Fotoğrafçıyla görüş'), findsOneWidget);
      // Masa düzeni yalnız masalarla gösterilmez; üç akışın sunucu görüntüsü gerekir.
      p.tables.tables.emit(values<SeatingTable>(const []));
      await tester.pumpAndSettle();
      expect(_skeleton('Masa düzeni yükleniyor'), findsOneWidget);
      p.guests.guests.emit(values<Guest>(const []));
      p.guests.rsvps.emit(values<Rsvp>(const []));
      await tester.pumpAndSettle();
      expect(_skeleton('Masa düzeni yükleniyor'), findsNothing);
      expect(_skeleton('Katılım yükleniyor'), findsNothing);
      expect(find.text('Henüz masa yok'), findsOneWidget);
      expect(find.text('Henüz davetli yok.'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('önbellekten boş görüntü yer tutucuyu değiştirmez', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final p = await openPlan(tester, prepare: (p) => p.holdAll());
      p.tasks.tasks.emit(values<PlanTask>(const [], cache: true));
      p.budgets.budgets.emit(sdoc<Budget>(null, cache: true));
      p.budgets.expenses.emit(values(const [], cache: true));
      await tester.pumpAndSettle();
      expect(_skeleton('Görevler yükleniyor'), findsOneWidget);
      expect(_skeleton('Bütçe yükleniyor'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('önbellekten dolu ana akışla hemen gösterilir', (tester) async {
      final semantics = tester.ensureSemantics();
      final p = await openPlan(tester, prepare: (p) => p.holdAll());
      p.budgets.budgets.emit(sdoc(budget(30000000), cache: true));
      p.guests.guests.emit(values([guest('g1')], cache: true));
      await tester.pumpAndSettle();
      expect(_skeleton('Bütçe yükleniyor'), findsNothing);
      expect(find.text('0$_nb₺ / 300.000$_nb₺'), findsOneWidget);
      expect(_skeleton('Katılım yükleniyor'), findsNothing);
      expect(find.text('1 bekliyor'), findsOneWidget);
      // Masa düzeninin ana akışı masalardır; davetliler onu göstermez.
      expect(_skeleton('Masa düzeni yükleniyor'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets(
      '10 saniyede bölüm hatası; sonradan gelen görüntü yerini alır',
      (tester) async {
        final p = await openPlan(
          tester,
          prepare: (p) => p.holdAll(),
          settle: false,
        );
        // Sayfa ve süre aynı karede başlar.
        await tester.pump(const Duration(milliseconds: 9900));
        expect(
          find.text(
            'Görevler yüklenemedi. Bağlantını kontrol edip tekrar dene.',
          ),
          findsNothing,
        );
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Görevler yüklenemedi. Bağlantını kontrol edip tekrar dene.',
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.wifi_off), findsNWidgets(4));
        p.tasks.tasks.emit(values([task('t1', 'Fotoğrafçıyla görüş')]));
        await tester.pumpAndSettle();
        expect(find.text('Fotoğrafçıyla görüş'), findsOneWidget);
        expect(find.byIcon(Icons.wifi_off), findsNWidgets(3));
      },
    );

    testWidgets('üç hata metni ve hata kartı anlamsal etiketleri', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final p = await openPlan(tester, prepare: (p) => p.holdAll());
      p.tasks.tasks.fail(DataFailure.network);
      p.budgets.budgets.fail(DataFailure.permissionDenied);
      p.tables.tables.fail(DataFailure.unknown);
      p.guests.guests.emit(values<Guest>(const []));
      p.guests.rsvps.emit(values<Rsvp>(const []));
      await tester.pumpAndSettle();
      const network =
          'Görevler yüklenemedi. Bağlantını kontrol edip tekrar dene.';
      const denied = 'Bütçe yüklenemedi. Bu bölümü görme yetkin yok.';
      const unknown = 'Masa düzeni yüklenemedi. Bir sorun oluştu.';
      for (final text in [network, denied, unknown]) {
        expect(find.text(text), findsOneWidget);
        expect(find.bySemanticsLabel(text), findsOneWidget);
      }
      expect(find.byIcon(Icons.wifi_off), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNWidgets(2));
      expect(
        find.widgetWithText(OutlinedButton, 'Tekrar dene'),
        findsNWidgets(3),
      );
      // Bir bölümün hatası diğerini durdurmaz.
      expect(find.text('Henüz davetli yok.'), findsOneWidget);
      // Hata kartı dokunulamaz.
      final errorCard = tester.widget<PlanCard>(_card('Sıradaki iş'));
      expect(errorCard.onTap, isNull);
      semantics.dispose();
    });

    testWidgets('Tekrar dene yalnız o bölümün aboneliğini yeniden başlatır', (
      tester,
    ) async {
      final p = await openPlan(tester, prepare: (p) => p.holdAll());
      p.tasks.tasks.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(p.tasks.tasks.listenCount(), 1);
      expect(p.budgets.budgets.listenCount(), 1);
      p.tasks.tasks.initial = values([task('t1', 'Fotoğrafçıyla görüş')]);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tekrar dene'));
      await tester.pumpAndSettle();
      expect(p.tasks.tasks.listenCount(), 2);
      expect(p.budgets.budgets.listenCount(), 1);
      expect(p.guests.guests.listenCount(), 2); // Katılım ve Masa düzeni
      expect(find.text('Fotoğrafçıyla görüş'), findsOneWidget);
    });

    testWidgets('bekleme etiketi bölüm kartında', (tester) async {
      await openPlan(
        tester,
        prepare: (p) => p.budgets.expenses.initial = slist([
          s(expense('e1', 50000), pending: true),
        ]),
      );
      final pendingInBudget = find.descendant(
        of: _card('Bütçe'),
        matching: find.text(_pending),
      );
      expect(pendingInBudget, findsOneWidget);
      expect(find.text(_pending), findsOneWidget);
    });
  });

  group('AC-5.9 kart durumları', () {
    testWidgets('dolu bütün bölümler', (tester) async {
      final semantics = tester.ensureSemantics();
      await openPlan(tester, prepare: fillAll, size: const Size(412, 1400));
      // Sıradaki iş
      expect(find.text('Fotoğrafçıyla görüş'), findsOneWidget);
      expect(find.text('3 gün sonra · 13 Ocak'), findsOneWidget);
      expect(find.text('Davetiyeleri bastır'), findsOneWidget);
      expect(find.text('24 Ocak'), findsOneWidget);
      expect(find.text('Pasta tadımı'), findsOneWidget);
      expect(find.text('2 Şubat'), findsOneWidget);
      expect(find.text('Mekânı gez'), findsNothing);
      expect(
        tester.widget<PlanCard>(_card('Sıradaki iş')).accent,
        PlanAccent.next,
      );
      expect(
        find.bySemanticsLabel(
          'Sıradaki iş, Fotoğrafçıyla görüş, 3 gün sonra · 13 Ocak',
        ),
        findsOneWidget,
      );
      // Bütçe
      expect(find.text('186.000$_nb₺ / 300.000$_nb₺'), findsOneWidget);
      expect(find.text('%62 harcandı'), findsOneWidget);
      expect(find.text('114.000$_nb₺ kaldı'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Bütçe, 186.000$_nb₺ harcandı, hedef 300.000$_nb₺, yüzde 62, '
          '114.000$_nb₺ kaldı',
        ),
        findsOneWidget,
      );
      // Katılım
      expect(find.text('120 davetli'), findsOneWidget);
      expect(find.text('64 geliyor'), findsOneWidget);
      expect(find.text('44 bekliyor'), findsOneWidget);
      expect(find.text('12 gelmiyor'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Katılım, 120 davetli, 64 geliyor, 44 bekliyor, 12 gelmiyor',
        ),
        findsOneWidget,
      );
      // Masa düzeni
      expect(find.text("64 kişiden 40'ı masaya yerleşti"), findsOneWidget);
      expect(
        find.bySemanticsLabel("Masa düzeni, 64 kişiden 40'ı masaya yerleşti"),
        findsOneWidget,
      );
      // Dolu kartlarda ilk adım düğmesi yok.
      expect(find.byType(FirstStepButton), findsNothing);
      semantics.dispose();
    });

    testWidgets('boş bölümler ve ilk adım düğmeleri', (tester) async {
      await openPlan(tester);
      expect(
        find.text('Henüz görev yok. İlk görevini ekleyerek başla.'),
        findsOneWidget,
      );
      expect(find.text('Bütçe hedefi belirlenmedi.'), findsOneWidget);
      expect(find.text('Henüz davetli yok.'), findsOneWidget);
      expect(find.text('Henüz masa yok'), findsOneWidget);
      for (final label in ['Görev ekle', 'Hedef belirle', 'Davetli ekle']) {
        expect(find.widgetWithText(OutlinedButton, label), findsOneWidget);
      }
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byIcon(Icons.track_changes), findsOneWidget);
      expect(find.byIcon(Icons.person_add_alt_outlined), findsOneWidget);
    });

    testWidgets('arşivli düğünde ilk adım düğmeleri yok, kartlar dokunulur', (
      tester,
    ) async {
      final p = await openPlan(tester, event: wedding(archived: true));
      expect(find.byType(FirstStepButton), findsNothing);
      expect(find.text('Henüz görev yok.'), findsOneWidget);
      expect(
        find.text('Henüz görev yok. İlk görevini ekleyerek başla.'),
        findsNothing,
      );
      await tester.tap(_card('Bütçe'));
      await tester.pumpAndSettle();
      expect(p.links.opened, [(PlanSection.budget, 'd1')]);
    });

    testWidgets('organizatörde de ilk adım düğmeleri görünür', (tester) async {
      await openPlan(tester, role: UserRole.organizer);
      expect(find.byType(FirstStepButton), findsNWidgets(3));
    });

    testWidgets('karta ve ilk adım düğmesine dokununca açıcı çağrılır', (
      tester,
    ) async {
      final p = await openPlan(tester, size: const Size(412, 1400));
      await tester.tap(_card('Masa düzeni'));
      await tester.tap(find.text('Görev ekle'));
      await tester.tap(find.text('Hedef belirle'));
      await tester.tap(find.text('Davetli ekle'));
      await tester.tap(find.text('Henüz davetli yok.'));
      await tester.pumpAndSettle();
      expect(p.links.opened, [
        (PlanSection.tables, 'd1'),
        (PlanSection.tasks, 'd1'),
        (PlanSection.budget, 'd1'),
        (PlanSection.guests, 'd1'),
        (PlanSection.guests, 'd1'),
      ]);
    });

    testWidgets('geciken görev', (tester) async {
      await openPlan(tester, prepare: (p) => fillAll(p, lateDue: '2027-01-08'));
      expect(find.text('2 gün gecikti · 8 Ocak'), findsOneWidget);
      expect(
        tester.widget<PlanCard>(_card('Sıradaki iş')).accent,
        PlanAccent.late,
      );
      expect(
        find.descendant(
          of: _card('Sıradaki iş'),
          matching: find.byIcon(Icons.error_outline),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tarihsiz görevde tarih satırı yok', (tester) async {
      await openPlan(
        tester,
        prepare: (p) =>
            p.tasks.tasks.initial = values([task('t1', 'Müzisyen bul')]),
      );
      expect(find.text('Müzisyen bul'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
    });

    testWidgets('bütün görevler bitti', (tester) async {
      await openPlan(
        tester,
        prepare: (p) => p.tasks.tasks.initial = values([
          task('t1', 'A', done: true),
          task('t2', 'B', done: true),
        ]),
      );
      expect(find.text('Bütün görevler tamamlandı.'), findsOneWidget);
      expect(find.text('2 görevin hepsi bitti.'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(
        tester.widget<PlanCard>(_card('Sıradaki iş')).accent,
        PlanAccent.none,
      );
    });

    testWidgets('tek görev bittiyse "1 görev bitti."', (tester) async {
      await openPlan(
        tester,
        prepare: (p) =>
            p.tasks.tasks.initial = values([task('t1', 'A', done: true)]),
      );
      expect(find.text('1 görev bitti.'), findsOneWidget);
    });

    testWidgets('bütçe aşımı', (tester) async {
      await openPlan(
        tester,
        prepare: (p) {
          p.budgets.budgets.initial = sdoc(budget(30000000));
          p.budgets.expenses.initial = values([expense('e1', 32400000)]);
        },
      );
      expect(find.text('324.000$_nb₺ / 300.000$_nb₺'), findsOneWidget);
      expect(find.text('Bütçe 24.000$_nb₺ aşıldı'), findsOneWidget);
      expect(find.text('%108'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      final bar = tester.widget<PlanBar>(find.byType(PlanBar));
      expect((bar.fraction, bar.color), (1.0, const Color(0xffa32d2d)));
    });

    testWidgets('hedef yok, gider var: oran gösterilmez', (tester) async {
      await openPlan(
        tester,
        prepare: (p) =>
            p.budgets.expenses.initial = values([expense('e1', 4250000)]),
      );
      expect(find.text('42.500$_nb₺ harcandı'), findsOneWidget);
      expect(
        find.text('Hedef belirlenmediği için oran gösterilmez.'),
        findsOneWidget,
      );
      expect(find.byType(PlanBar), findsNothing);
      expect(find.text('Hedef belirle'), findsNothing);
    });

    testWidgets('katılımda sayısı 0 olan durum gösterilmez', (tester) async {
      final semantics = tester.ensureSemantics();
      await openPlan(
        tester,
        prepare: (p) {
          p.guests.guests.initial = values([guest('g1'), guest('g2')]);
          p.guests.rsvps.initial = values([rsvp('g1', RsvpStatus.attending)]);
        },
      );
      expect(find.text('1 geliyor'), findsOneWidget);
      expect(find.text('1 bekliyor'), findsOneWidget);
      expect(find.textContaining('gelmiyor'), findsNothing);
      expect(
        find.bySemanticsLabel('Katılım, 2 davetli, 1 geliyor, 1 bekliyor'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    for (final (name, guests, rsvps, text) in [
      ('gelecek kişi yok', [guest('g1')], <Rsvp>[], 'Henüz gelecek kişi yok'),
      (
        'kimse yerleşmemiş',
        [guest('g1')],
        [rsvp('g1', RsvpStatus.attending)],
        '1 kişiden henüz kimse masaya yerleşmedi',
      ),
      (
        'hepsi yerleşmiş',
        [guest('g1', table: 'm1')],
        [rsvp('g1', RsvpStatus.attending)],
        '1 kişinin hepsi masaya yerleşti',
      ),
    ]) {
      testWidgets('masa düzeni: $name', (tester) async {
        await openPlan(
          tester,
          prepare: (p) {
            p.tables.tables.initial = values([table('m1')]);
            p.guests.guests.initial = values(guests);
            p.guests.rsvps.initial = values(rsvps);
          },
        );
        expect(find.text(text), findsOneWidget);
      });
    }
  });

  group('AC-5.5 belge kuralları ve ayarlar', () {
    testWidgets('ayarlardan arşivleyince S07ye dönülür, arşiv notu görünür', (
      tester,
    ) async {
      final p = await openPlan(tester, size: const Size(412, 1400));
      await tester.tap(gear);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Düğünü arşivle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arşivle'));
      await tester.pumpAndSettle();
      p.events.emitDoc(docOf(wedding(archived: true)));
      await tester.pumpAndSettle();
      expect(find.byType(EventSettingsView), findsNothing);
      expect(stack(tester), ['/dugunler', '/dugunler/d1']);
      expect(find.text(_archivedNote), findsOneWidget);
      expect(gear, findsNothing);
    });

    testWidgets('ayarlar S07den açılırken belge arşivliyse pop yapılır', (
      tester,
    ) async {
      final p = await openPlan(tester);
      p.events.docs['d1'] = docOf(wedding(archived: true));
      await tester.tap(gear);
      await tester.pumpAndSettle();
      expect(find.byType(EventSettingsView), findsNothing);
      expect(stack(tester), ['/dugunler', '/dugunler/d1']);
      expect(find.byType(EventScreen), findsOneWidget);
    });

    testWidgets('ayarlar S05ten doğrudan açılıp belge arşivliyse S07 açılır', (
      tester,
    ) async {
      final p = await openPlan(tester, event: wedding(archived: true));
      // S07'yi kapatıp ayarları doğrudan aç.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(EventsScreen), findsOneWidget);
      routerOf(tester).push('/dugunler/d1/ayarlar');
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler', '/dugunler/d1']);
      expect(find.text(_archivedNote), findsOneWidget);
      expect(p.events.count('archive'), 0);
    });

    testWidgets('permission-denied: sayfa kapanır, bölüm abonelikleri iptal', (
      tester,
    ) async {
      final p = await openPlan(tester, role: UserRole.organizer);
      for (final feed in p.feeds) {
        expect(feed.openCount(), greaterThan(0));
      }
      p.events.failDoc(const EventException(EventFailure.permissionDenied));
      await tester.pumpAndSettle();
      expect(find.byType(EventScreen), findsNothing);
      expect(find.byType(OrganizerPanelScreen), findsOneWidget);
      for (final feed in p.feeds) {
        expect(feed.openCount(), 0);
      }
    });

    testWidgets(
      'network: bölüm abonelikleri iptal; Tekrar dene hepsini kurar',
      (tester) async {
        final p = await openPlan(tester);
        p.events.failDoc(const EventException(EventFailure.network));
        await tester.pumpAndSettle();
        expect(find.text('Düğün yüklenemedi.'), findsOneWidget);
        for (final feed in p.feeds) {
          expect(feed.openCount(), 0);
        }
        await tester.tap(find.widgetWithText(FilledButton, 'Tekrar dene'));
        await tester.pumpAndSettle();
        expect(planView, findsOneWidget);
        expect(p.events.watched.where((w) => w == 'event:d1'), hasLength(2));
        expect(p.tasks.tasks.listenCount(), 2);
        expect(p.budgets.budgets.listenCount(), 2);
        expect(p.tables.tables.listenCount(), 2);
        expect(p.guests.guests.listenCount(), 4);
        expect(find.text('Bütçe hedefi belirlenmedi.'), findsOneWidget);
      },
    );

    testWidgets('belge gelmeden yer tutucu "Plan yükleniyor"', (tester) async {
      final semantics = tester.ensureSemantics();
      await openPlan(tester, noDoc: true);
      expect(find.bySemanticsLabel('Plan yükleniyor'), findsOneWidget);
      expect(find.byType(PlanCard), findsNothing);
      semantics.dispose();
    });

    testWidgets('SnackBar yok', (tester) async {
      final p = await openPlan(tester, prepare: (p) => p.holdAll());
      p.tasks.tasks.fail(DataFailure.network);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('AC-8.12 S07 Masa düzeni kartında bekleyen yazma', () {
    testWidgets('bekleyen yazmada metin son onaylı kalır, etiket görünür; '
        'Katılım kartı P-5.3 gibi; onayla güncellenir', (tester) async {
      final p = await openPlan(
        tester,
        size: const Size(412, 1400),
        prepare: (p) {
          p.tables.tables.initial = values([table('m1')]);
          p.guests.guests.initial = values([
            guest('g1', table: 'm1'),
            guest('g2'),
          ]);
          p.guests.rsvps.initial = values([
            rsvp('g1', RsvpStatus.attending),
            rsvp('g2', RsvpStatus.attending),
          ]);
        },
      );
      expect(find.textContaining('2 kişiden 1'), findsOneWidget);
      expect(find.text('2 geliyor'), findsOneWidget);
      p.guests.rsvps.emit(
        slist([
          s(rsvp('g1', RsvpStatus.attending)),
          s(rsvp('g2', RsvpStatus.declined), pending: true),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('2 kişiden 1'), findsOneWidget);
      expect(find.text('Sunucuya gönderilmeyi bekliyor'), findsWidgets);
      // Katılım kartında bekleyen yanıt dışarıda kalır (yanıtsız: bekliyor).
      expect(find.text('1 geliyor'), findsOneWidget);
      expect(find.text('1 bekliyor'), findsOneWidget);
      p.guests.rsvps.emit(
        values([
          rsvp('g1', RsvpStatus.attending),
          rsvp('g2', RsvpStatus.declined),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 kişinin hepsi masaya yerleşti'), findsOneWidget);
      expect(find.text('Sunucuya gönderilmeyi bekliyor'), findsNothing);
    });
  });
}
