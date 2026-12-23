import 'package:dugunplan/app/coast.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/domain/profile_repository.dart';
import 'package:dugunplan/features/account/presentation/login_screen.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/account/presentation/widgets/role_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

typedef _View = Future<void> Function(
  WidgetTester tester,
  Size size,
  double scale,
);

Future<void> _open(
  WidgetTester tester,
  Size size,
  double scale, {
  required FakeAuthRepository auth,
  FakeProfileRepository? profiles,
}) => pumpApp(
  tester,
  auth: auth,
  profiles: profiles,
  size: size,
  textScale: scale,
);

final Map<String, _View> _views = {
  'S01': (t, s, x) => _open(t, s, x, auth: FakeAuthRepository()),
  'S02': (t, s, x) async {
    await _open(t, s, x, auth: FakeAuthRepository());
    await t.tap(find.text('Hesap oluştur'));
    await t.pumpAndSettle();
  },
  'S01 şifre yenileme kutusu': (t, s, x) async {
    await _open(t, s, x, auth: FakeAuthRepository());
    await t.tap(find.text('Şifremi unuttum'));
    await t.pumpAndSettle();
  },
  'S03': (t, s, x) =>
      _open(t, s, x, auth: FakeAuthRepository(authUser(verified: false))),
  'S04': (t, s, x) => _open(
    t,
    s,
    x,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()
      ..initial = snap(appUser(role: UserRole.vendor)),
  ),
  'Hesap etkin değil': (t, s, x) => _open(
    t,
    s,
    x,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(appUser(active: false)),
  ),
  'Profilini tamamla': (t, s, x) => _open(
    t,
    s,
    x,
    auth: FakeAuthRepository(authUser()),
    profiles: FakeProfileRepository()..initial = snap(null),
  ),
  'Profil okunamadı': (t, s, x) async {
    final profiles = FakeProfileRepository();
    await _open(
      t,
      s,
      x,
      auth: FakeAuthRepository(authUser()),
      profiles: profiles,
    );
    profiles.fail(const ProfileException(ProfileFailure.network));
    await t.pumpAndSettle();
  },
};

void main() {
  for (final size in const [Size(360, 800), Size(412, 915)]) {
    for (final scale in const [1.0, 1.3]) {
      for (final MapEntry(key: name, value: open) in _views.entries) {
        testWidgets('AC-3.7 $name $size × $scale taşmadan açılır', (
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
          for (final element in find.byType(TextFormField).evaluate()) {
            expect(
              tester.getSize(find.byWidget(element.widget)).height,
              greaterThanOrEqualTo(47.99),
            );
          }
          for (final field in tester.widgetList<AccountField>(
            find.byType(AccountField),
          )) {
            expect(
              find.bySemanticsLabel(RegExp('^${RegExp.escape(field.label)}')),
              findsWidgets,
              reason: field.label,
            );
            if (field.password) {
              expect(find.byTooltip('Şifreyi göster'), findsWidgets);
            }
          }
          final roleRows = find.descendant(
            of: find.byType(RoleOptions),
            matching: find.byType(InkWell),
          );
          for (final row in roleRows.evaluate()) {
            expect(
              tester.getSize(find.byWidget(row.widget)).height,
              greaterThanOrEqualTo(47.99),
            );
          }
          // Süs simgeleri ve çizim anlamsal ağaçta yer almaz.
          expect(find.bySemanticsLabel('AY'), findsNothing);
          expect(
            find.bySemanticsLabel(RegExp('mail|lock|person')),
            findsNothing,
          );
          if (name == 'S01') {
            final art = tester.getRect(
              find.descendant(
                of: find.byType(LoginScreen),
                matching: find.byWidgetPredicate(
                  (w) => w is CustomPaint && w.painter is Coast,
                ),
              ),
            );
            expect(
              art.width,
              closeTo((size.height * .18).clamp(110, 170), .01),
            );
            expect(art.left, greaterThanOrEqualTo(0));
            expect(art.right, lessThanOrEqualTo(size.width));
          }
          semantics.dispose();
        });
      }
    }
  }
}
