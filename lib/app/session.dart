import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../features/account/data/firebase_auth_repository.dart';
import '../features/account/data/firestore_profile_repository.dart';
import '../features/account/domain/app_user.dart';
import '../features/account/domain/auth_repository.dart';
import '../features/account/domain/profile_repository.dart';
import '../features/budget/data/firestore_budget_repository.dart';
import '../features/budget/domain/budget_repository.dart';
import '../features/events/data/firestore_event_repository.dart';
import '../features/events/data/firestore_organizer_code_repository.dart';
import '../features/events/domain/event_repository.dart';
import '../features/events/domain/organizer_code_repository.dart';
import '../features/guests/data/firestore_guest_repository.dart';
import '../features/guests/domain/guest_repository.dart';
import '../features/seating/data/firestore_table_repository.dart';
import '../features/seating/domain/table_repository.dart';
import '../features/tasks/data/firestore_task_repository.dart';
import '../features/tasks/domain/task_repository.dart';
import 'bootstrap.dart';

/// P-3.5 oturum durumları.
enum SessionStatus {
  starting,
  firebaseFailed,
  signedOut,
  unverified,
  profileLoading,
  profileMissing,
  inactive,
  profileError,
  active,
}

class SessionState {
  const SessionState(
    this.status, {
    this.user,
    this.profile,
    this.confirmed,
    this.hasPendingWrites = false,
    this.failure,
  });

  final SessionStatus status;
  final AuthUser? user;

  /// Güncel profil; bekleyen yerel yazmayı içerebilir.
  final AppUser? profile;

  /// Bu oturumda sunucudan onaylı gelen son profil.
  final AppUser? confirmed;
  final bool hasPendingWrites;

  /// profileError durumunda hatanın türü.
  final ProfileFailure? failure;

  /// Başlık ve baş harfler için kesinleşmiş profil; yoksa güncel profil.
  AppUser? get shown => confirmed ?? profile;
}

/// Firebase durumu, oturum ve kullanıcının kendi profil akışından oturum
/// durumunu tek yerde türetir (P-3.5).
class SessionController extends ChangeNotifier {
  SessionController({
    required this._bootstrap,
    required this._auth,
    required this._profiles,
    this.loadingTimeout = const Duration(seconds: 10),
  }) {
    _bootstrap.addListener(_onBootstrap);
    _onBootstrap();
  }

  final FirebaseBootstrap _bootstrap;
  final AuthRepository Function() _auth;
  final ProfileRepository Function() _profiles;
  final Duration loadingTimeout;

  SessionState _state = const SessionState(SessionStatus.starting);
  SessionState get state => _state;

  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<ProfileSnapshot>? _profileSub;
  Timer? _loadingTimer;
  AuthUser? _user;
  AppUser? _confirmed;
  int _generation = 0;
  bool _tokenRefreshed = false;
  bool _retriedAfterRefresh = false;
  bool _disposed = false;

  void _set(SessionState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  void _onBootstrap() {
    switch (_bootstrap.value) {
      case FirebaseStatus.starting:
        if (_authSub == null) _set(const SessionState(SessionStatus.starting));
      case FirebaseStatus.failed:
        _set(const SessionState(SessionStatus.firebaseFailed));
      case FirebaseStatus.ready:
        if (_authSub == null) {
          _set(const SessionState(SessionStatus.starting));
          _authSub = _auth().userChanges().listen(_onUser);
        }
    }
  }

  void _onUser(AuthUser? user) {
    if (user == null) {
      _dropProfile();
      _user = null;
      _confirmed = null;
      _set(const SessionState(SessionStatus.signedOut));
      return;
    }
    final previous = _user;
    _user = user;
    if (previous?.uid != user.uid) {
      _dropProfile();
      _confirmed = null;
      _tokenRefreshed = false;
      _retriedAfterRefresh = false;
    }
    if (!user.emailVerified) {
      _dropProfile();
      _set(SessionState(SessionStatus.unverified, user: user));
      return;
    }
    if (previous?.uid == user.uid && previous?.emailVerified == false) {
      // Depo, emailVerified true değerini jeton tazelendikten sonra yayar.
      _tokenRefreshed = true;
    }
    if (_profileSub == null) {
      _watch();
    } else {
      _set(
        SessionState(
          _state.status,
          user: user,
          profile: _state.profile,
          confirmed: _state.confirmed,
          hasPendingWrites: _state.hasPendingWrites,
          failure: _state.failure,
        ),
      );
    }
  }

  void _watch() {
    final user = _user;
    if (user == null) return;
    final generation = ++_generation;
    _set(SessionState(SessionStatus.profileLoading, user: user));
    _loadingTimer?.cancel();
    _loadingTimer = Timer(loadingTimeout, () {
      if (generation != _generation) return;
      if (_state.status == SessionStatus.profileLoading) {
        _set(
          SessionState(
            SessionStatus.profileError,
            user: _user,
            failure: ProfileFailure.network,
          ),
        );
      }
    });
    _profileSub = _profiles()
        .watch(user.uid)
        .listen(
          (snapshot) {
            if (generation == _generation) _onSnapshot(snapshot);
          },
          onError: (Object error) {
            if (generation == _generation) _onError(error);
          },
        );
  }

  void _onSnapshot(ProfileSnapshot snapshot) {
    final profile = snapshot.profile;
    if (profile == null) {
      // Önbellekten gelen "belge yok" kesin bilgi sayılmaz.
      if (snapshot.isFromCache) return;
      _loadingTimer?.cancel();
      _set(SessionState(SessionStatus.profileMissing, user: _user));
      return;
    }
    // Sunucuda belge yokken yalnız yerelde bekleyen belge durumu değiştirmez.
    if (snapshot.hasPendingWrites &&
        _state.status == SessionStatus.profileMissing) {
      return;
    }
    _loadingTimer?.cancel();
    if (!snapshot.hasPendingWrites) _confirmed = profile;
    _set(
      SessionState(
        profile.active ? SessionStatus.active : SessionStatus.inactive,
        user: _user,
        profile: profile,
        confirmed: _confirmed,
        hasPendingWrites: snapshot.hasPendingWrites,
      ),
    );
  }

  void _onError(Object error) {
    final failure = error is ProfileException
        ? error.failure
        : ProfileFailure.unknown;
    if (failure == ProfileFailure.permissionDenied &&
        _tokenRefreshed &&
        !_retriedAfterRefresh) {
      _retriedAfterRefresh = true;
      _dropProfile();
      _watch();
      return;
    }
    _loadingTimer?.cancel();
    _profileSub?.cancel();
    _profileSub = null;
    _set(
      SessionState(SessionStatus.profileError, user: _user, failure: failure),
    );
  }

  void _dropProfile() {
    _generation++;
    _loadingTimer?.cancel();
    _loadingTimer = null;
    _profileSub?.cancel();
    _profileSub = null;
  }

  /// profileError görünümündeki "Tekrar dene".
  void retryProfile() {
    if (_user?.emailVerified != true) return;
    _dropProfile();
    _watch();
  }

  /// Çıkıştan önce profil aboneliği iptal edilir; geç gelen olaylar yok sayılır.
  void detachProfile() => _dropProfile();

  @override
  void dispose() {
    _disposed = true;
    _bootstrap.removeListener(_onBootstrap);
    _dropProfile();
    _authSub?.cancel();
    super.dispose();
  }
}

/// main() veya testler tarafından verilir.
final bootstrapProvider = Provider<FirebaseBootstrap>(
  (ref) => throw UnimplementedError('bootstrapProvider verilmedi'),
);

/// Firebase örnekleri yalnız ready sonrası, ilk kullanımda oluşturulur.
/// Testler bu sağlayıcıları sahte depolara çevirir.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repository = FirebaseAuthRepository(FirebaseAuth.instance);
  ref.onDispose(repository.dispose);
  return repository;
});

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirestoreProfileRepository(FirebaseFirestore.instance),
);

/// P-4.5 düğün ve organizatör kodu depoları; testler sahteleriyle değiştirir.
final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => FirestoreEventRepository(FirebaseFirestore.instance),
);

final organizerCodeRepositoryProvider = Provider<OrganizerCodeRepository>(
  (ref) => FirestoreOrganizerCodeRepository(FirebaseFirestore.instance),
);

/// P-5.4 planlama okuma depoları; testler sahteleriyle değiştirir.
final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => FirestoreBudgetRepository(FirebaseFirestore.instance),
);

final guestRepositoryProvider = Provider<GuestRepository>(
  (ref) => FirestoreGuestRepository(FirebaseFirestore.instance),
);

final tableRepositoryProvider = Provider<TableRepository>(
  (ref) => FirestoreTableRepository(FirebaseFirestore.instance),
);

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => FirestoreTaskRepository(FirebaseFirestore.instance),
);

/// Şimdiki zaman; testler sabit saat verir.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Android paylaşım penceresini metinle açar (P-4.1).
final shareTextProvider = Provider<Future<void> Function(String text)>(
  (ref) => (text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  },
);

final sessionProvider = Provider<SessionController>((ref) {
  final controller = SessionController(
    bootstrap: ref.watch(bootstrapProvider),
    auth: () => ref.read(authRepositoryProvider),
    profiles: () => ref.read(profileRepositoryProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});
