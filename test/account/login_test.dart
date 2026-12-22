import 'dart:async';

import 'package:dugunplan/features/account/domain/auth_repository.dart';
import 'package:dugunplan/features/account/presentation/login_screen.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<void> fill(WidgetTester tester, String email, String password) async {
  await tester.enterText(field('E-posta'), email);
  await tester.enterText(field('Şifre'), password);
  await tester.pump();
}

void main() {
  testWidgets('AC-3.8 öğeler sırasıyla görünür', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    final order = [
      'DüğünPlan',
      'Hesabına giriş yap',
      'E-posta',
      'Şifre',
      'Şifremi unuttum',
      'Giriş yap',
      'Hesabın yok mu?',
    ];
    final tops = [for (final t in order) tester.getTopLeft(find.text(t)).dy];
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i], greaterThan(tops[i - 1]), reason: order[i]);
    }
    // Aynı satırda veya dar ekranda hemen altında (P-3.8).
    final signUp = tester.getRect(find.text('Hesap oluştur'));
    final prompt = tester.getRect(find.text('Hesabın yok mu?'));
    expect(signUp.top, greaterThanOrEqualTo(prompt.top - 20));
    expect(signUp.top, lessThan(prompt.bottom + 48));
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets(
    'AC-3.6 alan hataları ilk gönderimde çıkar, sonra canlı denetlenir',
    (tester) async {
      final auth = FakeAuthRepository();
      await pumpApp(tester, auth: auth);
      expect(find.text('E-posta adresini yaz.'), findsNothing);
      await tester.tap(find.text('Giriş yap'));
      await tester.pump();
      expect(find.text('E-posta adresini yaz.'), findsOneWidget);
      expect(find.text('Şifreni yaz.'), findsOneWidget);
      expect(auth.calls, isEmpty);
      await tester.enterText(field('E-posta'), 'ayse@ornek.com');
      await tester.pump();
      expect(find.text('E-posta adresini yaz.'), findsNothing);
      expect(find.text('Şifreni yaz.'), findsOneWidget);
    },
  );

  const texts = {
    AuthFailure.invalidCredentials: 'E-posta veya şifre hatalı.',
    AuthFailure.tooManyRequests:
        'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
    AuthFailure.network:
        'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
    AuthFailure.userDisabled: 'Bu hesapla giriş yapılamıyor.',
    AuthFailure.operationNotAllowed: 'E-posta ile giriş şu anda kapalı.',
    AuthFailure.unknown: 'Bir sorun oluştu. Tekrar dene.',
  };
  for (final MapEntry(key: failure, value: text) in texts.entries) {
    testWidgets('AC-3.8 ${failure.name} hata kutusunda görünür', (
      tester,
    ) async {
      final auth = FakeAuthRepository()
        ..errors['signIn'] = AuthException(failure);
      await pumpApp(tester, auth: auth);
      await fill(tester, 'ayse@ornek.com', 'gizli1234');
      await tester.tap(find.text('Giriş yap'));
      await tester.pumpAndSettle();
      expect(textIn<ErrorBox>(text), findsOneWidget);
      expect(fieldText(tester, 'E-posta'), 'ayse@ornek.com');
      expect(
        fieldText(tester, 'Şifre'),
        failure == AuthFailure.invalidCredentials ? '' : 'gizli1234',
      );
      expect(find.text('Şifreni yaz.'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('AC-3.6 işlem sürerken düğmeler kapalı, çift dokunuş tek istek', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    final gate = Completer<void>();
    auth.gates['signIn'] = gate;
    await pumpApp(tester, auth: auth);
    await fill(tester, 'ayse@ornek.com', 'gizli1234');
    await tester.tap(find.text('Giriş yap'));
    await tester.pump();
    expect(find.text('Giriş yapılıyor'), findsOneWidget);
    await tester.tap(find.text('Giriş yapılıyor'), warnIfMissed: false);
    await tester.pump();
    expect(auth.count('signIn'), 1);
    for (final label in ['Şifremi unuttum', 'Hesap oluştur']) {
      expect(
        tester
            .widget<TextButton>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(TextButton),
              ),
            )
            .onPressed,
        isNull,
        reason: label,
      );
    }
    gate.complete();
    await tester.pumpAndSettle();
    expect(auth.args['signIn'], ['ayse@ornek.com', 'gizli1234']);
  });

  group('AC-3.8 şifre yenileme kutusu', () {
    Future<FakeAuthRepository> open(
      WidgetTester tester, [
      AuthFailure? failure,
    ]) async {
      final auth = FakeAuthRepository();
      if (failure != null) {
        auth.errors['sendPasswordReset'] = AuthException(failure);
      }
      await pumpApp(tester, auth: auth);
      await tester.enterText(field('E-posta'), 'ayse@ornek.com');
      await tester.tap(find.text('Şifremi unuttum'));
      await tester.pumpAndSettle();
      expect(find.text('Şifreni yenile'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('ayse@ornek.com'),
        ),
        findsOneWidget,
      );
      return auth;
    }

    for (final failure in [
      null,
      AuthFailure.invalidCredentials,
      AuthFailure.unknown,
    ]) {
      testWidgets('sonuç ${failure?.name ?? 'başarılı'} → ortak metin', (
        tester,
      ) async {
        final auth = await open(tester, failure);
        await tester.tap(find.text('Bağlantı gönder'));
        await tester.pumpAndSettle();
        expect(auth.count('sendPasswordReset'), 1);
        expect(
          find.text(
            'Bu adres kayıtlıysa şifre yenileme bağlantısı gönderildi.',
          ),
          findsOneWidget,
        );
        expect(find.text('Tamam'), findsOneWidget);
        expect(find.text('Bağlantı gönder'), findsNothing);
        await tester.tap(find.text('Tamam'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      });
    }

    for (final failure in [AuthFailure.network, AuthFailure.tooManyRequests]) {
      testWidgets('${failure.name} kutu içinde hata', (tester) async {
        await open(tester, failure);
        await tester.tap(find.text('Bağlantı gönder'));
        await tester.pumpAndSettle();
        expect(textIn<ErrorBox>(texts[failure]!), findsOneWidget);
        expect(find.text('Bağlantı gönder'), findsOneWidget);
        expect(find.text('Vazgeç'), findsOneWidget);
      });
    }

    testWidgets('geçersiz biçimde istek gönderilmez', (tester) async {
      final auth = await open(tester);
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        'ayse',
      );
      await tester.tap(find.text('Bağlantı gönder'));
      await tester.pumpAndSettle();
      expect(find.text('Geçerli bir e-posta adresi yaz.'), findsOneWidget);
      expect(auth.count('sendPasswordReset'), 0);
    });
  });

  testWidgets('AC-3.8 giriş başarılıysa ekran kendisi yönlendirmez', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth: auth);
    await fill(tester, 'ayse@ornek.com', 'gizli1234');
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    auth.emit(authUser(verified: false));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
  });
}
