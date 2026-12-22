import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';
import 'account_controller.dart';
import 'texts.dart';

/// S01 durumu (P-3.8). Ekran kapandıktan sonra durum yazmaz.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._account);

  final AccountController _account;
  bool _busy = false;
  AuthFailure? _failure;
  bool _disposed = false;

  bool get busy => _busy;
  String? get error => _failure == null ? null : authMessage(_failure!);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Şifre alanının temizlenmesi gerekiyorsa true döner.
  Future<bool> signIn(String email, String password) async {
    if (_busy) return false;
    _busy = true;
    _failure = null;
    _notify();
    try {
      await _account.signIn(email, password);
      return false;
    } on AuthException catch (e) {
      _failure = e.failure;
      return e.failure == AuthFailure.invalidCredentials;
    } catch (_) {
      _failure = AuthFailure.unknown;
      return false;
    } finally {
      _busy = false;
      _notify();
    }
  }

  void clearMessage() {
    if (_failure == null) return;
    _failure = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
