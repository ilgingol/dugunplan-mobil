import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/core/model/enums.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/budget/domain/expense.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';
import 'package:dugunplan/features/plan/presentation/plan_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../account/fakes.dart';
import '../events/fakes.dart';
import '../plan/fakes.dart';

/// P06 testlerinin ortak kurulumu (P-6.9).
class BudgetSetup {
  BudgetSetup(this.event, this.role);

  final WeddingEvent event;
  final UserRole role;
  final events = FakeEventRepository();
  final budgets = FakeBudgetRepository();
  final profiles = FakeProfileRepository();

  bool get organizer => role == UserRole.organizer;

  String get planPath =>
      organizer ? Paths.organizerEvent(event.id) : Paths.event(event.id);
  String get budgetPath =>
      organizer ? Paths.organizerBudget(event.id) : Paths.budget(event.id);
  String get newPath => organizer
      ? Paths.organizerNewExpense(event.id)
      : Paths.newExpense(event.id);
  String editPath(String id) => organizer
      ? Paths.organizerExpense(event.id, id)
      : Paths.expense(event.id, id);
}

Expense gider(
  String id,
  int lira, {
  ServiceCategory category = ServiceCategory.venue,
  String? note,
  String eventId = 'd1',
}) => Expense(
  id: id,
  eventId: eventId,
  category: category,
  amountKurus: lira * 100,
  note: note,
);

/// Taslaktaki dolu örnek: 186.000 / 300.000 ₺, yedi gider.
List<Expense> fullExpenses() => [
  gider('e1', 60000, note: 'Kır bahçesi'),
  gider('e2', 45000, category: ServiceCategory.catering, note: 'Akşam yemeği'),
  gider('e3', 32000, category: ServiceCategory.photo, note: 'Fotoğrafçı'),
  gider('e4', 28000, category: ServiceCategory.music, note: 'DJ'),
  gider('e5', 12000, category: ServiceCategory.attire, note: 'Gelinlik'),
  gider('e6', 4500, category: ServiceCategory.flowers),
  gider('e7', 4500, category: ServiceCategory.invitation),
];

void fillBudget(BudgetSetup b, {int? targetLira = 300000}) {
  b.budgets.budgets.initial = sdoc(
    targetLira == null ? null : budget(targetLira * 100),
  );
  b.budgets.expenses.initial = values(fullExpenses());
}

/// Uygulamayı açar ve S07 → S08 (→ S09) yığınını yönlendiriciyle kurar.
/// [open] null ise S08, 'new' ise yeni gider, başka bir değer ise o
/// kimlikli giderin düzenlemesi açılır.
Future<BudgetSetup> openBudgetPage(
  WidgetTester tester, {
  UserRole role = UserRole.couple,
  WeddingEvent? event,
  void Function(BudgetSetup b)? prepare,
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
  final b = BudgetSetup(e, role);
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
    budgets: b.budgets,
    links: defaultPlanLinks,
    size: size,
    textScale: textScale,
    disableAnimations: disableAnimations,
  );
  final router = GoRouter.of(tester.element(find.byType(Navigator).first));
  router.push(b.planPath);
  await tester.pump();
  if (!planOnly) {
    router.push(b.budgetPath);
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

/// En üstteki sayfanın yolu.
String locationOf(WidgetTester tester) => stackOf(tester).last;

Finder get fab => find.byType(FloatingActionButton);

Finder semanticsLabel(String label) => find.bySemanticsLabel(label);
