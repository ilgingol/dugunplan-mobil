import 'dart:async';

import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/domain/auth_repository.dart';
import 'package:dugunplan/features/account/domain/profile_repository.dart';
import 'package:dugunplan/features/account/presentation/register_screen.dart';
import 'package:dugunplan/features/account/presentation/verify_email_screen.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<(FakeAuthRepository, FakeProfileRepository)> openRegister(
  WidgetTester tester,
) async {
  final auth = FakeAuthRepository();
  final profiles = FakeProfileRepository();
  await pumpApp(tester, auth: auth, profiles: profiles);
  await tester.tap(find.text('Hesap oluştur'));
  await tester.pumpAndSettle();
  expect(find.byType(RegisterScreen), findsOneWidget);
  return (auth, profiles);
}

Future<void> fillForm(
  WidgetTester tester, {
  String name = 'Ayşe Yılmaz',
  String email = 'ayse@ornek.com',
  String password = 'abcdefg1',
  String? repeat,
}) async {
  await tester.enterText(field('Ad'), name);
  await tester.enterText(field('E-posta'), email);
  await tester.enterText(field('Şifre'), password);
  await tester.enterText(field('Şifre tekrarı'), repeat ?? password);
  await tester.pump();
}

Future<void> submit(WidgetTester tester) async {
  await tester.ensureVisible(
    find.widgetWithText(FilledButton, 'Hesap oluştur'),
  );
  await tester.tap(find.widgetWithText(FilledButton, 'Hesap oluştur'));
}

void main() {
  testWidgets('AC-3.9 öğeler ve şifre yardım metni', (tester) async {
    await openRegister(tester);
    expect(find.widgetWithText(AppBar, 'Hesap oluştur'), findsOneWidget);
    final order = [
      'Ad',
      'E-posta',
      'Şifre',
      'En az 8 karakter, bir harf ve bir rakam',
      'Şifre tekrarı',
      'Rol talebi',
      'Yalnız çift olarak kullanacağım',
      'Organizatör olmak istiyorum',
      'Tedarikçi olmak istiyorum',
      'Hesabın çift olarak açılır. Rol talebi yönetici onaylayana kadar ek yetki vermez.',
    ];
    final tops = [for (final t in order) tester.getTopLeft(find.text(t)).dy];
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i], greaterThan(tops[i - 1]), reason: order[i]);
    }
    final button = find.widgetWithText(FilledButton, 'Hesap oluştur');
    await tester.ensureVisible(button);
    expect(
      tester.getTopLeft(button).dy,
      greaterThan(tester.getTopLeft(find.text(order.last)).dy),
    );
  });

  testWidgets('AC-3.9 kayıt sırası uygulanır, işlem bitene kadar S02 açık', (
    tester,
  ) async {
    final (auth, profiles) = await openRegister(tester);
    final gate = Completer<void>();
    profiles.gates['create'] = gate;
    await fillForm(tester);
    await tester.tap(find.text('Organizatör olmak istiyorum'));
    await tester.pump();
    await submit(tester);
    await tester.pump();
    await tester.pump();
    expect(auth.args['register'], [
      'ayse@ornek.com',
      'abcdefg1',
      'Ayşe Yılmaz',
    ]);
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Hesap oluşturuluyor'), findsOneWidget);
    expect(auth.count('sendEmailVerification'), 0);
    gate.complete();
    await tester.pumpAndSettle();
    final created = profiles.created.single;
    expect(created.role, UserRole.couple);
    expect(created.active, isTrue);
    expect(created.requestedRole, RequestedRole.organizer);
    expect(created.displayName, 'Ayşe Yılmaz');
    expect(auth.count('sendEmailVerification'), 1);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    // Kayıtta gönderilen e-postayla sayaç başlamıştır; tam 60'tan başlaması
    // verify_email_test'te ayrıca denetlenir.
    expect(
      find.textContaining(RegExp(r'^Tekrar gönder \((60|59)\)$')),
      findsOneWidget,
    );
  });

  testWidgets('AC-3.9 "Yalnız çift" talep yazmaz', (tester) async {
    final (_, profiles) = await openRegister(tester);
    await fillForm(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(profiles.created.single.requestedRole, isNull);
  });

  testWidgets('AC-3.9 profil yazılamazsa da S03e geçilir', (tester) async {
    final (auth, profiles) = await openRegister(tester);
    profiles.errors['create'] = const ProfileException(ProfileFailure.network);
    await fillForm(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(auth.count('sendEmailVerification'), 1);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
  });

  testWidgets('AC-3.9 invalidEmail ve weakPassword alan altında görünür', (
    tester,
  ) async {
    final (auth, _) = await openRegister(tester);
    auth.errors['register'] = const AuthException(AuthFailure.invalidEmail);
    await fillForm(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('Geçerli bir e-posta adresi yaz.'), findsOneWidget);
    expect(find.byType(ErrorBox), findsNothing);

    auth.errors['register'] = const AuthException(AuthFailure.weakPassword);
    await tester.enterText(field('E-posta'), 'ayse@ornek.com');
    await submit(tester);
    await tester.pumpAndSettle();
    expect(
      find.text('Şifre en az 8 karakter olmalı, harf ve rakam içermeli.'),
      findsOneWidget,
    );
    expect(find.byType(ErrorBox), findsNothing);
    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('AC-3.9 emailInUse ve diğerleri hata kutusunda', (tester) async {
    final (auth, _) = await openRegister(tester);
    auth.errors['register'] = const AuthException(AuthFailure.emailInUse);
    await fillForm(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(
      textIn<ErrorBox>(
        'Bu e-posta adresiyle zaten bir hesap var. Giriş yapmayı dene.',
      ),
      findsOneWidget,
    );
    auth.errors['register'] = const AuthException(AuthFailure.network);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(
      textIn<ErrorBox>(
        'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
      ),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('AC-3.6 şifre tekrarı ve alan kuralları', (tester) async {
    final (auth, _) = await openRegister(tester);
    await fillForm(tester, name: 'A', password: 'abc', repeat: 'abd');
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('Ad 2 ile 60 karakter arasında olmalı.'), findsOneWidget);
    expect(
      find.text('Şifre en az 8 karakter olmalı, harf ve rakam içermeli.'),
      findsOneWidget,
    );
    expect(find.text('Şifreler aynı değil.'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('AC-3.6 klavyenin "sonraki" eylemi alanları sırayla dolaşır', (
    tester,
  ) async {
    await openRegister(tester);
    bool focused(String label) => tester
        .widget<EditableText>(
          find.descendant(
            of: field(label),
            matching: find.byType(EditableText),
          ),
        )
        .focusNode
        .hasFocus;
    await tester.showKeyboard(field('Ad'));
    for (final next in ['E-posta', 'Şifre', 'Şifre tekrarı']) {
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(focused(next), isTrue, reason: next);
    }
  });
}
