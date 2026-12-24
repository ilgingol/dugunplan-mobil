import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/account/domain/app_user.dart';
import '../features/account/presentation/account_controller.dart';
import '../features/account/presentation/account_status_view.dart';
import '../features/account/presentation/login_screen.dart';
import '../features/account/presentation/profile_screen.dart';
import '../features/account/presentation/register_screen.dart';
import '../features/account/presentation/verify_email_screen.dart';
import '../features/budget/presentation/budget_screen.dart';
import '../features/budget/presentation/expense_form_screen.dart';
import '../features/events/presentation/event_form_screen.dart';
import '../features/events/presentation/event_screen.dart';
import '../features/events/presentation/events_screen.dart';
import '../features/events/presentation/organizer_panel_screen.dart';
import '../features/guests/presentation/guest_form_screen.dart';
import '../features/guests/presentation/guests_screen.dart';
import '../features/seating/presentation/seating_screen.dart';
import '../features/seating/presentation/table_form_screen.dart';
import 'app.dart';
import 'session.dart';

/// P-3.5, P-4.6, P-5.5 ve P-6.4 yolları.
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

  // P-6.4
  static String budget(String id) => '$events/$id/butce';
  static String newExpense(String id) => '$events/$id/butce/yeni';
  static String expense(String id, String expenseId) =>
      '$events/$id/butce/$expenseId';
  static String organizerBudget(String id) => '$organizer/$id/butce';
  static String organizerNewExpense(String id) => '$organizer/$id/butce/yeni';
  static String organizerExpense(String id, String expenseId) =>
      '$organizer/$id/butce/$expenseId';

  // P-7.4
  static String guests(String id) => '$events/$id/davetliler';
  static String newGuest(String id) => '$events/$id/davetliler/yeni';
  static String guest(String id, String guestId) =>
      '$events/$id/davetliler/$guestId';
  static String organizerGuests(String id) => '$organizer/$id/davetliler';
  static String organizerNewGuest(String id) =>
      '$organizer/$id/davetliler/yeni';
  static String organizerGuest(String id, String guestId) =>
      '$organizer/$id/davetliler/$guestId';

  // P-8.4
  static String seating(String id) => '$events/$id/masalar';
  static String newTable(String id) => '$events/$id/masalar/yeni';
  static String table(String id, String tableId) =>
      '$events/$id/masalar/$tableId';
  static String organizerSeating(String id) => '$organizer/$id/masalar';
  static String organizerNewTable(String id) => '$organizer/$id/masalar/yeni';
  static String organizerTable(String id, String tableId) =>
      '$organizer/$id/masalar/$tableId';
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

bool _isSegment(String s) => s.isNotEmpty && !s.contains('/');

/// [location] "[base]/:id/[segment]", "[base]/:id/[segment]/yeni" veya
/// "[base]/:id/[segment]/:altId" desenine uyuyor mu (P-6.4, P-7.4).
bool _isSection(String location, String base, String segment) {
  if (!location.startsWith('$base/')) return false;
  final parts = location.substring(base.length + 1).split('/');
  if (parts.length < 2 || parts.length > 3) return false;
  if (!_isSegment(parts[0]) || parts[1] != segment) return false;
  return parts.length == 2 || _isSegment(parts[2]);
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
            _isSettings(location) ||
            _isSection(location, Paths.events, 'butce') ||
            _isSection(location, Paths.events, 'davetliler') ||
            _isSection(location, Paths.events, 'masalar'),
      UserRole.organizer =>
        location == Paths.organizer ||
            location == Paths.profile ||
            _isDetail(location, Paths.organizer) ||
            _isSection(location, Paths.organizer, 'butce') ||
            _isSection(location, Paths.organizer, 'davetliler') ||
            _isSection(location, Paths.organizer, 'masalar'),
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

/// Tam ekran form sayfası (P-6.4); animasyon azaltmada geçişsizdir.
Page<void> _dialog(BuildContext context, GoRouterState state, Widget child) =>
    MediaQuery.disableAnimationsOf(context)
    ? _still(state, child)
    : MaterialPage<void>(
        key: state.pageKey,
        fullscreenDialog: true,
        child: child,
      );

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
      ..._budgetRoutes(Paths.events),
      ..._guestRoutes(Paths.events),
      ..._seatingRoutes(Paths.events),
      GoRoute(
        path: Paths.organizer,
        pageBuilder: (context, state) =>
            _still(state, const OrganizerPanelScreen()),
      ),
      ..._budgetRoutes(Paths.organizer),
      ..._guestRoutes(Paths.organizer),
      ..._seatingRoutes(Paths.organizer),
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

  /// S08 ve S09 (P-6.4): üst düzey rotalar; 'yeni', ':expenseId'den önce.
  List<GoRoute> _budgetRoutes(String base) => [
    GoRoute(
      path: '$base/:id/butce',
      pageBuilder: (context, state) => _pushed(
        context,
        state,
        BudgetScreen(eventId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '$base/:id/butce/yeni',
      pageBuilder: (context, state) => _dialog(
        context,
        state,
        ExpenseFormScreen(eventId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '$base/:id/butce/:expenseId',
      pageBuilder: (context, state) => _dialog(
        context,
        state,
        ExpenseFormScreen(
          eventId: state.pathParameters['id']!,
          expenseId: state.pathParameters['expenseId'],
        ),
      ),
    ),
  ];

  /// S10 ve S11 (P-7.4): üst düzey rotalar; 'yeni', ':guestId'den önce.
  List<GoRoute> _guestRoutes(String base) => [
    GoRoute(
      path: '$base/:id/davetliler',
      pageBuilder: (context, state) => _pushed(
        context,
        state,
        GuestsScreen(eventId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '$base/:id/davetliler/yeni',
      pageBuilder: (context, state) => _dialog(
        context,
        state,
        GuestFormScreen(eventId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '$base/:id/davetliler/:guestId',
      pageBuilder: (context, state) => _dialog(
        context,
        state,
        GuestFormScreen(
          eventId: state.pathParameters['id']!,
          guestId: state.pathParameters['guestId'],
        ),
      ),
    ),
  ];

  /// S12 ve masa formu (P-8.4): üst düzey rotalar; 'yeni', ':tableId'den
  /// önce.
  List<GoRoute> _seatingRoutes(String base) => [
    GoRoute(
      path: '$base/:id/masalar',
      pageBuilder: (context, state) => _pushed(
        context,
        state,
        SeatingScreen(eventId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '$base/:id/masalar/yeni',
      pageBuilder: (context, state) => _dialog(
        context,
        state,
        TableFormScreen(eventId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '$base/:id/masalar/:tableId',
      pageBuilder: (context, state) => _dialog(
        context,
        state,
        TableFormScreen(
          eventId: state.pathParameters['id']!,
          tableId: state.pathParameters['tableId'],
        ),
      ),
    ),
  ];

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
