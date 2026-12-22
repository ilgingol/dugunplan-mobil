import 'dart:async';

import 'package:dugunplan/app/bootstrap.dart';
import 'package:dugunplan/app/session.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/domain/auth_repository.dart';
import 'package:dugunplan/features/account/domain/profile_repository.dart';
import 'package:dugunplan/features/account/presentation/account_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _Harness {
  _Harness({AuthUser? user, FirebaseStatus start = FirebaseStatus.ready})
    : auth = FakeAuthRepository(user),
      bootstrap = start == FirebaseStatus.ready
          ? (FirebaseBootstrap(initializer: () async {})..start())
          : start == FirebaseStatus.failed
          ? (FirebaseBootstrap(initializer: () async => throw StateError('x'))
              ..start())
          : FirebaseBootstrap(initializer: () => Completer<void>().future);

  final FakeAuthRepository auth;
  final profiles = FakeProfileRepository();
  final FirebaseBootstrap bootstrap;
  late final session = SessionController(
    bootstrap: bootstrap,
    auth: () => auth,
    profiles: () => profiles,
  );
  late final account = AccountController(
    session: session,
    auth: () => auth,
    profiles: () => profiles,
  );

  SessionStatus get status => session.state.status;

  void dispose() {
    account.dispose();
    session.dispose();
  }
}

Future<_Harness> _open(
  WidgetTester tester, {
  AuthUser? user,
  FirebaseStatus start = FirebaseStatus.ready,
}) async {
  final h = _Harness(user: user, start: start);
  h.session;
  h.account;
  // Ağaç kapanınca denetleyiciler ve zamanlayıcıları da kapanır.
  await tester.pumpWidget(_Host(h));
  await tester.pump();
  return h;
}

class _Host extends StatefulWidget {
  const _Host(this.harness);

  final _Harness harness;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  void dispose() {
    widget.harness.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  testWidgets('AC-3.5 Firebase starting → starting, failed → firebaseFailed', (
    tester,
  ) async {
    expect(
      (await _open(tester, start: FirebaseStatus.starting)).status,
      SessionStatus.starting,
    );
    expect(
      (await _open(tester, start: FirebaseStatus.failed)).status,
      SessionStatus.firebaseFailed,
    );
  });

  testWidgets('AC-3.5 kullanıcı yok → signedOut', (tester) async {
    expect((await _open(tester)).status, SessionStatus.signedOut);
  });

  testWidgets('AC-3.5 doğrulanmamış kullanıcıda profil okunmaz', (
    tester,
  ) async {
    final h = await _open(tester, user: authUser(verified: false));
    expect(h.status, SessionStatus.unverified);
    expect(h.profiles.watched, isEmpty);
  });

  testWidgets('AC-3.5 profil durumları', (tester) async {
    final h = await _open(tester, user: authUser());
    expect(h.status, SessionStatus.profileLoading);
    expect(h.profiles.watched, ['u1']);

    h.profiles.emit(snap(null, cache: true));
    await tester.pump();
    expect(
      h.status,
      SessionStatus.profileLoading,
      reason: 'önbellekten gelen "belge yok" profileMissing yapmaz',
    );

    h.profiles.emit(snap(null));
    await tester.pump();
    expect(h.status, SessionStatus.profileMissing);

    h.profiles.emit(snap(appUser(), pending: true));
    await tester.pump();
    expect(
      h.status,
      SessionStatus.profileMissing,
      reason: 'yalnız yerel bekleyen belge active yapmaz',
    );

    h.profiles.emit(snap(appUser()));
    await tester.pump();
    expect(h.status, SessionStatus.active);
    expect(h.session.state.confirmed, appUser());

    h.profiles.emit(snap(appUser(role: UserRole.organizer)));
    await tester.pump();
    expect(h.session.state.profile!.role, UserRole.organizer);

    h.profiles.emit(snap(appUser(active: false)));
    await tester.pump();
    expect(h.status, SessionStatus.inactive);
  });

  testWidgets('AC-3.5 kesinleşmiş profil bekleyen yazmada korunur', (
    tester,
  ) async {
    final h = await _open(tester, user: authUser());
    h.profiles.emit(snap(appUser()));
    await tester.pump();
    h.profiles.emit(snap(appUser(name: 'Yeni Ad'), pending: true));
    await tester.pump();
    final state = h.session.state;
    expect(state.status, SessionStatus.active);
    expect(state.hasPendingWrites, isTrue);
    expect(state.profile!.displayName, 'Yeni Ad');
    expect(state.shown!.displayName, 'Ayşe Yılmaz');
  });

  testWidgets('AC-3.5 profileLoading 10 saniyede profileError(network)', (
    tester,
  ) async {
    final h = await _open(tester, user: authUser());
    await tester.pump(const Duration(seconds: 9));
    expect(h.status, SessionStatus.profileLoading);
    await tester.pump(const Duration(seconds: 1));
    expect(h.status, SessionStatus.profileError);
    expect(h.session.state.failure, ProfileFailure.network);
  });

  testWidgets(
    'AC-3.5 akış hatası profileError, Tekrar dene yeniden abone olur',
    (tester) async {
      final h = await _open(tester, user: authUser());
      h.profiles.fail(const ProfileException(ProfileFailure.unknown));
      await tester.pump();
      expect(h.status, SessionStatus.profileError);
      expect(h.session.state.failure, ProfileFailure.unknown);
      h.session.retryProfile();
      await tester.pump();
      expect(h.status, SessionStatus.profileLoading);
      expect(h.profiles.watched, ['u1', 'u1']);
    },
  );

  testWidgets(
    'AC-3.5 jeton tazelendikten sonra permission-denied bir kez yeniden abone olur',
    (tester) async {
      final h = await _open(tester, user: authUser(verified: false));
      h.auth.verifyOnReload = true;
      await h.auth.reloadUser();
      await tester.pump();
      expect(h.status, SessionStatus.profileLoading);
      h.profiles.fail(const ProfileException(ProfileFailure.permissionDenied));
      await tester.pump();
      expect(h.status, SessionStatus.profileLoading);
      expect(h.profiles.watched, ['u1', 'u1']);
      h.profiles.fail(const ProfileException(ProfileFailure.permissionDenied));
      await tester.pump();
      expect(h.status, SessionStatus.profileError);
      expect(h.session.state.failure, ProfileFailure.permissionDenied);
    },
  );

  testWidgets('AC-3.5 jeton tazelenmeden permission-denied yeniden denenmez', (
    tester,
  ) async {
    final h = await _open(tester, user: authUser());
    h.profiles.fail(const ProfileException(ProfileFailure.permissionDenied));
    await tester.pump();
    expect(h.status, SessionStatus.profileError);
    expect(h.profiles.watched, ['u1']);
  });

  testWidgets(
    'AC-3.5 çıkışta abonelik önce kapanır, eski olaylar yok sayılır',
    (tester) async {
      final h = await _open(tester, user: authUser());
      final old = h.profiles.controller('u1');
      h.profiles.emit(snap(appUser()));
      await tester.pump();
      final signOut = h.account.signOut();
      expect(h.profiles.cancelled, 1, reason: 'signOut çağrılmadan önce');
      expect(old.hasListener, isFalse);
      expect(h.auth.calls, contains('signOut'));
      await signOut;
      await tester.pump();
      expect(h.status, SessionStatus.signedOut);
      expect(h.session.state.profile, isNull);
    },
  );

  testWidgets('AC-3.5 uid değişiminde önceki veri bırakılır', (tester) async {
    final h = await _open(tester, user: authUser());
    h.profiles.emit(snap(appUser()));
    await tester.pump();
    h.auth.emit(authUser(uid: 'u2', email: 'b@ornek.com'));
    await tester.pump();
    expect(h.status, SessionStatus.profileLoading);
    expect(h.session.state.profile, isNull);
    expect(h.session.state.confirmed, isNull);
    expect(h.profiles.watched, ['u1', 'u2']);
    h.profiles.emit(snap(appUser(name: 'Eski')), uid: 'u1');
    await tester.pump();
    expect(h.status, SessionStatus.profileLoading);
  });

  testWidgets('AC-3.5 kayıt işlemi sürerken registering true kalır', (
    tester,
  ) async {
    final h = await _open(tester);
    final gate = Completer<void>();
    h.profiles.gates['create'] = gate;
    final done = h.account.register(
      name: 'Ayşe Yılmaz',
      email: 'ayse@ornek.com',
      password: 'abcdefg1',
    );
    await tester.pump();
    expect(h.status, SessionStatus.unverified);
    expect(h.account.registering, isTrue);
    gate.complete();
    await done;
    expect(h.account.registering, isFalse);
    expect(h.auth.count('sendEmailVerification'), 1);
    expect(h.account.resendCooldown, 60);
  });
}
