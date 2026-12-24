import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/plan/presentation/plan_links.dart';
import 'package:dugunplan/features/seating/domain/seating_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../account/fakes.dart';
import '../events/fakes.dart';
import '../guests/guests_helpers.dart';
import '../plan/fakes.dart';

/// P08 testlerinin ortak kurulumu (P-8.9).
class SeatingSetup {
  SeatingSetup(this.event, this.role);

  final WeddingEvent event;
  final UserRole role;
  final events = FakeEventRepository();
  final guests = FakeGuestRepository();
  final tables = FakeTableRepository();
  final profiles = FakeProfileRepository();

  bool get organizer => role == UserRole.organizer;

  String get planPath =>
      organizer ? Paths.organizerEvent(event.id) : Paths.event(event.id);
  String get seatingPath =>
      organizer ? Paths.organizerSeating(event.id) : Paths.seating(event.id);
  String get newPath =>
      organizer ? Paths.organizerNewTable(event.id) : Paths.newTable(event.id);
  String editPath(String id) => organizer
      ? Paths.organizerTable(event.id, id)
      : Paths.table(event.id, id);
}

SeatingTable masa(
  String id,
  String label, {
  int capacity = 10,
  List<String> guests = const [],
  String eventId = 'd1',
}) => SeatingTable(
  id: id,
  eventId: eventId,
  label: label,
  capacity: capacity,
  guestIds: guests,
);

/// Dolu örnek: üç masa (Aile 2/8, Masa 2 dolu 2/2, Masa 10 boş 0/6); iki
/// masasız Geliyor.
List<SeatingTable> fullTables() => [
  masa('t3', 'Masa 10', capacity: 6),
  masa('t1', 'Aile', capacity: 8, guests: ['k1', 'k2']),
  masa('t2', 'Masa 2', capacity: 2, guests: ['k4', 'k7']),
];

List<Guest> seatingGuests() => [
  konuk('k1', 'Ayşe Yılmaz', side: GuestSide.bride, table: 't1'),
  konuk('k2', 'Aydın Kaya', side: GuestSide.groom, table: 't1'),
  konuk('k3', 'Burak Demir'),
  konuk('k4', 'Çağla Er', table: 't2'),
  konuk('k5', 'Işık Can'),
  konuk('k7', 'Zehra Ak', table: 't2'),
  konuk('k8', 'Deniz Su', side: GuestSide.both),
  konuk('k9', 'Ece Tan'),
];

List<Rsvp> seatingRsvps() => [
  rsvp('k1', RsvpStatus.attending),
  rsvp('k2', RsvpStatus.attending),
  rsvp('k3', RsvpStatus.declined),
  rsvp('k4', RsvpStatus.attending),
  rsvp('k5', RsvpStatus.pending),
  rsvp('k7', RsvpStatus.attending),
  rsvp('k8', RsvpStatus.attending),
  rsvp('k9', RsvpStatus.attending),
];

void fillSeating(SeatingSetup b) {
  b.tables.tables.initial = values(fullTables());
  b.guests.guests.initial = values(seatingGuests());
  b.guests.rsvps.initial = values(seatingRsvps());
}

/// Uygulamayı açar ve S07 → S12 (→ masa formu) yığınını kurar. [open] null
/// ise S12, 'new' ise yeni masa, başka bir değer ise o masanın düzenlemesi.
Future<SeatingSetup> openSeatingPage(
  WidgetTester tester, {
  UserRole role = UserRole.couple,
  WeddingEvent? event,
  void Function(SeatingSetup b)? prepare,
  String? open,
  bool noDoc = false,
  Size size = const Size(412, 915),
  double textScale = 1,
  bool disableAnimations = false,
  bool settle = true,
  bool planOnly = false,
}) async {
  final e =
      event ??
      (role == UserRole.couple
          ? wedding()
          : wedding(owner: 'c1', organizer: selin));
  final b = SeatingSetup(e, role);
  if (role == UserRole.couple) {
    b.events.owned = listOf([e]);
  } else {
    b.events.assigned = listOf([e]);
  }
  if (!noDoc) b.events.docs[e.id] = docOf(e);
  b.profiles.initial = snap(appUser(role: role));
  prepare?.call(b);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: b.profiles,
    events: b.events,
    guests: b.guests,
    tables: b.tables,
    links: defaultPlanLinks,
    size: size,
    textScale: textScale,
    disableAnimations: disableAnimations,
  );
  final router = GoRouter.of(tester.element(find.byType(Navigator).first));
  router.push(b.planPath);
  await tester.pump();
  if (!planOnly) {
    router.push(b.seatingPath);
    await tester.pump();
  }
  if (open != null && !planOnly) {
    router.push(open == 'new' ? b.newPath : b.editPath(open));
    await tester.pump();
  }
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  return b;
}
