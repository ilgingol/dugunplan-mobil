import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';
import 'account_controller.dart';
import 'texts.dart';

enum VerifyAction { check, resend }

/// S03 durumu (P-3.10). Ekran kapandıktan sonra durum yazmaz.
class VerifyEmailViewModel extends ChangeNotifier {
  VerifyEmailViewModel(this._account);

  final AccountController _account;
  VerifyAction? _running;
  bool _silent = false;
  bool _disposed = false;
  String? error;
  String? note;

  VerifyAction? get running => _running;
  bool get busy => _running != null;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _start(VerifyAction action) {
    _running = action;
    error = note = null;
    _notify();
  }

  void _finish() {
    _running = null;
    _notify();
  }

  /// "Doğruladım": doğrulanmamışsa bilgi notu gösterir.
  Future<void> check() async {
    if (busy) return;
    _start(VerifyAction.check);
    try {
      final verified = await _account.checkVerified();
      if (!verified) note = AccountTexts.notVerified;
    } on AuthException catch (e) {
      error = authMessage(e.failure);
    } catch (_) {
      error = AccountTexts.unknown;
    } finally {
      _finish();
    }
  }

  /// Uygulama ön plana dönünce: not ve hata göstermez, düğmeleri kilitlemez.
  Future<void> silentCheck() async {
    if (busy || _silent) return;
    _silent = true;
    try {
      await _account.checkVerified();
    } catch (_) {
      // Sessiz denetim sonucu göstermez.
    } finally {
      _silent = false;
    }
  }

  Future<void> resend() async {
    if (busy || _account.resendCooldown > 0) return;
    _start(VerifyAction.resend);
    try {
      await _account.sendVerification();
      note = AccountTexts.verificationSent;
    } on AuthException catch (e) {
      error = authMessage(e.failure);
    } catch (_) {
      error = AccountTexts.unknown;
    } finally {
      _finish();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
