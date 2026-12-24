import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';
import 'package:dugunplan/features/guests/domain/guest.dart';
import 'package:dugunplan/features/guests/domain/rsvp.dart';
import 'package:dugunplan/features/plan/presentation/plan_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../account/fakes.dart';
import '../events/fakes.dart';
import '../plan/fakes.dart';

/// P07 testlerinin ortak kurulumu (P-7.9).
class GuestSetup {
  GuestSetup(this.event, this.role);

  final WeddingEvent event;
  final UserRole role;
  final events = FakeEventRepository();
  final guests = FakeGuestRepository();

  /// P-8.9: S10 ve S11 masaları da dinler.
  final tables = FakeTableRepository();
  final profiles = FakeProfileRepository();

  bool get organizer => role == UserRole.organizer;

  String get planPath =>
      organizer ? Paths.organizerEvent(event.id) : Paths.event(event.id);
  String get guestsPath =>
      organizer ? Paths.organizerGuests(event.id) : Paths.guests(event.id);
  String get newPath =>
      organizer ? Paths.organizerNewGuest(event.id) : Paths.newGuest(event.id);
  String editPath(String id) => organizer
      ? Paths.organizerGuest(event.id, id)
      : Paths.guest(event.id, id);
}

Guest konuk(
  String id,
  String name, {
  String? phone,
  GuestSide? side,
  String? table,
  String eventId = 'd1',
}) => Guest(
  id: id,
  eventId: eventId,
  name: name,
  phone: phone,
  side: side,
  tableId: table,
);

/// Taslaktaki dolu örnek: 6 davetli; 3 geliyor, 2 bekliyor, 1 gelmiyor.
List<Guest> fullGuests() => [
  konuk('k1', 'Ayşe Yılmaz', phone: '05321234567', side: GuestSide.bride),
  konuk('k2', 'Aydın Kaya', side: GuestSide.groom),
  konuk('k3', 'Burak Demir', phone: '+905339876543'),
  konuk('k4', 'Çağla Er', side: GuestSide.both),
  konuk('k5', 'Işık Can'),
  konuk('k6', 'İlker Öz', side: GuestSide.groom),
];

List<Rsvp> fullRsvps() => [
  rsvp('k1', RsvpStatus.attending),
  rsvp('k2', RsvpStatus.attending),
  rsvp('k3', RsvpStatus.declined),
  rsvp('k4', RsvpStatus.attending),
  rsvp('k5', RsvpStatus.pending),
  // k6'nın yanıtı yok: bekliyor sayılır.
];

void fillGuests(GuestSetup b) {
  b.guests.guests.initial = values(fullGuests());
  b.guests.rsvps.initial = values(fullRsvps());
}

/// Uygulamayı açar ve S07 → S10 (→ S11) yığınını yönlendiriciyle kurar.
/// [open] null ise S10, 'new' ise yeni davetli, başka bir değer ise o
/// kimlikli davetlinin düzenlemesi açılır.
Future<GuestSetup> openGuestsPage(
  WidgetTester tester, {
  UserRole role = UserRole.couple,
  WeddingEvent? event,
  void Function(GuestSetup b)? prepare,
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
  final b = GuestSetup(e, role);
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
    router.push(b.guestsPath);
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

/// Yığındaki sayfaların yolları, alttan üste.
List<String> stackOf(WidgetTester tester) {
  final router = GoRouter.of(tester.element(find.byType(Navigator).first));
  return [
    for (final match in router.routerDelegate.currentConfiguration.matches)
      match.matchedLocation,
  ];
}

String locationOf(WidgetTester tester) => stackOf(tester).last;

Finder get fab => find.byType(FloatingActionButton);
