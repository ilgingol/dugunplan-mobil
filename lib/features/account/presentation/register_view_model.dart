import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/account_rules.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import '../domain/profile_repository.dart';
import 'account_controller.dart';
import 'texts.dart';

/// S02 durumu (P-3.9). Ekran kapandıktan sonra durum yazmaz.
class RegisterViewModel extends ChangeNotifier {
  RegisterViewModel(this._account);

  final AccountController _account;
  bool _busy = false;
  bool _disposed = false;
  String? error;
  String? emailError;
  String? passwordError;

  bool get busy => _busy;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    RequestedRole? requestedRole,
  }) async {
    if (_busy) return;
    _busy = true;
    error = emailError = passwordError = null;
    _notify();
    try {
      await _account.register(
        name: name,
        email: email,
        password: password,
        requestedRole: requestedRole,
      );
    } on AuthException catch (e) {
      switch (e.failure) {
        case AuthFailure.invalidEmail:
          emailError = 'Geçerli bir e-posta adresi yaz.';
        case AuthFailure.weakPassword:
          passwordError = newPasswordError('');
        case AuthFailure.emailInUse:
          error = AccountTexts.emailInUse;
        default:
          error = authMessage(e.failure);
      }
    } catch (_) {
      error = AccountTexts.unknown;
    } finally {
      _busy = false;
      _notify();
    }
  }

  void clearEmail() {
    if (error == null && emailError == null) return;
    error = emailError = null;
    _notify();
  }

  void clearPassword() {
    if (error == null && passwordError == null) return;
    error = passwordError = null;
    _notify();
  }

  void clearMessage() {
    if (error == null) return;
    error = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Profil tamamlama durumu (P-3.9).
class ProfileCompletionViewModel extends ChangeNotifier {
  ProfileCompletionViewModel(this._account, {this.ackTimeout});

  final AccountController _account;
  final Duration? ackTimeout;
  bool _busy = false;
  bool _disposed = false;
  Timer? _timer;
  int _op = 0;
  String? error;
  String? note;

  bool get busy => _busy;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> create(String name, RequestedRole? requestedRole) async {
    if (_busy) return;
    final op = ++_op;
    _busy = true;
    error = note = null;
    _notify();
    _timer?.cancel();
    _timer = Timer(ackTimeout ?? _account.ackTimeout, () {
      if (op != _op || !_busy) return;
      _busy = false;
      note = AccountTexts.notAcknowledged;
      _notify();
    });
    try {
      await _account.createProfile(name, requestedRole);
    } on ProfileException catch (e) {
      if (op == _op) {
        note = null;
        error = profileMessage(e.failure);
      }
    } catch (_) {
      if (op == _op) {
        note = null;
        error = AccountTexts.unknown;
      }
    } finally {
      if (op == _op) {
        _timer?.cancel();
        _busy = false;
        _notify();
      }
    }
  }

  void clearMessage() {
    if (error == null && note == null) return;
    error = note = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
