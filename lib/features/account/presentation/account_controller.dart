import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import '../domain/profile_repository.dart';

/// Ekrandan bağımsız, uygulama ömürlü hesap işlemleri (P-3.5).
///
/// Yönlendirme ekranı kapatsa da işlem yarıda kalmaz. Ekranların
/// ViewModel'leri yalnız bu denetleyiciyi çağırır.
class AccountController extends ChangeNotifier {
  AccountController({
    required this._session,
    required this._auth,
    required this._profiles,
    this.ackTimeout = const Duration(seconds: 10),
  }) {
    _session.addListener(_onSession);
    _uid = _session.state.user?.uid;
  }

  final SessionController _session;
  final AuthRepository Function() _auth;
  final ProfileRepository Function() _profiles;
  final Duration ackTimeout;

  bool _registering = false;

  /// P-3.9'daki 2–4. adımlar sürüyor.
  bool get registering => _registering;

  int _resendCooldown = 0;

  /// Son başarılı doğrulama e-postasından sonra kalan saniye.
  int get resendCooldown => _resendCooldown;

  Timer? _cooldownTimer;
  String? _uid;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _onSession() {
    final uid = _session.state.user?.uid;
    if (uid != _uid) {
      _uid = uid;
      // Çıkışta ve uid değişiminde önceki kullanıcının verisi bırakılır.
      _stopCooldown();
    }
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    _resendCooldown = 60;
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _resendCooldown--;
      if (_resendCooldown <= 0) {
        _resendCooldown = 0;
        timer.cancel();
        _cooldownTimer = null;
      }
      _notify();
    });
    _notify();
  }

  void _stopCooldown() {
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    if (_resendCooldown != 0) {
      _resendCooldown = 0;
      _notify();
    }
  }

  String _currentUid() {
    final uid = _session.state.user?.uid;
    if (uid == null) throw const ProfileException(ProfileFailure.unknown);
    return uid;
  }

  Future<void> signIn(String email, String password) =>
      _auth().signIn(email, password);

  /// P-3.9 kayıt sırası. Hesap açma hatası fırlatılır; sonraki adımların
  /// hatası kaydı durdurmaz.
  Future<void> register({
    required String name,
    required String email,
    required String password,
    RequestedRole? requestedRole,
  }) async {
    _registering = true;
    _notify();
    final auth = _auth();
    try {
      await auth.register(email, password, name);
    } catch (_) {
      _registering = false;
      _notify();
      rethrow;
    }
    try {
      final user = await auth
          .userChanges()
          .firstWhere((user) => user != null)
          .timeout(ackTimeout);
      try {
        await _profiles()
            .create(
              AppUser(
                id: user!.uid,
                displayName: name.trim(),
                role: UserRole.couple,
                requestedRole: requestedRole,
                active: true,
              ),
            )
            .timeout(ackTimeout);
      } catch (e) {
        debugPrint('Kayıtta profil yazılamadı: ${e.runtimeType}');
      }
      try {
        await auth.sendEmailVerification();
        _startCooldown();
      } catch (e) {
        debugPrint('Doğrulama e-postası gönderilemedi: ${e.runtimeType}');
      }
    } catch (e) {
      debugPrint('Kayıt kullanıcısı okunamadı: ${e.runtimeType}');
    } finally {
      _registering = false;
      _notify();
    }
  }

  Future<void> sendVerification() async {
    await _auth().sendEmailVerification();
    _startCooldown();
  }

  /// Kullanıcıyı yeniler, jetonu tazeler ve doğrulanma sonucunu döner.
  Future<bool> checkVerified() async {
    final auth = _auth();
    await auth.reloadUser();
    final user = await auth.userChanges().first;
    return user?.emailVerified ?? false;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth().sendPasswordReset(email);

  /// Profil tamamlama: sunucu onayıyla tamamlanır.
  Future<void> createProfile(String name, RequestedRole? requestedRole) =>
      _profiles().create(
        AppUser(
          id: _currentUid(),
          displayName: name.trim(),
          role: UserRole.couple,
          requestedRole: requestedRole,
          active: true,
        ),
      );

  /// Ad güncelleme: sunucu onayıyla tamamlanır.
  Future<void> updateDisplayName(String name) =>
      _profiles().updateDisplayName(_currentUid(), name);

  Future<void> signOut() async {
    _session.detachProfile();
    await _auth().signOut();
  }

  @override
  void dispose() {
    _disposed = true;
    _cooldownTimer?.cancel();
    _session.removeListener(_onSession);
    super.dispose();
  }
}

final accountControllerProvider = Provider<AccountController>((ref) {
  final controller = AccountController(
    session: ref.watch(sessionProvider),
    auth: () => ref.read(authRepositoryProvider),
    profiles: () => ref.read(profileRepositoryProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});
