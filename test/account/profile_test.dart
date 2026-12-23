import 'dart:async';

import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/domain/profile_repository.dart';
import 'package:dugunplan/features/account/presentation/profile_screen.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/events/presentation/widgets/event_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<FakeProfileRepository> openProfile(
  WidgetTester tester, {
  AppUser? profile,
}) async {
  final profiles = FakeProfileRepository()
    ..initial = snap(profile ?? appUser());
  await pumpApp(
    tester,
    auth: FakeAuthRepository(authUser()),
    profiles: profiles,
  );
  // P-4.12: çift S05'ten, organizatör S21'den baş harf düğmesiyle S04'ü açar.
  final role = (profile ?? appUser()).role;
  if (role == UserRole.couple || role == UserRole.organizer) {
    await tester.tap(find.byType(InitialsButton));
    await tester.pumpAndSettle();
  }
  expect(find.byType(ProfileScreen), findsOneWidget);
  return profiles;
}

FilledButton saveButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.ancestor(
    of: find.textContaining(RegExp('Kaydet|Kaydediliyor')),
    matching: find.byType(FilledButton),
  ),
);

void main() {
  testWidgets('AC-3.11 öğeler sırasıyla görünür', (tester) async {
    await openProfile(
      tester,
      profile: appUser(requested: RequestedRole.organizer),
    );
    expect(find.widgetWithText(AppBar, 'Profil'), findsOneWidget);
    final order = [
      'AY',
      'Ayşe Yılmaz',
      'Çift',
      'Ad',
      'Kaydet',
      'E-posta',
      'ayse@ornek.com',
      'Organizatör rolü talebin yönetici incelemesini bekliyor. Onaylanana kadar çift olarak devam edersin.',
      'Çıkış yap',
    ];
    final tops = [
      for (final t in order) tester.getTopLeft(find.text(t).first).dy,
    ];
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i], greaterThan(tops[i - 1]), reason: order[i]);
    }
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Rol: Çift'), findsOneWidget);
    expect(find.bySemanticsLabel('AY'), findsNothing);
    handle.dispose();
  });

  testWidgets('AC-3.11 rol etiketleri ve talep notu', (tester) async {
    await openProfile(
      tester,
      profile: appUser(
        role: UserRole.organizer,
        requested: RequestedRole.vendor,
      ),
    );
    expect(find.text('Organizatör'), findsOneWidget);
    expect(
      find.text('Tedarikçi rolü talebin yönetici incelemesini bekliyor.'),
      findsOneWidget,
    );
  });

  testWidgets('AC-3.11 Kaydet yalnız ad değişince ve geçerliyse etkin', (
    tester,
  ) async {
    await openProfile(tester);
    expect(saveButton(tester).onPressed, isNull);
    await tester.enterText(field('Ad'), ' Ayşe Yılmaz ');
    await tester.pump();
    expect(saveButton(tester).onPressed, isNull, reason: 'kırpılmış ad aynı');
    await tester.enterText(field('Ad'), 'A');
    await tester.pump();
    expect(saveButton(tester).onPressed, isNull);
    await tester.enterText(field('Ad'), 'Ayşe Kaya');
    await tester.pump();
    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets(
    'AC-3.11 onay gelince "Adın güncellendi.", çift dokunuş tek istek',
    (tester) async {
      final profiles = await openProfile(tester);
      final gate = Completer<void>();
      profiles.gates['updateDisplayName'] = gate;
      await tester.enterText(field('Ad'), 'Ayşe Kaya');
      await tester.pump();
      await tester.tap(find.text('Kaydet'));
      await tester.pump();
      expect(find.text('Kaydediliyor'), findsOneWidget);
      await tester.tap(find.text('Kaydediliyor'), warnIfMissed: false);
      await tester.pump();
      expect(profiles.updates, [('u1', 'Ayşe Kaya')]);
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Çıkış yap'),
            )
            .onPressed,
        isNull,
      );
      gate.complete();
      await tester.pumpAndSettle();
      expect(textIn<InfoNote>('Adın güncellendi.'), findsOneWidget);
    },
  );

  testWidgets('AC-3.11 10 saniyede onay yoksa not; geç onayda güncellenir', (
    tester,
  ) async {
    final profiles = await openProfile(tester);
    final gate = Completer<void>();
    profiles.gates['updateDisplayName'] = gate;
    await tester.enterText(field('Ad'), 'Ayşe Kaya');
    await tester.pump();
    await tester.tap(find.text('Kaydet'));
    await tester.pump(const Duration(seconds: 9));
    expect(find.text('Kaydediliyor'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Kaydediliyor'), findsNothing);
    expect(
      textIn<InfoNote>(
        'Değişiklik henüz sunucuya ulaşmadı. İnternet gelince gönderilecek.',
      ),
      findsOneWidget,
    );
    gate.complete();
    await tester.pumpAndSettle();
    expect(textIn<InfoNote>('Adın güncellendi.'), findsOneWidget);
  });

  testWidgets('AC-3.11 bekleme etiketi; başlık kesinleşmiş adı gösterir', (
    tester,
  ) async {
    final profiles = await openProfile(tester);
    profiles.emit(snap(appUser(name: 'Yeni Ad'), pending: true));
    await tester.pumpAndSettle();
    expect(find.text('Sunucuya gönderilmeyi bekliyor'), findsOneWidget);
    expect(find.text('Yeni Ad'), findsNothing);
    expect(find.text('AY'), findsOneWidget);
    profiles.emit(snap(appUser(name: 'Yeni Ad')));
    await tester.pumpAndSettle();
    expect(find.text('Sunucuya gönderilmeyi bekliyor'), findsNothing);
    expect(find.text('Yeni Ad'), findsOneWidget);
    expect(find.text('YA'), findsOneWidget);
  });

  testWidgets('AC-3.11 kullanıcı yazdıktan sonra akış alanı ezmez', (
    tester,
  ) async {
    final profiles = await openProfile(tester);
    await tester.enterText(field('Ad'), 'Benim yazdığım');
    profiles.emit(snap(appUser(name: 'Sunucudan')));
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'Ad'), 'Benim yazdığım');
  });

  for (final (failure, text) in [
    (
      ProfileFailure.network,
      'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.',
    ),
    (ProfileFailure.permissionDenied, 'Bu işlem için yetkin yok.'),
    (ProfileFailure.unknown, 'Bir sorun oluştu. Tekrar dene.'),
  ]) {
    testWidgets('AC-3.11 ${failure.name} hata kutusunda', (tester) async {
      final profiles = await openProfile(tester);
      profiles.errors['updateDisplayName'] = ProfileException(failure);
      await tester.enterText(field('Ad'), 'Ayşe Kaya');
      await tester.pump();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(textIn<ErrorBox>(text), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('AC-3.11 çıkışta S01 açılır', (tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabına giriş yap'), findsOneWidget);
  });
}
