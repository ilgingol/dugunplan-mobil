import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/plan/presentation/plan_links.dart';
import 'package:dugunplan/features/plan/presentation/plan_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../account/fakes.dart';
import '../events/fakes.dart';
import 'fakes.dart';

/// S07 testlerinin ortak kurulumu (P-5.10).
class PlanSetup {
  PlanSetup(this.event);

  final WeddingEvent event;
  final events = FakeEventRepository();
  final budgets = FakeBudgetRepository();
  final guests = FakeGuestRepository();
  final tables = FakeTableRepository();
  final tasks = FakeTaskRepository();
  final links = FakeLinks();
  final profiles = FakeProfileRepository();

  /// Bütün akışlar: dinleme ve iptal sayıları için.
  List<Feed<Object>> get feeds => [
    budgets.budgets,
    budgets.expenses,
    guests.guests,
    guests.rsvps,
    tables.tables,
    tasks.tasks,
  ];

  /// Her akışın ilk görüntüsünü kaldırır; görüntüler testte gönderilir.
  void holdAll() {
    budgets.budgets.initial = null;
    budgets.expenses.initial = null;
    guests.guests.initial = null;
    guests.rsvps.initial = null;
    tables.tables.initial = null;
    tasks.tasks.initial = null;
  }
}

/// Dolu bütün bölümler: 4 görev (biri bitti), 186.000 / 300.000 ₺, 120
/// davetli (64 geliyor, 44 bekliyor, 12 gelmiyor), 8 masa, 40 kişi yerleşik.
void fillAll(PlanSetup p, {String? lateDue}) {
  p.tasks.tasks.initial = values([
    task('t1', 'Fotoğrafçıyla görüş', due: lateDue ?? '2027-01-13'),
    task('t2', 'Davetiyeleri bastır', due: '2027-01-24'),
    task('t3', 'Pasta tadımı', due: '2027-02-02'),
    task('t4', 'Mekânı gez', due: '2027-01-02', done: true),
  ]);
  p.budgets.budgets.initial = sdoc(budget(30000000));
  p.budgets.expenses.initial = values([
    expense('e1', 10000000),
    expense('e2', 8600000),
  ]);
  final guests = <Guest>[];
  final rsvps = <Rsvp>[];
  for (var i = 0; i < 120; i++) {
    final id = 'g$i';
    final attending = i < 64;
    guests.add(guest(id, table: attending && i < 40 ? 'm${i % 8}' : null));
    if (attending) rsvps.add(rsvp(id, RsvpStatus.attending));
    if (i >= 108) rsvps.add(rsvp(id, RsvpStatus.declined));
  }
  p.guests.guests.initial = values(guests);
  p.guests.rsvps.initial = values(rsvps);
  p.tables.tables.initial = values([for (var i = 0; i < 8; i++) table('m$i')]);
}

/// Başlangıç sayfasından S07'yi yönlendiriciyle açar.
Future<PlanSetup> openPlan(
  WidgetTester tester, {
  UserRole role = UserRole.couple,
  WeddingEvent? event,
  Set<PlanSection>? sections = const {
    PlanSection.tasks,
    PlanSection.budget,
    PlanSection.guests,
    PlanSection.tables,
  },
  void Function(PlanSetup p)? prepare,
  bool pendingDoc = false,
  bool noDoc = false,
  DateTime Function()? now,
  Size size = const Size(412, 915),
  double textScale = 1,
  bool disableAnimations = false,
  bool settle = true,
}) async {
  final e =
      event ??
      (role == UserRole.couple
          ? wedding()
          : wedding(owner: 'c1', organizer: selin));
  final p = PlanSetup(e);
  if (role == UserRole.couple) {
    p.events.owned = listOf([e]);
  } else {
    p.events.assigned = listOf([e]);
  }
  if (!noDoc) p.events.docs[e.id] = docOf(e, pending: pendingDoc);
  p.profiles.initial = snap(appUser(role: role));
  prepare?.call(p);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: p.profiles,
    events: p.events,
    budgets: p.budgets,
    guests: p.guests,
    tables: p.tables,
    tasks: p.tasks,
    links: sections == null ? const {} : p.links.of(sections),
    now: now,
    size: size,
    textScale: textScale,
    disableAnimations: disableAnimations,
  );
  GoRouter.of(tester.element(find.byType(Navigator).first)).push(
    role == UserRole.couple ? Paths.event(e.id) : Paths.organizerEvent(e.id),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  return p;
}

Finder get planView => find.byType(PlanView);

Finder get gear => find.byTooltip('Düğün ayarları');
