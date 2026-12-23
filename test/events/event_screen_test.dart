import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/presentation/widgets/motion.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/event_screen.dart';
import 'package:dugunplan/features/events/presentation/event_settings_view.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/organizer_panel_screen.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/plan/presentation/plan_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../account/fakes.dart';
import 'fakes.dart';
import 'router_test.dart' show stack;

final _event = wedding();

/// Listeden düğün sayfasını açar; belge akışına bir şey gönderilmez.
/// [settings] true ise kart yerine ayarlar yolu yönlendiriciyle push edilir
/// ve belge gelmeden ayarlar sayfası açılır (P-5.10).
Future<FakeEventRepository> openEventPage(
  WidgetTester tester, {
  UserRole role = UserRole.couple,
  EventSnapshot? initial,
  bool settings = false,
}) async {
  final event = role == UserRole.couple ? _event : wedding(owner: 'c1');
  final events = FakeEventRepository(
    owned: role == UserRole.couple ? listOf([event]) : null,
    assigned: role == UserRole.organizer ? listOf([event]) : null,
    docs: {'d1': ?initial},
  );
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(appUser(role: role)),
    events: events,
  );
  if (settings) {
    GoRouter.of(tester.element(find.byType(EventsScreen)))
        .push(Paths.eventSettings('d1'));
  } else {
    await tester.tap(find.text('Ayşe ile Mert'));
  }
  await tester.pumpAndSettle();
  expect(find.byType(EventScreen), findsOneWidget);
  return events;
}

double riseValue(WidgetTester tester) => tester
    .widget<Rise>(
      find.descendant(
        of: find.byType(EventScreen),
        matching: find.byType(Rise),
      ),
    )
    .listenable
    .let((a) => (a as Animation<double>).value);

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

void main() {
  testWidgets('AC-4.6 belge gelene kadar yer tutucu ve başlık', (tester) async {
    await openEventPage(tester);
    expect(find.widgetWithText(AppBar, 'Plan özeti'), findsOneWidget);
    expect(find.byType(SkeletonBox), findsOneWidget);
    expect(tester.getSize(find.byType(SkeletonBox)).height, 200);
  });

  testWidgets('AC-5.5 ayarlar yolunda belge gelene kadar yer tutucu', (
    tester,
  ) async {
    await openEventPage(tester, settings: true);
    expect(find.widgetWithText(AppBar, 'Düğün ayarları'), findsOneWidget);
    expect(find.byType(SkeletonBox), findsOneWidget);
    expect(tester.getSize(find.byType(SkeletonBox)).height, 160);
  });

  testWidgets('AC-4.6 organizatörde yer tutucu başlığı Plan özeti', (
    tester,
  ) async {
    await openEventPage(tester, role: UserRole.organizer);
    expect(find.widgetWithText(AppBar, 'Plan özeti'), findsOneWidget);
  });

  testWidgets('AC-4.6 ilk belgeye göre görünüm; animasyon tekrar başlamaz', (
    tester,
  ) async {
    final events = await openEventPage(tester, settings: true);
    expect(riseValue(tester), 1);
    events.emitDoc(docOf(_event));
    await tester.pump();
    await tester.pump();
    expect(find.byType(EventSettingsView), findsOneWidget);
    expect(riseValue(tester), 1);
    expect(find.byType(EntranceFade), findsOneWidget);
    // Sayfa açıkken belge arşivlense de görünüm değişmez.
    events.emitDoc(docOf(_event.copyWith(archived: true)));
    await tester.pumpAndSettle();
    expect(find.byType(EventSettingsView), findsOneWidget);
    expect(find.byType(PlanView), findsNothing);
  });

  testWidgets('AC-5.5 ayarlar yolunda ilk belge arşivliyse S07 açılır', (
    tester,
  ) async {
    final events = await openEventPage(tester, settings: true);
    events.docs['d1'] = docOf(_event.copyWith(archived: true));
    events.emitDoc(docOf(_event.copyWith(archived: true)));
    await tester.pumpAndSettle();
    expect(find.byType(EventSettingsView), findsNothing);
    expect(find.byType(PlanView), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Plan özeti'), findsOneWidget);
    expect(stack(tester), ['/dugunler', '/dugunler/d1']);
  });

  testWidgets('AC-5.5 organizatör S07yi dişlisiz görür', (tester) async {
    final events = await openEventPage(tester, role: UserRole.organizer);
    events.emitDoc(docOf(wedding(owner: 'c1')));
    await tester.pumpAndSettle();
    expect(find.byType(PlanView), findsOneWidget);
    expect(find.byType(EventSettingsView), findsNothing);
    expect(find.byIcon(Icons.settings_outlined), findsNothing);
  });

  testWidgets('AC-4.6 önbellekten gelen belge süre kuralı olmadan görünür', (
    tester,
  ) async {
    final events = await openEventPage(tester);
    events.emitDoc(docOf(_event, cache: true, pending: true));
    await tester.pumpAndSettle();
    expect(find.byType(PlanView), findsOneWidget);
    expect(find.byType(EventHeroCard), findsOneWidget);
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(find.byType(EventScreen), findsOneWidget);
  });

  testWidgets('AC-4.6 belge gelmeden 10 saniye sonunda sayfa kapanır', (
    tester,
  ) async {
    final events = FakeEventRepository(owned: listOf([_event]));
    await pumpApp(
      tester,
      auth: FakeAuthRepository(authUser()),
      profiles: FakeProfileRepository()..initial = snap(appUser()),
      events: events,
    );
    await tester.tap(find.text('Ayşe ile Mert'));
    await tester.pump();
    await tester.pump();
    expect(events.watched, contains('event:d1'));
    events.emitDoc(docOf(null, cache: true));
    await tester.pump(const Duration(milliseconds: 9900));
    await tester.pump();
    expect(stack(tester), ['/dugunler', '/dugunler/d1']);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(stack(tester), ['/dugunler']);
    await tester.pumpAndSettle();
    expect(find.byType(EventScreen), findsNothing);
    expect(find.byType(EventsScreen), findsOneWidget);
  });

  testWidgets('AC-4.6 sunucudan belge yok gelince sayfa kapanır', (
    tester,
  ) async {
    final events = await openEventPage(tester);
    events.emitDoc(docOf(null));
    await tester.pumpAndSettle();
    expect(find.byType(EventScreen), findsNothing);
    expect(find.byType(EventsScreen), findsOneWidget);
  });

  testWidgets('AC-4.6 permission-denied ile organizatör S21e döner', (
    tester,
  ) async {
    final events = await openEventPage(tester, role: UserRole.organizer);
    events.emitDoc(docOf(wedding(owner: 'c1')));
    await tester.pumpAndSettle();
    events.failDoc(const EventException(EventFailure.permissionDenied));
    await tester.pumpAndSettle();
    expect(find.byType(EventScreen), findsNothing);
    expect(find.byType(OrganizerPanelScreen), findsOneWidget);
  });

  for (final failure in [EventFailure.network, EventFailure.unknown]) {
    testWidgets(
      'AC-4.6 ${failure.name} hatasında hata görünümü ve Tekrar dene',
      (tester) async {
        final events = await openEventPage(tester);
        events.failDoc(EventException(failure));
        await tester.pumpAndSettle();
        expect(find.byType(EventScreen), findsOneWidget);
        expect(find.text('Düğün yüklenemedi.'), findsOneWidget);
        events.docs['d1'] = docOf(_event);
        await tester.tap(find.widgetWithText(FilledButton, 'Tekrar dene'));
        await tester.pumpAndSettle();
        expect(events.watched.where((w) => w == 'event:d1'), hasLength(2));
        expect(find.byType(PlanView), findsOneWidget);
      },
    );
  }
}
