import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';

/// FirebaseAuth ile AuthRepository (P-3.4).
///
/// Firebase, reload() bitince yeni kullanıcıyı kimlik jetonu tazelenmeden
/// yayar. Güvenlik kuralları email_verified değerini jetondan okuduğu için
/// reloadUser sürerken gelen olaylar tutulur ve jeton tazelendikten sonra
/// son hâliyle yayılır.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth) {
    _source = _auth.userChanges().listen(_onUser);
  }

  final FirebaseAuth _auth;
  late final StreamSubscription<User?> _source;
  final _out = StreamController<AuthUser?>.broadcast();
  AuthUser? _last;
  bool _hasLast = false;
  int _holds = 0;
  bool _held = false;

  void _onUser(User? user) {
    _last = user == null ? null : _map(user);
    _hasLast = true;
    if (_holds > 0) {
      _held = true;
    } else {
      _out.add(_last);
    }
  }

  static AuthUser _map(User user) => AuthUser(
    uid: user.uid,
    email: user.email ?? '',
    emailVerified: user.emailVerified,
    displayName: user.displayName,
  );

  @override
  Stream<AuthUser?> userChanges() async* {
    if (_hasLast) yield _last;
    yield* _out.stream;
  }

  Future<T> _guard<T>(
    Future<T> Function() action, {
    bool registering = false,
  }) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      debugPrint('Kimlik işlemi başarısız: ${e.code}');
      throw AuthException(authFailureOf(e.code, registering: registering));
    } on AuthException {
      rethrow;
    } catch (e) {
      debugPrint('Kimlik işlemi başarısız: ${e.runtimeType}');
      throw const AuthException(AuthFailure.unknown);
    }
  }

  User _current() {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException(AuthFailure.unknown);
    return user;
  }

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  @override
  Future<void> register(String email, String password, String displayName) =>
      _guard(() async {
        final result = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        try {
          await result.user?.updateDisplayName(displayName.trim());
        } catch (e) {
          // P-3.9: ad yazımı başarısız olursa yok sayılır.
          debugPrint('Kullanıcı adı yazılamadı: ${e.runtimeType}');
        }
      }, registering: true);

  @override
  Future<void> sendEmailVerification() =>
      _guard(() => _current().sendEmailVerification());

  @override
  Future<void> reloadUser() => _guard(() async {
    final user = _current();
    _holds++;
    try {
      await user.reload();
      await _auth.currentUser?.getIdToken(true);
    } finally {
      _holds--;
      if (_holds == 0 && _held) {
        _held = false;
        final current = _auth.currentUser;
        _last = current == null ? null : _map(current);
        _out.add(_last);
      }
    }
  });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> signOut() => _guard(() => _auth.signOut());

  void dispose() {
    _source.cancel();
    _out.close();
  }
}
