import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:dugunplan/features/events/presentation/widgets/wedding_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import 'fakes.dart';

typedef _View = Future<void> Function(WidgetTester t, Size s, double x);

final _today = wedding(id: 't', title: 'Bugünkü düğün', dateKey: '2027-01-10');
final _future = wedding(id: 'f', title: 'Ayşe ile Mert', organizer: selin);
final _past = wedding(id: 'p', title: 'Eski düğün', dateKey: '2026-12-01');
final _archived = wedding(id: 'x', title: 'Arşivli düğün', archived: true);

Future<FakeEventRepository> _couple(
  WidgetTester t,
  Size s,
  double x, {
  EventListSnapshot? owned,
  bool noList = false,
}) async {
  final events = FakeEventRepository(
    owned: owned,
    docs: {
      for (final e in [_today, _future, _past]) e.id: docOf(e),
    },
  )..owned = noList ? null : (owned ?? listOf(const []));
  await pumpApp(
    t,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(appUser()),
    events: events,
    size: s,
    textScale: x,
  );
  return events;
}

Future<void> _organizer(
  WidgetTester t,
  Size s,
  double x, {
  EventListSnapshot? assigned,
}) async {
  final event = wedding(owner: 'c1', organizer: selin);
  await pumpApp(
    t,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()
      ..initial = snap(appUser(role: UserRole.organizer, name: 'Selin Kaya')),
    events: FakeEventRepository(
      assigned: assigned ?? listOf(const []),
      docs: {'d1': docOf(event)},
    ),
    size: s,
    textScale: x,
  );
}

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

final Map<String, _View> _views = {
  'S05 dolu': (t, s, x) =>
      _couple(t, s, x, owned: listOf([_today, _future, _past, _archived])),
  'S05 boş': (t, s, x) => _couple(t, s, x, owned: listOf([_archived])),
  'S05 arşiv açık': (t, s, x) async {
    await _couple(t, s, x, owned: listOf([_future, _archived]));
    await _tap(t, find.byType(ArchiveRow));
  },
  'S05 yükleniyor': (t, s, x) => _couple(t, s, x, noList: true),
  'S05 hata': (t, s, x) async {
    final events = await _couple(t, s, x, noList: true);
    events.failOwned(const EventException(EventFailure.network));
    await t.pumpAndSettle();
  },
  'S06 yeni': (t, s, x) async {
    await _couple(t, s, x);
    await _tap(t, find.widgetWithText(FilledButton, 'Düğün oluştur'));
  },
  'S06 ayarları organizatörsüz': (t, s, x) async {
    await _couple(t, s, x, owned: listOf([_today]));
    await _tap(t, find.text('Bugünkü düğün'));
  },
  'S06 ayarları organizatörlü': (t, s, x) async {
    await _couple(t, s, x, owned: listOf([_future]));
    await _tap(t, find.text('Ayşe ile Mert'));
  },
  'S21 dolu': (t, s, x) => _organizer(
    t,
    s,
    x,
    assigned: listOf([
      wedding(owner: 'c1', organizer: selin),
      wedding(id: 'd2', owner: 'c2', dateKey: '2027-09-05', city: 'Muğla'),
    ]),
  ),
  'S21 boş': (t, s, x) => _organizer(t, s, x),
  'Düğün bilgileri': (t, s, x) async {
    await _organizer(
      t,
      s,
      x,
      assigned: listOf([wedding(owner: 'c1', organizer: selin)]),
    );
    await _tap(t, find.text('Ayşe ile Mert'));
  },
  'Arşiv iletişim kutusu': (t, s, x) async {
    await _couple(t, s, x, owned: listOf([_today]));
    await _tap(t, find.text('Bugünkü düğün'));
    await _tap(t, find.text('Düğünü arşivle'));
    expect(find.byType(AlertDialog), findsOneWidget);
  },
  'Yeni kod iletişim kutusu': (t, s, x) async {
    await _organizer(t, s, x);
    await _tap(t, find.text('Yeni kod al'));
    expect(find.byType(AlertDialog), findsOneWidget);
  },
};

void main() {
  for (final size in const [Size(360, 800), Size(412, 915)]) {
    for (final scale in const [1.0, 1.3]) {
      for (final MapEntry(key: name, value: open) in _views.entries) {
        testWidgets('AC-4.7 $name $size × $scale taşmadan açılır', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await open(tester, size, scale);
          expect(tester.takeException(), isNull);

          for (final button in [
            ...tester.widgetList(find.byType(FilledButton)),
            ...tester.widgetList(find.byType(OutlinedButton)),
            ...tester.widgetList(find.byType(TextButton)),
          ]) {
            final rect = tester.getRect(find.byWidget(button));
            expect(rect.height, greaterThanOrEqualTo(47.99), reason: '$button');
          }
          for (final type in [
            TextFormField,
            EventHeroCard,
            EventCard,
            ArchiveRow,
            InitialsButton,
            LockedDateBox,
          ]) {
            for (final element in find.byType(type).evaluate()) {
              expect(
                tester.getSize(find.byWidget(element.widget)).height,
                greaterThanOrEqualTo(47.99),
                reason: '$type',
              );
            }
          }
          for (final field in tester.widgetList<AccountField>(
            find.byType(AccountField),
          )) {
            expect(
              find.bySemanticsLabel(RegExp('^${RegExp.escape(field.label)}')),
              findsWidgets,
              reason: field.label,
            );
          }
          if (find.byType(InitialsButton).evaluate().isNotEmpty) {
            expect(find.bySemanticsLabel('Profil'), findsOneWidget);
          }
          // Baş harfler, kapaklar ve kemerli çizim anlamsal ağaçta yer almaz.
          expect(find.bySemanticsLabel(RegExp(r'^(AY|SK)$')), findsNothing);
          for (final art in [
            ...find.byType(CoverImage).evaluate(),
            ...find.byType(EmptyArch).evaluate(),
          ]) {
            expect(
              find.descendant(
                of: find.byWidget(art.widget),
                matching: find.byType(ExcludeSemantics),
                matchRoot: true,
              ),
              findsWidgets,
            );
          }
          expect(find.byType(SnackBar), findsNothing);
          semantics.dispose();
        });
      }
    }
  }
}
