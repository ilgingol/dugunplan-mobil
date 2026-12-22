import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/profile_repository.dart';
import 'account_controller.dart';
import 'texts.dart';

/// S04 ad güncelleme durumu (P-3.11). Ekran kapandıktan sonra durum yazmaz.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._account, {this.ackTimeout});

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

  Future<void> save(String name) async {
    if (_busy) return;
    final op = ++_op;
    _busy = true;
    error = note = null;
    _notify();
    _timer?.cancel();
    _timer = Timer(ackTimeout ?? _account.ackTimeout, () {
      if (op != _op || !_busy) return;
      // Onay gelmedi: gösterge biter, düğme normal kurala döner.
      _busy = false;
      note = AccountTexts.notAcknowledged;
      _notify();
    });
    try {
      await _account.updateDisplayName(name);
      // Onay geç gelse de not "Adın güncellendi." olur.
      if (op == _op) note = AccountTexts.nameUpdated;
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
