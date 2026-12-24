import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/model/enums.dart';
import 'budget_texts.dart';

/// Tek bir yazma işleminin durumu (O-5): sunucu onayında veya [ackTimeout]
/// dolunca [done] olur; hata olursa [error] dolar ve tekrar denenebilir.
/// İşlem sürerken ikinci çağrı yok sayılır.
class WriteViewModel extends ChangeNotifier {
  WriteViewModel({
    this.ackTimeout = const Duration(seconds: 10),
    this.errorText = writeErrorText,
  });

  final Duration ackTimeout;

  /// Hata metni; P-8.7 ve P-8.8 permissionDenied için kendi metnini verir.
  final String Function(Object error) errorText;

  bool _busy = false;
  bool _done = false;
  bool _disposed = false;
  Timer? _timer;
  String? error;

  bool get busy => _busy;
  bool get done => _done;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// [write] başlatılır; true dönerse işlem başlamıştır.
  bool run(Future<void> Function() write) {
    if (_busy || _done) return false;
    _busy = true;
    error = null;
    _notify();
    _timer?.cancel();
    _timer = Timer(ackTimeout, () {
      if (_done || !_busy) return;
      _done = true;
      _busy = false;
      _notify();
    });
    unawaited(_await(write));
    return true;
  }

  Future<void> _await(Future<void> Function() write) async {
    try {
      await write();
      if (!_done) _done = true;
    } catch (e) {
      if (!_done) error = errorText(e);
    } finally {
      _timer?.cancel();
      _busy = false;
      _notify();
    }
  }

  void clearError() {
    if (error == null) return;
    error = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

/// S08'in sayfaya özel süzgeci (P-6.6).
class BudgetFilter extends ValueNotifier<ServiceCategory?> {
  BudgetFilter() : super(null);

  /// Aynı kategoriye dokunmak süzgeci kaldırır.
  void toggle(ServiceCategory category) =>
      value = value == category ? null : category;

  void clear() => value = null;
}
