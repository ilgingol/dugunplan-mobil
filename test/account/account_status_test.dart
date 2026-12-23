import 'dart:async';

import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/domain/profile_repository.dart';
import 'package:dugunplan/features/account/presentation/account_status_view.dart';
import 'package:dugunplan/features/account/presentation/profile_screen.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<FakeProfileRepository> openWith(
  WidgetTester tester,
  ProfileSnapshot? initial,
) async {
  final profiles = FakeProfileRepository()..initial = initial;
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: profiles,
  );
  return profiles;
}

void main() {
  testWidgets('AC-3.11 etkin olmayan hesap yalnız açıklama ve çıkış görür', (
    tester,
  ) async {
    await openWith(tester, snap(appUser(active: false)));
    expect(find.byType(AccountStatusView), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Hesap etkin değil'), findsOneWidget);
    expect(
      find.text('Hesabın şu anda etkin değil. Yöneticiyle iletişime geç.'),
      findsOneWidget,
    );
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('AC-3.11 hesap pasif yapılınca görünüm kendiliğinden değişir', (
    tester,
  ) async {
    final profiles = await openWith(
      tester,
      snap(appUser(role: UserRole.vendor)),
    );
    expect(find.byType(ProfileScreen), findsOneWidget);
    profiles.emit(snap(appUser(active: false)));
    await tester.pumpAndSettle();
    expect(find.text('Hesap etkin değil'), findsOneWidget);
  });

  testWidgets('AC-3.11 profil hatası ve Tekrar dene', (tester) async {
    final profiles = await openWith(tester, null);
    profiles.fail(const ProfileException(ProfileFailure.network));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Profil okunamadı'), findsOneWidget);
    expect(
      find.text(
        'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(profiles.watched, ['u1', 'u1']);
    expect(find.text('DüğünPlan'), findsOneWidget, reason: 'profileLoading');
    profiles.emit(snap(appUser(role: UserRole.vendor)));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  group('AC-3.9 profil tamamlama', () {
    testWidgets('form, ad dolu gelir ve belge oluşturulur', (tester) async {
      final profiles = await openWith(tester, snap(null));
      expect(find.widgetWithText(AppBar, 'Profilini tamamla'), findsOneWidget);
      expect(
        find.text('Hesabını kullanmak için profilini tamamla.'),
        findsOneWidget,
      );
      expect(fieldText(tester, 'Ad'), 'Ayşe Yılmaz');
      expect(find.text('E-posta'), findsNothing);
      await tester.tap(find.text('Tedarikçi olmak istiyorum'));
      await tester.pump();
      await tester.ensureVisible(find.text('Profili oluştur'));
      await tester.tap(find.text('Profili oluştur'));
      await tester.pumpAndSettle();
      final created = profiles.created.single;
      expect(created.id, 'u1');
      expect(created.role, UserRole.couple);
      expect(created.active, isTrue);
      expect(created.requestedRole, RequestedRole.vendor);
    });

    testWidgets('hata kutusu', (tester) async {
      final profiles = await openWith(tester, snap(null));
      profiles.errors['create'] = const ProfileException(
        ProfileFailure.permissionDenied,
      );
      await tester.ensureVisible(find.text('Profili oluştur'));
      await tester.tap(find.text('Profili oluştur'));
      await tester.pumpAndSettle();
      expect(textIn<ErrorBox>('Bu işlem için yetkin yok.'), findsOneWidget);
    });

    testWidgets('10 saniyede onay yoksa not ve düğme yeniden kullanılır', (
      tester,
    ) async {
      final profiles = await openWith(tester, snap(null));
      profiles.gates['create'] = Completer<void>();
      await tester.ensureVisible(find.text('Profili oluştur'));
      await tester.tap(find.text('Profili oluştur'));
      await tester.pump();
      expect(find.text('Oluşturuluyor'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      expect(
        textIn<InfoNote>(
          'Değişiklik henüz sunucuya ulaşmadı. İnternet gelince gönderilecek.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Profili oluştur'),
            )
            .onPressed,
        isNotNull,
      );
    });
  });
}
