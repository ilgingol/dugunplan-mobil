import 'dart:async';

import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/app/session.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/presentation/account_status_view.dart';
import 'package:dugunplan/features/account/presentation/profile_screen.dart';
import 'package:dugunplan/features/account/presentation/register_screen.dart';
import 'package:dugunplan/features/account/presentation/verify_email_screen.dart';
import 'package:dugunplan/features/budget/presentation/budget_screen.dart';
import 'package:dugunplan/features/budget/presentation/expense_form_screen.dart';
import 'package:dugunplan/features/events/presentation/event_form_screen.dart';
import 'package:dugunplan/features/events/presentation/event_screen.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/organizer_panel_screen.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/guests/presentation/guest_form_screen.dart';
import 'package:dugunplan/features/guests/presentation/guests_screen.dart';
import 'package:dugunplan/features/seating/presentation/seating_screen.dart';
import 'package:dugunplan/features/seating/presentation/table_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../account/fakes.dart';
import '../budget/budget_helpers.dart' show fillBudget, openBudgetPage;
import '../guests/guests_helpers.dart' show fillGuests, openGuestsPage;
import '../seating/seating_helpers.dart' show fillSeating, openSeatingPage;
import 'fakes.dart';

GoRouter routerOf(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first));

/// Yığındaki sayfaların yolları, alttan üste.
List<String> stack(WidgetTester tester) => [
  for (final match in routerOf(
    tester,
  ).routerDelegate.currentConfiguration.matches)
    match.matchedLocation,
];

Future<FakeProfileRepository> openAs(
  WidgetTester tester,
  UserRole role, {
  bool cache = false,
  FakeEventRepository? events,
}) async {
  final profiles = FakeProfileRepository()
    ..initial = snap(appUser(role: role), cache: cache);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: profiles,
    events: events,
  );
  return profiles;
}

Future<void> openProfileFromStart(WidgetTester tester) async {
  await tester.tap(find.byType(InitialsButton));
  await tester.pumpAndSettle();
  expect(find.byType(ProfileScreen), findsOneWidget);
}

void main() {
  group('AC-4.6 redirectFor rol satırları', () {
    const paths = [
      '/',
      '/giris',
      '/kayit',
      '/dogrulama',
      '/durum',
      '/profil',
      '/dugunler',
      '/dugunler/yeni',
      '/dugunler/abc',
      '/dugunler/',
      '/dugunler/a/b',
      '/organizator',
      '/organizator/abc',
      '/organizator/',
      '/organizator/a/b',
      '/bilinmeyen',
    ];
    const allowed = {
      UserRole.couple: {
        '/profil',
        '/dugunler',
        '/dugunler/yeni',
        '/dugunler/abc',
      },
      UserRole.organizer: {'/profil', '/organizator', '/organizator/abc'},
      UserRole.vendor: {'/profil'},
      UserRole.admin: {'/profil'},
      null: {'/profil'},
    };
    const targets = {
      UserRole.couple: '/dugunler',
      UserRole.organizer: '/organizator',
      UserRole.vendor: '/profil',
      UserRole.admin: '/profil',
      null: '/profil',
    };
    for (final role in allowed.keys) {
      test('${role?.name ?? 'null'} rolü', () {
        for (final path in paths) {
          final result = redirectFor(
            SessionStatus.active,
            registering: false,
            location: path,
            role: role,
          );
          expect(
            result,
            allowed[role]!.contains(path) ? isNull : targets[role],
            reason: path,
          );
        }
      });
    }

    test('çift /organizator, organizatör /dugunler/yeni açamaz', () {
      expect(
        redirectFor(
          SessionStatus.active,
          registering: false,
          location: Paths.organizer,
          role: UserRole.couple,
        ),
        Paths.events,
      );
      expect(
        redirectFor(
          SessionStatus.active,
          registering: false,
          location: Paths.newEvent,
          role: UserRole.organizer,
        ),
        Paths.organizer,
      );
    });

    test('rol yalnız active durumunda kullanılır', () {
      expect(
        redirectFor(
          SessionStatus.inactive,
          registering: false,
          location: Paths.events,
          role: UserRole.couple,
        ),
        Paths.status,
      );
    });

    test('yol yardımcıları', () {
      expect(Paths.event('d1'), '/dugunler/d1');
      expect(Paths.organizerEvent('d1'), '/organizator/d1');
      expect(startPathOf(UserRole.couple), '/dugunler');
      expect(startPathOf(UserRole.organizer), '/organizator');
      expect(startPathOf(UserRole.vendor), '/profil');
      expect(startPathOf(UserRole.admin), '/profil');
      expect(startPathOf(null), '/profil');
    });
  });

  group('AC-4.6 başlangıç sayfaları', () {
    testWidgets('çift S05, organizatör S21, tedarikçi ve yönetici S04', (
      tester,
    ) async {
      await openAs(tester, UserRole.couple);
      expect(find.byType(EventsScreen), findsOneWidget);
      expect(stack(tester), ['/dugunler']);
    });

    testWidgets('organizatör S21 ile açılır', (tester) async {
      await openAs(tester, UserRole.organizer);
      expect(find.byType(OrganizerPanelScreen), findsOneWidget);
      expect(stack(tester), ['/organizator']);
    });

    for (final role in [UserRole.vendor, UserRole.admin]) {
      testWidgets('${role.name} S04 ile açılır, geri düğmesi yok', (
        tester,
      ) async {
        await openAs(tester, role);
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(stack(tester), ['/profil']);
        expect(find.byType(BackButton), findsNothing);
      });
    }

    for (final role in [UserRole.couple, UserRole.organizer]) {
      testWidgets('${role.name} S04 baş harf düğmesiyle açılır, geri döner', (
        tester,
      ) async {
        await openAs(tester, role);
        final start = stack(tester).single;
        await openProfileFromStart(tester);
        expect(find.byType(BackButton), findsOneWidget);
        expect(stack(tester), [start, '/profil']);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(stack(tester), [start]);
      });
    }
  });

  group('AC-4.6 geri tuşu S05e döner', () {
    testWidgets('yeni düğün sayfasından', (tester) async {
      await openAs(tester, UserRole.couple);
      await tester.tap(find.text('Düğün oluştur'));
      await tester.pumpAndSettle();
      expect(find.byType(EventFormScreen), findsOneWidget);
      expect(stack(tester), ['/dugunler', '/dugunler/yeni']);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler']);
      expect(find.byType(EventsScreen), findsOneWidget);
    });

    testWidgets('düğün sayfasından', (tester) async {
      final event = wedding();
      await openAs(
        tester,
        UserRole.couple,
        events: FakeEventRepository(
          owned: listOf([event]),
          docs: {'d1': docOf(event)},
        ),
      );
      await tester.tap(find.text('Ayşe ile Mert'));
      await tester.pumpAndSettle();
      expect(find.byType(EventScreen), findsOneWidget);
      expect(stack(tester), ['/dugunler', '/dugunler/d1']);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler']);
    });

    testWidgets('organizatör düğün sayfasından S21e döner', (tester) async {
      final event = wedding(owner: 'c1');
      await openAs(
        tester,
        UserRole.organizer,
        events: FakeEventRepository(
          assigned: listOf([event]),
          docs: {'d1': docOf(event)},
        ),
      );
      await tester.tap(find.text('Ayşe ile Mert'));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator', '/organizator/d1']);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
    });
  });

  group('AC-4.6 rol değişimi', () {
    testWidgets('S04 açıkken couple → organizer', (tester) async {
      final profiles = await openAs(tester, UserRole.couple);
      await openProfileFromStart(tester);
      profiles.emit(snap(appUser(role: UserRole.organizer)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
      expect(find.byType(OrganizerPanelScreen), findsOneWidget);
    });

    testWidgets('S04 açıkken couple → vendor', (tester) async {
      final profiles = await openAs(tester, UserRole.couple);
      await openProfileFromStart(tester);
      profiles.emit(snap(appUser(role: UserRole.vendor)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/profil']);
      expect(find.byType(BackButton), findsNothing);
    });

    testWidgets('S21 → S04 açıkken organizer → couple', (tester) async {
      final profiles = await openAs(tester, UserRole.organizer);
      await openProfileFromStart(tester);
      profiles.emit(snap(appUser()));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler']);
      expect(find.byType(EventsScreen), findsOneWidget);
    });

    testWidgets('vendor S04teyken rol couple olunca S05 açılır', (
      tester,
    ) async {
      final profiles = await openAs(tester, UserRole.vendor);
      profiles.emit(snap(appUser()));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler']);
    });

    testWidgets('/dugunler/yeni açıkken rol değişince yalnız S21 kalır', (
      tester,
    ) async {
      final profiles = await openAs(tester, UserRole.couple);
      await tester.tap(find.text('Düğün oluştur'));
      await tester.pumpAndSettle();
      profiles.emit(snap(appUser(role: UserRole.organizer)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
      expect(find.byType(EventFormScreen), findsNothing);
    });

    testWidgets('/dugunler/:id açıkken rol değişince yalnız S04 kalır', (
      tester,
    ) async {
      final event = wedding();
      final profiles = await openAs(
        tester,
        UserRole.couple,
        events: FakeEventRepository(
          owned: listOf([event]),
          docs: {'d1': docOf(event)},
        ),
      );
      await tester.tap(find.text('Ayşe ile Mert'));
      await tester.pumpAndSettle();
      profiles.emit(snap(appUser(role: UserRole.admin)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/profil']);
      expect(find.byType(EventScreen), findsNothing);
    });

    testWidgets('önbellekten gelen rolden sonra sunucudan farklı rol', (
      tester,
    ) async {
      final profiles = await openAs(tester, UserRole.couple, cache: true);
      expect(stack(tester), ['/dugunler']);
      profiles.emit(snap(appUser(role: UserRole.organizer)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
    });

    testWidgets('active → inactive → farklı rolle active', (tester) async {
      final profiles = await openAs(tester, UserRole.couple);
      profiles.emit(snap(appUser(active: false)));
      await tester.pumpAndSettle();
      expect(find.byType(AccountStatusView), findsOneWidget);
      profiles.emit(snap(appUser(role: UserRole.organizer)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
    });

    testWidgets('ad değişikliği yığını değiştirmez', (tester) async {
      final profiles = await openAs(tester, UserRole.couple);
      await openProfileFromStart(tester);
      profiles.emit(snap(appUser(name: 'Ayşe Kaya')));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler', '/profil']);
    });
  });

  testWidgets('AC-4.6 kayıt sürerken S02 açık kalır', (tester) async {
    final auth = FakeAuthRepository();
    final profiles = FakeProfileRepository();
    await pumpApp(tester, auth: auth, profiles: profiles);
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pumpAndSettle();
    final gate = Completer<void>();
    profiles.gates['create'] = gate;
    await tester.enterText(field('Ad'), 'Ayşe Yılmaz');
    await tester.enterText(field('E-posta'), 'ayse@ornek.com');
    await tester.enterText(field('Şifre'), 'abcdefg1');
    await tester.enterText(field('Şifre tekrarı'), 'abcdefg1');
    await tester.pump();
    final button = find.widgetWithText(FilledButton, 'Hesap oluştur');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    await tester.pump();
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(stack(tester), ['/giris', '/kayit']);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
  });

  group('AC-5.5 ayarlar yolu', () {
    String? target(String location, UserRole role) => redirectFor(
      SessionStatus.active,
      registering: false,
      location: location,
      role: role,
    );

    test('yalnız çifte ve tek kimlikle izinli', () {
      expect(Paths.eventSettings('d1'), '/dugunler/d1/ayarlar');
      expect(target('/dugunler/abc/ayarlar', UserRole.couple), isNull);
      expect(target('/dugunler/abc/ayarlar/x', UserRole.couple), Paths.events);
      expect(target('/dugunler//ayarlar', UserRole.couple), Paths.events);
      expect(
        target('/organizator/abc/ayarlar', UserRole.organizer),
        Paths.organizer,
      );
      expect(
        target('/dugunler/abc/ayarlar', UserRole.organizer),
        Paths.organizer,
      );
    });

    Future<FakeProfileRepository> openSettings(WidgetTester tester) async {
      final event = wedding();
      final profiles = await openAs(
        tester,
        UserRole.couple,
        events: FakeEventRepository(
          owned: listOf([event]),
          docs: {'d1': docOf(event)},
        ),
      );
      await tester.tap(find.text('Ayşe ile Mert'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Düğün ayarları'));
      await tester.pumpAndSettle();
      return profiles;
    }

    testWidgets('S05 → S07 → ayarlar; geri tuşuyla sırayla dönüş', (
      tester,
    ) async {
      await openSettings(tester);
      expect(stack(tester), [
        '/dugunler',
        '/dugunler/d1',
        '/dugunler/d1/ayarlar',
      ]);
      expect(find.widgetWithText(AppBar, 'Düğün ayarları'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler', '/dugunler/d1']);
      expect(find.widgetWithText(AppBar, 'Plan özeti'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler']);
      expect(find.byType(EventsScreen), findsOneWidget);
    });

    testWidgets('ayarlar açıkken rol değişince yalnız yeni başlangıç kalır', (
      tester,
    ) async {
      final profiles = await openSettings(tester);
      profiles.emit(snap(appUser(role: UserRole.organizer)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
      expect(find.byType(EventScreen), findsNothing);
    });
  });

  group('AC-6.4 bütçe yolları', () {
    String? target(String location, UserRole? role) => redirectFor(
      SessionStatus.active,
      registering: false,
      location: location,
      role: role,
    );

    test('yollar', () {
      expect(Paths.budget('d1'), '/dugunler/d1/butce');
      expect(Paths.newExpense('d1'), '/dugunler/d1/butce/yeni');
      expect(Paths.expense('d1', 'e1'), '/dugunler/d1/butce/e1');
      expect(Paths.organizerBudget('d1'), '/organizator/d1/butce');
      expect(Paths.organizerNewExpense('d1'), '/organizator/d1/butce/yeni');
      expect(Paths.organizerExpense('d1', 'e1'), '/organizator/d1/butce/e1');
    });

    test('çifte yalnız /dugunler altındaki bütçe yolları izinli', () {
      for (final path in [
        '/dugunler/abc/butce',
        '/dugunler/abc/butce/yeni',
        '/dugunler/abc/butce/e1',
      ]) {
        expect(target(path, UserRole.couple), isNull, reason: path);
        expect(target(path, UserRole.organizer), Paths.organizer, reason: path);
        expect(target(path, UserRole.vendor), Paths.profile, reason: path);
        expect(target(path, UserRole.admin), Paths.profile, reason: path);
        expect(target(path, null), Paths.profile, reason: path);
      }
      for (final path in [
        '/dugunler//butce',
        '/dugunler/abc/butce/',
        '/dugunler/abc/butce/e1/x',
        '/dugunler/abc/butcex',
        '/dugunler/abc/x/butce',
      ]) {
        expect(target(path, UserRole.couple), Paths.events, reason: path);
      }
    });

    test('organizatöre yalnız /organizator altındaki bütçe yolları izinli', () {
      for (final path in [
        '/organizator/abc/butce',
        '/organizator/abc/butce/yeni',
        '/organizator/abc/butce/e1',
      ]) {
        expect(target(path, UserRole.organizer), isNull, reason: path);
        expect(target(path, UserRole.couple), Paths.events, reason: path);
      }
      expect(
        target('/organizator//butce', UserRole.organizer),
        Paths.organizer,
      );
      expect(
        target('/organizator/abc/butce/e1/x', UserRole.organizer),
        Paths.organizer,
      );
    });

    testWidgets('S07 → S08 → S09 yığını ve geri tuşu', (tester) async {
      await openBudgetPage(tester, open: 'e1', prepare: fillBudget);
      expect(stack(tester), [
        '/dugunler',
        '/dugunler/d1',
        '/dugunler/d1/butce',
        '/dugunler/d1/butce/e1',
      ]);
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), [
        '/dugunler',
        '/dugunler/d1',
        '/dugunler/d1/butce',
      ]);
      expect(find.byType(BudgetScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler', '/dugunler/d1']);
      expect(find.widgetWithText(AppBar, 'Plan özeti'), findsOneWidget);
    });

    testWidgets('S09 tam ekran iletişim sayfasıdır', (tester) async {
      await openBudgetPage(tester, open: 'new');
      final route = ModalRoute.of(
        tester.element(find.byType(ExpenseFormScreen)),
      )!;
      expect(route, isA<PageRoute<void>>());
      expect((route as PageRoute<void>).fullscreenDialog, isTrue);
    });

    testWidgets('S09 açıkken rol değişince yalnız yeni başlangıç kalır', (
      tester,
    ) async {
      final b = await openBudgetPage(tester, open: 'new');
      b.profiles.emit(snap(appUser(role: UserRole.organizer)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
      expect(find.byType(BudgetScreen), findsNothing);
      expect(find.byType(ExpenseFormScreen), findsNothing);
    });
  });

  group('AC-7.4 davetli yolları', () {
    String? target(String location, UserRole? role) => redirectFor(
      SessionStatus.active,
      registering: false,
      location: location,
      role: role,
    );

    test('yollar', () {
      expect(Paths.guests('d1'), '/dugunler/d1/davetliler');
      expect(Paths.newGuest('d1'), '/dugunler/d1/davetliler/yeni');
      expect(Paths.guest('d1', 'k1'), '/dugunler/d1/davetliler/k1');
      expect(Paths.organizerGuests('d1'), '/organizator/d1/davetliler');
      expect(Paths.organizerNewGuest('d1'), '/organizator/d1/davetliler/yeni');
      expect(Paths.organizerGuest('d1', 'k1'), '/organizator/d1/davetliler/k1');
    });

    test('çifte yalnız /dugunler altındaki davetli yolları izinli', () {
      for (final path in [
        '/dugunler/abc/davetliler',
        '/dugunler/abc/davetliler/yeni',
        '/dugunler/abc/davetliler/k1',
      ]) {
        expect(target(path, UserRole.couple), isNull, reason: path);
        expect(target(path, UserRole.organizer), Paths.organizer, reason: path);
        expect(target(path, UserRole.vendor), Paths.profile, reason: path);
        expect(target(path, UserRole.admin), Paths.profile, reason: path);
        expect(target(path, null), Paths.profile, reason: path);
      }
      for (final path in [
        '/dugunler//davetliler',
        '/dugunler/abc/davetliler/',
        '/dugunler/abc/davetliler/k1/x',
        '/dugunler/abc/davetlilerx',
        '/dugunler/abc/x/davetliler',
      ]) {
        expect(target(path, UserRole.couple), Paths.events, reason: path);
      }
    });

    test('organizatöre yalnız /organizator altındaki davetli yolları '
        'izinli', () {
      for (final path in [
        '/organizator/abc/davetliler',
        '/organizator/abc/davetliler/yeni',
        '/organizator/abc/davetliler/k1',
      ]) {
        expect(target(path, UserRole.organizer), isNull, reason: path);
        expect(target(path, UserRole.couple), Paths.events, reason: path);
        expect(target(path, UserRole.vendor), Paths.profile, reason: path);
      }
      expect(
        target('/organizator//davetliler', UserRole.organizer),
        Paths.organizer,
      );
      expect(
        target('/organizator/abc/davetliler/k1/x', UserRole.organizer),
        Paths.organizer,
      );
    });

    testWidgets('S07 → S10 → S11 yığını ve geri tuşu', (tester) async {
      await openGuestsPage(tester, open: 'k1', prepare: fillGuests);
      expect(stack(tester), [
        '/dugunler',
        '/dugunler/d1',
        '/dugunler/d1/davetliler',
        '/dugunler/d1/davetliler/k1',
      ]);
      expect(find.byType(GuestFormScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), [
        '/dugunler',
        '/dugunler/d1',
        '/dugunler/d1/davetliler',
      ]);
      expect(find.byType(GuestsScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler', '/dugunler/d1']);
      expect(find.widgetWithText(AppBar, 'Plan özeti'), findsOneWidget);
    });

    testWidgets('organizatör S21 → S07 → S10 → S11 yığını', (tester) async {
      await openGuestsPage(tester, role: UserRole.organizer, open: 'new');
      expect(stack(tester), [
        '/organizator',
        '/organizator/d1',
        '/organizator/d1/davetliler',
        '/organizator/d1/davetliler/yeni',
      ]);
    });

    testWidgets('S11 tam ekran iletişim sayfasıdır', (tester) async {
      await openGuestsPage(tester, open: 'new');
      final route = ModalRoute.of(
        tester.element(find.byType(GuestFormScreen)),
      )!;
      expect(route, isA<PageRoute<void>>());
      expect((route as PageRoute<void>).fullscreenDialog, isTrue);
    });

    testWidgets('S11 açıkken rol değişince yalnız yeni başlangıç kalır', (
      tester,
    ) async {
      final b = await openGuestsPage(tester, open: 'new');
      b.profiles.emit(snap(appUser(role: UserRole.organizer)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
      expect(find.byType(GuestsScreen), findsNothing);
      expect(find.byType(GuestFormScreen), findsNothing);
    });
  });

  group('AC-8.4 masa yolları', () {
    String? target(String location, UserRole? role) => redirectFor(
      SessionStatus.active,
      registering: false,
      location: location,
      role: role,
    );

    test('yollar', () {
      expect(Paths.seating('d1'), '/dugunler/d1/masalar');
      expect(Paths.newTable('d1'), '/dugunler/d1/masalar/yeni');
      expect(Paths.table('d1', 't1'), '/dugunler/d1/masalar/t1');
      expect(Paths.organizerSeating('d1'), '/organizator/d1/masalar');
      expect(Paths.organizerNewTable('d1'), '/organizator/d1/masalar/yeni');
      expect(Paths.organizerTable('d1', 't1'), '/organizator/d1/masalar/t1');
    });

    test('çifte yalnız /dugunler altındaki masa yolları izinli', () {
      for (final path in [
        '/dugunler/abc/masalar',
        '/dugunler/abc/masalar/yeni',
        '/dugunler/abc/masalar/t1',
      ]) {
        expect(target(path, UserRole.couple), isNull, reason: path);
        expect(target(path, UserRole.organizer), Paths.organizer, reason: path);
        expect(target(path, UserRole.vendor), Paths.profile, reason: path);
        expect(target(path, UserRole.admin), Paths.profile, reason: path);
        expect(target(path, null), Paths.profile, reason: path);
      }
      for (final path in [
        '/dugunler//masalar',
        '/dugunler/abc/masalar/',
        '/dugunler/abc/masalar/t1/x',
        '/dugunler/abc/masalarx',
      ]) {
        expect(target(path, UserRole.couple), Paths.events, reason: path);
      }
    });

    test('organizatöre yalnız /organizator altındaki masa yolları izinli', () {
      for (final path in [
        '/organizator/abc/masalar',
        '/organizator/abc/masalar/yeni',
        '/organizator/abc/masalar/t1',
      ]) {
        expect(target(path, UserRole.organizer), isNull, reason: path);
        expect(target(path, UserRole.couple), Paths.events, reason: path);
        expect(target(path, UserRole.vendor), Paths.profile, reason: path);
      }
      expect(
        target('/organizator/abc/masalar/t1/x', UserRole.organizer),
        Paths.organizer,
      );
    });

    testWidgets('S07 → S12 → masa formu yığını ve geri tuşu', (tester) async {
      await openSeatingPage(tester, open: 't1', prepare: fillSeating);
      expect(stack(tester), [
        '/dugunler',
        '/dugunler/d1',
        '/dugunler/d1/masalar',
        '/dugunler/d1/masalar/t1',
      ]);
      expect(find.byType(TableFormScreen), findsOneWidget);
      final route = ModalRoute.of(
        tester.element(find.byType(TableFormScreen)),
      )!;
      expect((route as PageRoute<void>).fullscreenDialog, isTrue);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SeatingScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(stack(tester), ['/dugunler', '/dugunler/d1']);
    });

    testWidgets('organizatör S21 → S07 → S12 → yeni masa yığını', (
      tester,
    ) async {
      await openSeatingPage(tester, role: UserRole.organizer, open: 'new');
      expect(stack(tester), [
        '/organizator',
        '/organizator/d1',
        '/organizator/d1/masalar',
        '/organizator/d1/masalar/yeni',
      ]);
    });

    testWidgets('masa formu açıkken rol değişince yalnız yeni başlangıç '
        'kalır', (tester) async {
      final b = await openSeatingPage(tester, open: 'new');
      b.profiles.emit(snap(appUser(role: UserRole.organizer)));
      await tester.pumpAndSettle();
      expect(stack(tester), ['/organizator']);
      expect(find.byType(SeatingScreen), findsNothing);
      expect(find.byType(TableFormScreen), findsNothing);
    });
  });
}
