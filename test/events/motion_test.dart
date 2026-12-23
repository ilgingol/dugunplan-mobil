import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/presentation/widgets/motion.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/event_form_screen.dart';
import 'package:dugunplan/features/events/presentation/events_screen.dart';
import 'package:dugunplan/features/events/presentation/organizer_panel_screen.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import 'fakes.dart';

Future<void> until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 10 && finder.evaluate().isEmpty; i++) {
    await tester.pump();
  }
  expect(finder, findsOneWidget);
}

/// İlk karelerden sonra animasyonun 650 ms içinde bittiğini denetler.
Future<void> expectDoneIn650(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
  }
  expect(tester.hasRunningAnimations, isTrue);
  await tester.pump(const Duration(milliseconds: 650));
  // Son değere 650 ms'de ulaşılır; Flutter bitişi bir sonraki karede işler.
  await tester.pump(const Duration(milliseconds: 16));
  expect(tester.hasRunningAnimations, isFalse);
}

Future<FakeEventRepository> openCouple(
  WidgetTester tester, {
  EventListSnapshot? owned,
  bool noList = false,
  bool disableAnimations = false,
}) async {
  final events = FakeEventRepository(owned: owned)
    ..owned = noList ? null : (owned ?? listOf(const []));
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(appUser()),
    events: events,
    settle: false,
    disableAnimations: disableAnimations,
  );
  await until(tester, find.byType(EventsScreen));
  return events;
}

Future<FakeEventRepository> openOrganizer(
  WidgetTester tester, {
  EventListSnapshot? assigned,
  bool noList = false,
  bool disableAnimations = false,
}) async {
  final events = FakeEventRepository()
    ..assigned = noList ? null : (assigned ?? listOf(const []));
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()
      ..initial = snap(appUser(role: UserRole.organizer, name: 'Selin Kaya')),
    events: events,
    settle: false,
    disableAnimations: disableAnimations,
  );
  await until(tester, find.byType(OrganizerPanelScreen));
  return events;
}

void expectAllOpaque(WidgetTester tester) {
  for (final type in [Rise, PopIn]) {
    for (final opacity in tester.widgetList<Opacity>(
      find.descendant(of: find.byType(type), matching: find.byType(Opacity)),
    )) {
      expect(opacity.opacity, 1, reason: '$type');
    }
  }
}

void main() {
  group('AC-4.7 animasyon 650 ms içinde biter', () {
    testWidgets('S05 dolu', (tester) async {
      await openCouple(tester, owned: listOf([wedding()]));
      await expectDoneIn650(tester);
    });

    testWidgets('S05 boş (kemerli çizim dahil)', (tester) async {
      await openCouple(tester);
      await expectDoneIn650(tester);
    });

    testWidgets('S21 boş', (tester) async {
      await openOrganizer(tester);
      await expectDoneIn650(tester);
    });

    testWidgets('S21 dolu', (tester) async {
      await openOrganizer(tester, assigned: listOf([wedding(owner: 'c1')]));
      await expectDoneIn650(tester);
    });

    testWidgets('S06 yeni', (tester) async {
      await openCouple(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Düğün oluştur'));
      await until(tester, find.byType(EventFormScreen));
      await expectDoneIn650(tester);
    });
  });

  testWidgets('AC-4.7 S05 yükleniyordan veriye geçişte animasyon tekrar '
      'başlamaz', (tester) async {
    final events = await openCouple(tester, noList: true);
    await tester.pumpAndSettle();
    expect(find.byType(ListSkeleton), findsOneWidget);
    events.emitOwned(listOf([wedding()]));
    await until(tester, find.byType(EventHeroCard));
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
  });

  testWidgets('AC-4.7 S21 yükleniyordan veriye geçişte animasyon tekrar '
      'başlamaz', (tester) async {
    final events = await openOrganizer(tester, noList: true);
    await tester.pumpAndSettle();
    expect(find.byType(ListSkeleton), findsOneWidget);
    events.emitAssigned(listOf([wedding(owner: 'c1')]));
    await until(tester, find.byType(EventHeroCard));
    expect(tester.hasRunningAnimations, isFalse);
    expectAllOpaque(tester);
  });

  group('AC-4.7 animasyon azaltmada ilk kare son hâldir', () {
    testWidgets('S05 boş', (tester) async {
      await openCouple(tester, disableAnimations: true);
      await until(tester, find.byType(EmptyArch));
      expect(tester.hasRunningAnimations, isFalse);
      expectAllOpaque(tester);
    });

    testWidgets('S05 dolu', (tester) async {
      await openCouple(
        tester,
        owned: listOf([wedding()]),
        disableAnimations: true,
      );
      await until(tester, find.byType(EventHeroCard));
      expect(tester.hasRunningAnimations, isFalse);
      expectAllOpaque(tester);
    });

    testWidgets('S21 boş', (tester) async {
      await openOrganizer(tester, disableAnimations: true);
      await until(tester, find.byType(EmptyArch));
      expect(tester.hasRunningAnimations, isFalse);
      expectAllOpaque(tester);
    });
  });
}
