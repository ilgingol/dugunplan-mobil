import 'dart:async';

import 'package:dugunplan/app/router.dart';
import 'package:dugunplan/app/session.dart';
import 'package:dugunplan/features/auth/domain/account.dart';
import 'package:dugunplan/features/auth/domain/users.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const identity = (uid: 'person', email: 'test@example.org', verified: true);

class FakeAccount implements Account {
  Identity? current;
  int sent = 0;
  final changes = StreamController<Identity?>.broadcast();
  @override
  Stream<Identity?> watch() async* {
    yield current;
    yield* changes.stream;
  }

  @override
  Future<void> login(String email, String password) async {
    throw const AccountFailure('E-posta veya şifre hatalı.');
  }

  @override
  Future<Identity> register(String email, String password) async {
    current = (uid: 'person', email: email, verified: false);
    changes.add(current);
    return current!;
  }

  @override
  Future<void> reset(String email) async {}
  @override
  Future<void> refresh() async {
    current = identity;
    changes.add(current);
  }

  @override
  Future<void> resend() async {
    sent++;
  }

  @override
  Future<void> logout() async {
    current = null;
    changes.add(null);
  }
}

class Profiles implements UserProfileRepository {
  UserProfile? value;
  final updates = StreamController<UserProfile?>.broadcast();
  @override
  Stream<UserProfile?> watch(String id) async* {
    yield value;
    yield* updates.stream;
  }

  @override
  Future<void> create(
    String uid,
    String email,
    String name,
    String desiredRole,
  ) async {
    value = profile(name, desiredRole);
    updates.add(value);
  }

  @override
  Future<void> updateDisplayName(String uid, String name) async {
    value = profile(name, value!.desiredRole);
    updates.add(value);
  }
}

UserProfile profile(
  String name,
  String role, {
  bool active = true,
  String id = "person",
  String actual = "couple",
}) => UserProfile(
  id: id,
  displayName: name,
  email: identity.email,
  role: actual,
  desiredRole: role,
  active: active,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);
void main() {
  late Profiles repo;
  late FakeAccount auth;
  setUp(() {
    repo = Profiles();
    auth = FakeAccount();
  });
  tearDown(() async {
    await auth.changes.close();
    await repo.updates.close();
  });
  Future<void> open(WidgetTester t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          accountProvider.overrideWithValue(auth),
          profilesProvider.overrideWithValue(repo),
        ],
        child: const DugunPlan(),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String text) async {
    await t.ensureVisible(find.text(text));
    await t.pumpAndSettle();
    await t.tap(find.text(text));
    await t.pumpAndSettle();
  }

  // AC-3.1
  testWidgets('Hatalı bilgiler oturum açmaz', (t) async {
    await open(t);
    await t.enterText(find.byType(TextFormField).first, identity.email);
    await t.enterText(find.byType(TextFormField).last, 'sample123');
    await tap(t, 'Giriş yap');
    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
    expect(find.text('Profilim'), findsNothing);
  });
  // AC-3.1, AC-3.2
  testWidgets('Yeni kayıt, doğrulama ve talep edilen rol', (t) async {
    await open(t);
    await tap(t, 'Kayıt ol');
    await t.enterText(find.byType(TextFormField).first, 'Ada');
    // AC-3.7
    await t.ensureVisible(find.text('Tedarikçi'));
    await t.tap(find.text('Tedarikçi').last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).at(1), identity.email);
    await t.enterText(find.byType(TextFormField).last, 'sample123');
    await tap(t, 'Kayıt ol');
    expect(auth.sent, 1);
    expect(repo.value?.role, 'couple');
    expect(repo.value?.desiredRole, 'vendor');
    expect(find.text('Profilim'), findsNothing);
    await tap(t, 'Doğrulamayı kontrol et');
    expect(find.text('Rolün: Çift'), findsOneWidget);
  });
  // AC-3.2, AC-3.3
  testWidgets('Geri yüklenen oturum, eksik profil, düzenleme ve çıkış', (
    t,
  ) async {
    auth.current = identity;
    await open(t);
    await t.enterText(find.byType(TextFormField), 'Ada');
    await tap(t, 'Profili tamamla');
    expect(find.text('Adı kaydet'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), 'Gül');
    await tap(t, 'Adı kaydet');
    expect(repo.value?.displayName, 'Gül');
    await tap(t, 'Çıkış yap');
    expect(find.text('Giriş yap'), findsOneWidget);
    expect(find.text('Gül'), findsNothing);
  });
  // AC-3.3
  testWidgets('Devre dışı hesap profil görmez', (t) async {
    auth.current = identity;
    repo.value = profile('Ada', 'couple', active: false);
    await open(t);
    expect(find.text('Bu hesaba erişim kapalı.'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });
  // AC-3.3
  testWidgets('Profil dinleyicisi yetki kaldırılınca veriyi gizler', (t) async {
    auth.current = identity;
    repo.value = profile('Ada', 'couple');
    await open(t);
    expect(find.text('Ada'), findsOneWidget);
    repo.updates.addError(const AccountFailure('Erişim reddedildi.'));
    await t.pumpAndSettle();
    expect(find.text('Ada'), findsNothing);
    expect(find.text('Tekrar dene'), findsOneWidget);
    await tap(t, 'Tekrar dene');
    expect(find.text('Ada'), findsOneWidget);
  });
  // AC-3.2
  test('Admin rolü talep edilemez', () async {
    final c = ProviderContainer(
      overrides: [
        accountProvider.overrideWithValue(auth),
        profilesProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(c.dispose);
    await expectLater(
      c
          .read(actionProvider.notifier)
          .register(auth, identity.email, 'sample123', 'Ada', 'admin'),
      throwsA(isA<AccountFailure>()),
    );
    expect(auth.current, isNull);
  });

  // AC-3.8
  for (final active in [true, false]) {
    testWidgets('Profil ve baş harfler gizlenir active=$active', (t) async {
      auth.current = identity;
      repo.value = profile(
        'Ada Gül',
        'couple',
        active: active,
        id: active ? 'other' : 'person',
      );
      await open(t);
      expect(find.text('AG'), findsNothing);
      expect(find.text('Bu hesaba erişim kapalı.'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    });
  }
  for (final entry in {...roles, 'admin': 'Yönetici'}.entries) {
    testWidgets('Etkin rol ${entry.key}', (t) async {
      auth.current = identity;
      repo.value = profile('İpek Gül', 'couple', actual: entry.key);
      await open(t);
      expect(find.text('Rolün: ${entry.value}'), findsOneWidget);
      expect(find.text('İG'), findsOneWidget);
      expect(find.text('Talep edilen rol'), findsNothing);
    });
  }
  for (final size in [const Size(360, 800), const Size(412, 915)]) {
    testWidgets('Profil klavye ve büyük yazı $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      t.view.viewInsets = const FakeViewPadding(bottom: 310);
      addTearDown(t.view.reset);
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      auth.current = identity;
      repo.value = profile('Şule Gül', 'organizer');
      await open(t);
      await t.enterText(find.byType(TextFormField), '  ');
      await tap(t, 'Adı kaydet');
      expect(repo.value!.displayName, 'Şule Gül');
      expect(find.textContaining('1–120'), findsOneWidget);
      await t.enterText(find.byType(TextFormField), '  Çağla  ');
      await tap(t, 'Adı kaydet');
      expect(repo.value!.displayName, 'Çağla');
      expect(t.takeException(), isNull);
    });
  }
}
