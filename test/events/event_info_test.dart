import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/events/domain/wedding_event.dart';
import 'package:dugunplan/features/events/presentation/event_info_view.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import 'fakes.dart';

Future<void> openInfo(
  WidgetTester tester,
  WeddingEvent event, {
  UserRole role = UserRole.organizer,
}) async {
  final events = FakeEventRepository(
    owned: role == UserRole.couple ? listOf([event]) : null,
    assigned: role == UserRole.organizer ? listOf([event]) : null,
    docs: {event.id: docOf(event)},
  );
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(appUser(role: role)),
    events: events,
  );
  if (event.archived) {
    await tester.tap(find.byType(ArchiveRow));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(event.title));
  await tester.pumpAndSettle();
  expect(find.byType(EventInfoView), findsOneWidget);
}

void main() {
  testWidgets('AC-4.11 organizatör görünümü: öğeler sırasıyla', (tester) async {
    await openInfo(tester, wedding(owner: 'c1', organizer: selin));
    expect(find.widgetWithText(AppBar, 'Düğün bilgileri'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    final banner = tester.widget<BannerCard>(find.byType(BannerCard));
    expect(banner.dateLine, isNull);
    expect(banner.label, isNull);
    expect(banner.days, 153);
    expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);
    expect(find.byIcon(Icons.place_outlined), findsOneWidget);
    final order = [
      find.byType(BannerCard),
      find.text('Tarih'),
      find.text('12 Haziran 2027, Cumartesi'),
      find.text('Şehir'),
      find.text('İzmir'),
      find.byType(InfoNote),
    ];
    final tops = [for (final f in order) tester.getTopLeft(f).dy];
    expect([...tops]..sort(), tops);
    expect(
      find.text(
        'Düğün bilgilerini yalnız çift değiştirebilir. Planlama ekranları sonraki aşamalarda eklenecek.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Organizatör:'), findsNothing);
  });

  testWidgets('AC-4.11 düzenleme, organizatör veya arşiv düğmesi yok', (
    tester,
  ) async {
    await openInfo(tester, wedding(owner: 'c1'));
    final info = find.byType(EventInfoView);
    for (final type in [
      FilledButton,
      OutlinedButton,
      TextButton,
      TextFormField,
    ]) {
      expect(
        find.descendant(of: info, matching: find.byType(type)),
        findsNothing,
        reason: '$type',
      );
    }
    expect(find.text('Kaydet'), findsNothing);
    expect(find.text('Düğünü arşivle'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('AC-4.11 arşivli düğünde arşiv notu (çift)', (tester) async {
    await openInfo(tester, wedding(archived: true), role: UserRole.couple);
    expect(
      find.text('Bu düğün arşivlendi. Bilgileri değiştirilemez.'),
      findsOneWidget,
    );
    expect(find.textContaining('yalnız çift'), findsNothing);
    expect(find.text('Kaydet'), findsNothing);
  });
}
