// P-3.4 — Çıkış öncesi dinleyici iptali.
// P-3.1, P-3.3 — İzlenebilirlik eşleştirmesi (20.12.2026).
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/data/session_streams.dart';
import '../domain/account.dart';

class FirebaseAccount implements Account {
  FirebaseAccount(this._auth);
  final FirebaseAuth _auth;
  @override
  Stream<Identity?> watch() =>
      _auth.userChanges().asyncMap<Identity?>((u) async {
        if (u == null) return null;
        if (u.emailVerified &&
            (await u.getIdTokenResult()).claims?['email_verified'] != true) {
          await u.getIdToken(true);
        }
        if (_auth.currentUser?.uid != u.uid) return null;
        return (uid: u.uid, email: u.email ?? '', verified: u.emailVerified);
      }).distinct();

  Future<void> _call(Future<void> Function() operation) async {
    try {
      await operation();
    } on FirebaseAuthException catch (e) {
      throw AccountFailure(switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'E-posta veya şifre hatalı.',
        'email-already-in-use' =>
          'Bu e-posta zaten kayıtlı. Giriş yapmayı dene.',
        'weak-password' => 'Daha güçlü bir şifre seç.',
        'user-disabled' => 'Hesabın devre dışı bırakılmış.',
        'too-many-requests' => 'Çok fazla deneme yapıldı. Biraz bekle.',
        'network-request-failed' => 'İnternet bağlantını kontrol et.',
        _ => 'İşlem tamamlanamadı. Tekrar dene.',
      });
    }
  }

  @override
  Future<void> login(String email, String password) => _call(() async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  });
  @override
  Future<Identity> register(String email, String password) async {
    late User user;
    await _call(() async {
      user = (await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      )).user!;
    });
    return (uid: user.uid, email: user.email!, verified: user.emailVerified);
  }

  @override
  Future<void> reset(String email) => _call(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  });
  @override
  Future<void> refresh() => _call(() async {
    await _auth.currentUser?.reload();
    if (_auth.currentUser?.emailVerified != true) {
      throw const AccountFailure(
        'Doğrulama henüz görünmüyor. E-postandaki bağlantıyı açıp yeniden dene.',
      );
    }
  });
  @override
  Future<void> resend() =>
      _call(() => _auth.currentUser!.sendEmailVerification());
  @override
  Future<void> logout() =>
      _call(() => SessionStreams.forApp(_auth.app.name).signOut(_auth.signOut));
}
