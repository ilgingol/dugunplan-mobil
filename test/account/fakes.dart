import 'dart:async';

import 'package:dugunplan/app/app.dart';
import 'package:dugunplan/app/bootstrap.dart';
import 'package:dugunplan/app/session.dart';
import 'package:dugunplan/features/account/domain/app_user.dart';
import 'package:dugunplan/features/account/domain/auth_repository.dart';
import 'package:dugunplan/features/account/domain/profile_repository.dart';
import 'package:dugunplan/features/account/presentation/widgets/account_widgets.dart';
import 'package:dugunplan/features/plan/presentation/plan_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../events/fakes.dart';
import '../plan/fakes.dart';

/// P-3.12: sahte depolar yalnız testlerde bulunur; Firebase'e bağlanmaz.

AuthUser authUser({
  String uid = 'u1',
  String email = 'ayse@ornek.com',
  bool verified = true,
  String? name = 'Ayşe Yılmaz',
}) => AuthUser(
  uid: uid,
  email: email,
  emailVerified: verified,
  displayName: name,
);

AppUser appUser({
  String id = 'u1',
  String name = 'Ayşe Yılmaz',
  UserRole role = UserRole.couple,
  RequestedRole? requested,
  bool active = true,
}) => AppUser(
  id: id,
  displayName: name,
  role: role,
  requestedRole: requested,
  active: active,
);

ProfileSnapshot snap(
  AppUser? profile, {
  bool pending = false,
  bool cache = false,
}) => ProfileSnapshot(
  profile: profile,
  hasPendingWrites: pending,
  isFromCache: cache,
);

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([this.current]);

  AuthUser? current;
  final _changes = StreamController<AuthUser?>.broadcast();

  /// Bir işlem için hata veya bekletme ayarlanır.
  final errors = <String, AuthException>{};
  final gates = <String, Completer<void>>{};
  final calls = <String>[];
  final args = <String, List<Object?>>{};

  /// reloadUser sonrası emailVerified değeri.
  bool verifyOnReload = false;

  /// register başarılı olunca oluşan kullanıcı.
  AuthUser Function(String email, String name)? registered;

  void emit(AuthUser? user) {
    current = user;
    _changes.add(user);
  }

  Future<void> _call(String name, [List<Object?> values = const []]) async {
    calls.add(name);
    args[name] = values;
    final gate = gates[name];
    if (gate != null) await gate.future;
    final error = errors[name];
    if (error != null) throw error;
  }

  int count(String name) => calls.where((c) => c == name).length;

  @override
  Stream<AuthUser?> userChanges() async* {
    yield current;
    yield* _changes.stream;
  }

  @override
  Future<void> signIn(String email, String password) =>
      _call('signIn', [email, password]);

  @override
  Future<void> register(
    String email,
    String password,
    String displayName,
  ) async {
    await _call('register', [email, password, displayName]);
    emit(
      registered?.call(email, displayName) ??
          authUser(email: email, verified: false, name: displayName),
    );
  }

  @override
  Future<void> sendEmailVerification() => _call('sendEmailVerification');

  @override
  Future<void> reloadUser() async {
    await _call('reloadUser');
    final user = current;
    if (user != null && verifyOnReload && !user.emailVerified) {
      emit(
        AuthUser(
          uid: user.uid,
          email: user.email,
          emailVerified: true,
          displayName: user.displayName,
        ),
      );
    }
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _call('sendPasswordReset', [email]);

  @override
  Future<void> signOut() async {
    await _call('signOut');
    emit(null);
  }
}

class FakeProfileRepository implements ProfileRepository {
  final watchers = <String, StreamController<ProfileSnapshot>>{};
  final watched = <String>[];
  final created = <AppUser>[];
  final updates = <(String, String)>[];
  final errors = <String, ProfileException>{};
  final gates = <String, Completer<void>>{};
  int cancelled = 0;

  /// Abonelikte hemen gönderilecek görüntü.
  ProfileSnapshot? initial;

  StreamController<ProfileSnapshot> controller(String uid) => watchers[uid]!;

  void emit(ProfileSnapshot snapshot, {String uid = 'u1'}) =>
      watchers[uid]!.add(snapshot);

  void fail(ProfileException error, {String uid = 'u1'}) =>
      watchers[uid]!.addError(error);

  @override
  Stream<ProfileSnapshot> watch(String uid) {
    watched.add(uid);
    late final StreamController<ProfileSnapshot> controller;
    controller = StreamController<ProfileSnapshot>(
      onListen: () {
        if (initial != null) controller.add(initial!);
      },
      onCancel: () => cancelled++,
    );
    watchers[uid] = controller;
    return controller.stream;
  }

  Future<void> _call(String name) async {
    final gate = gates[name];
    if (gate != null) await gate.future;
    final error = errors[name];
    if (error != null) throw error;
  }

  @override
  Future<void> create(AppUser profile) async {
    created.add(profile);
    await _call('create');
  }

  @override
  Future<void> updateDisplayName(String uid, String name) async {
    updates.add((uid, name));
    await _call('updateDisplayName');
  }
}

/// Hazır Firebase ile uygulamayı açar. P-4.12: düğün ve kod depoları
/// verilmezse sunucudan boş düğün listesi ve u1'in tek kodunu veren sahteler,
/// saat verilmezse sabit saat kullanılır.
Future<FirebaseBootstrap> pumpApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  FakeProfileRepository? profiles,
  FakeEventRepository? events,
  FakeOrganizerCodeRepository? codes,
  FakeBudgetRepository? budgets,
  FakeGuestRepository? guests,
  FakeTableRepository? tables,
  FakeTaskRepository? tasks,
  Map<PlanSection, PlanOpener>? links,
  DateTime Function()? now,
  Size size = const Size(412, 915),
  double textScale = 1,
  bool disableAnimations = false,
  bool settle = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  if (disableAnimations) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  }
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });
  final bootstrap = FirebaseBootstrap(initializer: () async {});
  await bootstrap.start();
  final codeRepository = codes ?? FakeOrganizerCodeRepository();
  await tester.pumpWidget(
    DugunPlanApp(
      bootstrap: bootstrap,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(
          profiles ?? FakeProfileRepository(),
        ),
        eventRepositoryProvider.overrideWithValue(
          events ?? FakeEventRepository(),
        ),
        organizerCodeRepositoryProvider.overrideWithValue(codeRepository),
        // P-5.10: verilmezse sunucudan gelmiş boş veriler ve boş harita.
        budgetRepositoryProvider.overrideWithValue(
          budgets ?? FakeBudgetRepository(),
        ),
        guestRepositoryProvider.overrideWithValue(
          guests ?? FakeGuestRepository(),
        ),
        tableRepositoryProvider.overrideWithValue(
          tables ?? FakeTableRepository(),
        ),
        taskRepositoryProvider.overrideWithValue(tasks ?? FakeTaskRepository()),
        planLinksProvider.overrideWithValue(links ?? const {}),
        nowProvider.overrideWithValue(now ?? fixedNow),
        shareTextProvider.overrideWithValue((text) async {
          codeRepository.shared.add(text);
        }),
      ],
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return bootstrap;
}

/// Uygulamanın içindeki oturum denetleyicisi.
SessionController sessionOf(WidgetTester tester) {
  final element = tester.element(find.byType(Navigator).first);
  return ProviderScope.containerOf(element).read(sessionProvider);
}

/// "Bulunan" bir metin içeren hata kutusu veya not var mı.
Finder textIn<T extends Widget>(String text) =>
    find.descendant(of: find.byType(T), matching: find.text(text));

/// Etiketine göre hesap alanı.
Finder field(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(AccountField)),
  matching: find.byType(TextFormField),
);

String fieldText(WidgetTester tester, String label) =>
    tester.widget<TextFormField>(field(label)).controller!.text;
