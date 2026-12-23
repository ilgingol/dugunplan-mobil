import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/account/domain/app_user.dart';
import '../features/account/presentation/account_controller.dart';
import '../features/account/presentation/account_status_view.dart';
import '../features/account/presentation/login_screen.dart';
import '../features/account/presentation/profile_screen.dart';
import '../features/account/presentation/register_screen.dart';
import '../features/account/presentation/verify_email_screen.dart';
import '../features/events/presentation/event_form_screen.dart';
import '../features/events/presentation/event_screen.dart';
import '../features/events/presentation/events_screen.dart';
import '../features/events/presentation/organizer_panel_screen.dart';
import 'app.dart';
import 'session.dart';

/// P-3.5, P-4.6 ve P-5.5 yolları.
abstract final class Paths {
  static const opening = '/';
  static const login = '/giris';
  static const register = '/kayit';
  static const verify = '/dogrulama';
  static const status = '/durum';
  static const profile = '/profil';
  static const events = '/dugunler';
  static const newEvent = '/dugunler/yeni';
  static const organizer = '/organizator';

  static String event(String id) => '$events/$id';
  static String eventSettings(String id) => '$events/$id/ayarlar';
  static String organizerEvent(String id) => '$organizer/$id';
}

/// Rolün başlangıç sayfası (P-4.6).
String startPathOf(UserRole? role) => switch (role) {
  UserRole.couple => Paths.events,
  UserRole.organizer => Paths.organizer,
  _ => Paths.profile,
};

/// [location] "[base]/:id" desenine uyuyor mu; :id boş olamaz ve / içermez.
bool _isDetail(String location, String base) {
  if (!location.startsWith('$base/')) return false;
  final id = location.substring(base.length + 1);
  return id.isNotEmpty && !id.contains('/');
}

/// [location] "/dugunler/:id/ayarlar" desenine uyuyor mu (P-5.5).
bool _isSettings(String location) {
  const suffix = '/ayarlar';
  if (!location.endsWith(suffix)) return false;
  return _isDetail(
    location.substring(0, location.length - suffix.length),
    Paths.events,
  );
}

/// P-3.5 tablosu; active satırı P-4.6'da role göre ayrılır. Konum izinliyse
/// null, değilse hedef yol. role null ise vendor ve admin satırı uygulanır.
String? redirectFor(
  SessionStatus status, {
  required bool registering,
  required String location,
  UserRole? role,
}) {
  if (status == SessionStatus.active) {
    final allowed = switch (role) {
      UserRole.couple =>
        location == Paths.events ||
            location == Paths.profile ||
            _isDetail(location, Paths.events) ||
            _isSettings(location),
      UserRole.organizer =>
        location == Paths.organizer ||
            location == Paths.profile ||
            _isDetail(location, Paths.organizer),
      _ => location == Paths.profile,
    };
    return allowed ? null : startPathOf(role);
  }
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

/// push ile açılan sayfalar varsayılan geçişlidir; animasyon azaltmada
/// geçişsizdir.
Page<void> _pushed(BuildContext context, GoRouterState state, Widget child) =>
    MediaQuery.disableAnimationsOf(context)
    ? _still(state, child)
    : MaterialPage<void>(key: state.pageKey, child: child);

/// Uygulamanın yönlendiricisi ve onu uyaran kapı.
///
/// go_router her yenilemede yığını yeniden kurar ve push ile açılmış S02'yi
/// düşürür. Bu yüzden yönlendirici yalnız mevcut sayfa artık izinli
/// değilse uyarılır; ör. kayıt sürerken S02 açık ve aynı kalır.
///
/// P-4.6: son active roldeki değişimde yeni rolün başlangıç sayfası go ile
/// açılır; yığında yalnız o sayfa kalır.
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

  /// En son active durumdaki rol; active dışında null.
  UserRole? _role;

  UserRole? get _shownRole => _session.state.shown?.role;

  String? _target(String location) => redirectFor(
    _session.state.status,
    registering: _account.registering,
    location: location,
    role: _shownRole,
  );

  void _check() {
    if (_session.state.status == SessionStatus.active) {
      final role = _shownRole;
      final kept = _role;
      _role = role;
      if (kept != null && role != kept) {
        config.go(startPathOf(role));
        return;
      }
    } else {
      _role = null;
    }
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
        pageBuilder: (context, state) =>
            _pushed(context, state, const RegisterScreen()),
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
        // Çift ve organizatör S04'ü baş harf düğmesinden push ile açar;
        // tedarikçi ve yönetici için başlangıç sayfasıdır.
        pageBuilder: (context, state) => switch (_shownRole) {
          UserRole.couple ||
          UserRole.organizer => _pushed(context, state, const ProfileScreen()),
          _ => _still(state, const ProfileScreen()),
        },
      ),
      GoRoute(
        path: Paths.events,
        pageBuilder: (context, state) => _still(state, const EventsScreen()),
      ),
      // '/dugunler/yeni', '/dugunler/:id' deseninden önce tanımlanır.
      GoRoute(
        path: Paths.newEvent,
        pageBuilder: (context, state) =>
            _pushed(context, state, const EventFormScreen()),
      ),
      GoRoute(
        path: '${Paths.events}/:id',
        pageBuilder: (context, state) => _pushed(
          context,
          state,
          EventScreen(eventId: state.pathParameters['id']!, owner: true),
        ),
      ),
      // Üst düzey rota; S07'deki dişliden push ile açılır (P-5.5).
      GoRoute(
        path: '${Paths.events}/:id/ayarlar',
        pageBuilder: (context, state) => _pushed(
          context,
          state,
          EventScreen(
            eventId: state.pathParameters['id']!,
            owner: true,
            settings: true,
          ),
        ),
      ),
      GoRoute(
        path: Paths.organizer,
        pageBuilder: (context, state) =>
            _still(state, const OrganizerPanelScreen()),
      ),
      GoRoute(
        path: '${Paths.organizer}/:id',
        pageBuilder: (context, state) => _pushed(
          context,
          state,
          EventScreen(eventId: state.pathParameters['id']!, owner: false),
        ),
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
