import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/account/presentation/account_controller.dart';
import '../features/account/presentation/account_status_view.dart';
import '../features/account/presentation/login_screen.dart';
import '../features/account/presentation/profile_screen.dart';
import '../features/account/presentation/register_screen.dart';
import '../features/account/presentation/verify_email_screen.dart';
import 'app.dart';
import 'session.dart';

/// P-3.5 yolları.
abstract final class Paths {
  static const opening = '/';
  static const login = '/giris';
  static const register = '/kayit';
  static const verify = '/dogrulama';
  static const status = '/durum';
  static const profile = '/profil';
}

/// P-3.5 yönlendirme tablosu. Konum izinliyse null, değilse hedef yol.
String? redirectFor(
  SessionStatus status, {
  required bool registering,
  required String location,
}) {
  final (allowed, target) = switch (status) {
    SessionStatus.starting ||
    SessionStatus.profileLoading ||
    SessionStatus.firebaseFailed => (const {Paths.opening}, Paths.opening),
    SessionStatus.signedOut => (
      const {Paths.login, Paths.register},
      Paths.login,
    ),
    SessionStatus.unverified when registering => (
      const {Paths.register},
      Paths.register,
    ),
    SessionStatus.unverified => (const {Paths.verify}, Paths.verify),
    SessionStatus.profileMissing ||
    SessionStatus.inactive ||
    SessionStatus.profileError => (const {Paths.status}, Paths.status),
    SessionStatus.active => (const {Paths.profile}, Paths.profile),
  };
  return allowed.contains(location) ? null : target;
}

/// Durum kaynaklı sayfalar geçişsizdir.
Page<void> _still(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

/// Uygulamanın yönlendiricisi ve onu uyaran kapı.
///
/// go_router her yenilemede yığını yeniden kurar ve push ile açılmış S02'yi
/// düşürür. Bu yüzden yönlendirici yalnız mevcut sayfa artık izinli
/// değilse uyarılır; ör. kayıt sürerken S02 açık ve aynı kalır.
class AppRouter {
  AppRouter(this._session, this._account) {
    config = _build();
    _session.addListener(_check);
    _account.addListener(_check);
  }

  final SessionController _session;
  final AccountController _account;
  final _gate = _Gate();
  late final GoRouter config;

  String? _target(String location) => redirectFor(
    _session.state.status,
    registering: _account.registering,
    location: location,
  );

  void _check() {
    final matches = config.routerDelegate.currentConfiguration.matches;
    final location = matches.isEmpty ? '' : matches.last.matchedLocation;
    if (_target(location) != null) _gate.ping();
  }

  GoRouter _build() => GoRouter(
    initialLocation: Paths.opening,
    refreshListenable: _gate,
    redirect: (context, state) => _target(state.matchedLocation),
    // Bilinmeyen yol tabloya göre yönlendirilir.
    onException: (context, state, router) =>
        router.go(_target(state.uri.path) ?? Paths.opening),
    routes: [
      GoRoute(
        path: Paths.opening,
        pageBuilder: (context, state) => _still(state, const OpeningRoute()),
      ),
      GoRoute(
        path: Paths.login,
        pageBuilder: (context, state) => _still(state, const LoginScreen()),
      ),
      GoRoute(
        path: Paths.register,
        // S01'den push ile varsayılan geçiş; animasyon azaltmada geçişsiz.
        pageBuilder: (context, state) => MediaQuery.disableAnimationsOf(context)
            ? _still(state, const RegisterScreen())
            : MaterialPage<void>(
                key: state.pageKey,
                child: const RegisterScreen(),
              ),
      ),
      GoRoute(
        path: Paths.verify,
        pageBuilder: (context, state) =>
            _still(state, const VerifyEmailScreen()),
      ),
      GoRoute(
        path: Paths.status,
        pageBuilder: (context, state) =>
            _still(state, const AccountStatusView()),
      ),
      GoRoute(
        path: Paths.profile,
        pageBuilder: (context, state) => _still(state, const ProfileScreen()),
      ),
    ],
  );

  void dispose() {
    _session.removeListener(_check);
    _account.removeListener(_check);
    _gate.dispose();
    config.dispose();
  }
}

class _Gate extends ChangeNotifier {
  void ping() => notifyListeners();
}
