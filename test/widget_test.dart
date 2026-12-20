// P-15.3 — Test eşleştirmeleri sonradan eklendi.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/app/session.dart';
import 'package:dugunplan/core/theme/theme.dart';
import 'package:dugunplan/features/auth/domain/account.dart';

void main() {
  // AC-1.7
  testWidgets('Bağlantı geri geldiğinde kimlik kaynağı yeniden dinlenir', (
    t,
  ) async {
    var attempts = 0;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          identityProvider.overrideWith((ref) {
            attempts++;
            if (attempts == 1) {
              return Stream<Identity?>.error(StateError('internal details'));
            }
            return Stream<Identity?>.value(null);
          }),
        ],
        child: const DugunPlan(),
      ),
    );
    await t.pumpAndSettle();
    expect(attempts, 1);
    expect(find.textContaining('internal details'), findsNothing);
    expect(find.text('Profil'), findsNothing);
    expect(find.text('Giriş yap'), findsNothing);
    await t.tap(find.text('Tekrar dene'));
    await t.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('Giriş yap'), findsOneWidget);
    expect(find.text('Tekrar dene'), findsNothing);
  });

  // AC-1.8
  test('Her oturum durumu için tüm rota sınırları', () {
    for (final path in routes.keys) {
      final actual = path
          .replaceAll(':id', 'eventA')
          .replaceAll(':guestId', 'guestB');
      expect(
        guard(Stage.signedOut, actual),
        ['/login', '/register'].contains(path) ? null : '/login',
        reason: actual,
      );
      expect(
        guard(Stage.unverified, actual),
        path == '/verify-email' ? null : '/verify-email',
        reason: actual,
      );
      expect(
        guard(Stage.verified, actual),
        path == '/profile' ? null : '/profile',
        reason: actual,
      );
    }
  });

  // AC-1.4, AC-1.2
  test('Tema ve 17 yol', () {
    expect(buildTheme().colorScheme.primary, const Color(0xff652e42));
    expect(routes.length, 17);
  });
  // AC-1.2
  test('İzin verilmeyen bağlantılar', () {
    for (final stage in Stage.values) {
      expect(guard(stage, '/admin'), isNotNull);
      expect(guard(stage, '/events/a/guests'), isNotNull);
    }
    expect(guard(Stage.unverified, '/home'), '/verify-email');
    expect(guard(Stage.verified, '/login'), '/profile');
  });
  for (final size in [const Size(360, 800), const Size(412, 915)]) {
    // AC-1.4, AC-3.1, AC-3.5
    testWidgets('Giriş ve kayıt $size', (t) async {
      await t.binding.setSurfaceSize(size);
      addTearDown(() => t.binding.setSurfaceSize(null));
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            identityProvider.overrideWith(
              (ref) => Stream<Identity?>.value(null),
            ),
          ],
          child: const DugunPlan(),
        ),
      );
      await t.pumpAndSettle();
      // AC-1.5, AC-3.6
      expect(find.text('DüğünPlan'), findsOneWidget);
      final password = find.byType(TextField).last;
      expect(t.widget<TextField>(password).obscureText, isTrue);
      await t.enterText(password, 'sample123');
      await t.ensureVisible(find.byTooltip('Şifreyi göster'));
      await t.tap(find.byTooltip('Şifreyi göster'));
      await t.pumpAndSettle();
      expect(t.widget<TextField>(password).obscureText, isFalse);
      expect(t.widget<TextField>(password).controller!.text, 'sample123');
      await t.tap(find.byTooltip('Şifreyi gizle'));
      await t.pumpAndSettle();
      expect(t.widget<TextField>(password).obscureText, isTrue);
      t.view.viewInsets = const FakeViewPadding(bottom: 320);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Giriş yap'));
      await t.pumpAndSettle();
      await t.tap(find.text('Giriş yap'));
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      expect(find.text('Geçerli bir e-posta gir.'), findsOneWidget);
      await t.ensureVisible(find.text('Kayıt ol'));
      await t.tap(find.text('Kayıt ol'));
      await t.pumpAndSettle();
      // AC-3.7
      expect(find.text('Kayıt ol'), findsOneWidget);
      expect(find.text('Yönetici'), findsNothing);
      expect(find.text('Organizatör'), findsOneWidget);
      await t.ensureVisible(find.text('Giriş yap'));
      await t.pumpAndSettle();
      await t.tap(find.text('Giriş yap'));
      await t.pumpAndSettle();
      expect(find.text('Giriş yap'), findsOneWidget);
    });
  }
}
