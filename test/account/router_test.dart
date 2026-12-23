import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/app/session.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/presentation/account_status_view.dart';
import 'package:dugunplan/features/account/presentation/login_screen.dart';
import 'package:dugunplan/features/account/presentation/profile_screen.dart';
import 'package:dugunplan/features/account/presentation/register_screen.dart';
import 'package:dugunplan/features/account/presentation/verify_email_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fakes.dart';

const _paths = [
  Paths.opening,
  Paths.login,
  Paths.register,
  Paths.verify,
  Paths.status,
  Paths.profile,
];

void main() {
  group('AC-3.5 yönlendirme tablosu', () {
    final table = <(SessionStatus, bool), (Set<String>, String)>{
      (SessionStatus.starting, false): ({Paths.opening}, Paths.opening),
      (SessionStatus.profileLoading, false): ({Paths.opening}, Paths.opening),
      (SessionStatus.firebaseFailed, false): ({Paths.opening}, Paths.opening),
      (SessionStatus.signedOut, false): (
        {Paths.login, Paths.register},
        Paths.login,
      ),
      (SessionStatus.unverified, true): ({Paths.register}, Paths.register),
      (SessionStatus.unverified, false): ({Paths.verify}, Paths.verify),
      (SessionStatus.profileMissing, false): ({Paths.status}, Paths.status),
      (SessionStatus.inactive, false): ({Paths.status}, Paths.status),
      (SessionStatus.profileError, false): ({Paths.status}, Paths.status),
      (SessionStatus.active, false): ({Paths.profile}, Paths.profile),
    };
    for (final MapEntry(key: (status, registering), value: (allowed, target))
        in table.entries) {
      test('${status.name}${registering ? ' (kayıt sürüyor)' : ''}', () {
        for (final path in [..._paths, '/yok']) {
          expect(
            redirectFor(status, registering: registering, location: path),
            allowed.contains(path) ? isNull : target,
            reason: path,
          );
        }
      });
    }
  });

  testWidgets('AC-3.5 oturumsuzken /profil → /giris, bilinmeyen yol da', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    expect(find.byType(LoginScreen), findsOneWidget);
    final router = GoRouter.of(tester.element(find.byType(LoginScreen)));
    router.go(Paths.profile);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    router.go('/olmayan-yol');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('AC-3.5 S02 geri tuşuyla S01e döner', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(RegisterScreen), findsNothing);
  });

  testWidgets(
    'AC-3.5 girişten ve çıkıştan sonra geri tuşu önceki sayfaya dönmez',
    (tester) async {
      final auth = FakeAuthRepository();
      final profiles = FakeProfileRepository()
        ..initial = snap(appUser(role: UserRole.vendor));
      await pumpApp(tester, auth: auth, profiles: profiles);
      auth.emit(authUser());
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      final router = GoRouter.of(tester.element(find.byType(ProfileScreen)));
      expect(router.canPop(), isFalse);

      await tester.tap(find.text('Çıkış yap'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        GoRouter.of(tester.element(find.byType(LoginScreen))).canPop(),
        isFalse,
      );
    },
  );

  testWidgets('AC-3.5 durum kaynaklı geçişler geçişsizdir', (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth: auth);
    auth.emit(authUser(verified: false));
    await tester.pump();
    await tester.pump();
    // Geçişsiz sayfada yeni ekran tek karede tamamen görünür.
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    await tester.pumpAndSettle();
    auth.emit(authUser());
    await tester.pump();
    await tester.pump();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(find.byType(AccountStatusView), findsNothing);
    expect(
      find.text('DüğünPlan'),
      findsOneWidget,
      reason: 'profileLoading → /',
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
