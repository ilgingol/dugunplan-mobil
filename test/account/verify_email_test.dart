import 'package:dugunplan/features/account/domain/auth_repository.dart';
import 'package:dugunplan/features/account/presentation/verify_email_screen.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<FakeAuthRepository> openVerify(WidgetTester tester) async {
  final auth = FakeAuthRepository(authUser(verified: false));
  await pumpApp(tester, auth: auth);
  expect(find.byType(VerifyEmailScreen), findsOneWidget);
  return auth;
}

void main() {
  testWidgets('AC-3.10 metinler ve düğmeler', (tester) async {
    await openVerify(tester);
    expect(find.widgetWithText(AppBar, 'E-postanı doğrula'), findsOneWidget);
    expect(
      find.text(
        'ayse@ornek.com adresine bir doğrulama bağlantısı gönderdik. '
        'Bağlantıyı açtıktan sonra Doğruladım düğmesine dokun.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Gelen kutunda yoksa istenmeyen e-posta klasörüne bak.'),
      findsOneWidget,
    );
    expect(find.text('Doğruladım'), findsOneWidget);
    expect(find.text('Bağlantıyı tekrar gönder'), findsOneWidget);
    expect(find.text('Çıkış yap'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('AC-3.10 Doğruladım jetonu tazeler; doğrulanmamışsa not', (
    tester,
  ) async {
    final auth = await openVerify(tester);
    await tester.tap(find.text('Doğruladım'));
    await tester.pumpAndSettle();
    expect(auth.count('reloadUser'), 1);
    expect(
      textIn<InfoNote>('E-posta adresin henüz doğrulanmadı.'),
      findsOneWidget,
    );

    auth.verifyOnReload = true;
    await tester.tap(find.text('Doğruladım'));
    await tester.pumpAndSettle();
    expect(auth.count('reloadUser'), 2);
    expect(find.byType(VerifyEmailScreen), findsNothing);
  });

  testWidgets('AC-3.10 ön plana dönüşte sessiz denetim not göstermez', (
    tester,
  ) async {
    final auth = await openVerify(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(auth.count('reloadUser'), 1);
    expect(find.text('E-posta adresin henüz doğrulanmadı.'), findsNothing);
    expect(find.byType(ErrorBox), findsNothing);
  });

  testWidgets(
    'AC-3.10 tekrar gönderme sayacı (60)tan başlar, 60 sn sonra açılır',
    (tester) async {
      final auth = await openVerify(tester);
      await tester.tap(find.text('Bağlantıyı tekrar gönder'));
      await tester.pump();
      await tester.pump();
      expect(auth.count('sendEmailVerification'), 1);
      expect(
        textIn<InfoNote>('Doğrulama bağlantısı gönderildi.'),
        findsOneWidget,
      );
      expect(find.text('Tekrar gönder (60)'), findsOneWidget);
      await tester.tap(find.text('Tekrar gönder (60)'), warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Tekrar gönder (59)'), findsOneWidget);
      await tester.pump(const Duration(seconds: 58));
      expect(find.text('Tekrar gönder (1)'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Bağlantıyı tekrar gönder'), findsOneWidget);
      expect(auth.count('sendEmailVerification'), 1);
    },
  );

  testWidgets('AC-3.10 gönderme hatası hata kutusunda', (tester) async {
    final auth = await openVerify(tester);
    auth.errors['sendEmailVerification'] = const AuthException(
      AuthFailure.tooManyRequests,
    );
    await tester.tap(find.text('Bağlantıyı tekrar gönder'));
    await tester.pumpAndSettle();
    expect(
      textIn<ErrorBox>('Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.'),
      findsOneWidget,
    );
    expect(find.text('Bağlantıyı tekrar gönder'), findsOneWidget);
  });

  testWidgets('AC-3.10 çıkış', (tester) async {
    final auth = await openVerify(tester);
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(auth.count('signOut'), 1);
    expect(find.text('Hesabına giriş yap'), findsOneWidget);
  });
}
