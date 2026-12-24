import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/model/synced.dart';
import '../domain/expense.dart';

/// S09 düzenlemede giderin bulunması (P-6.8).
///
/// Gideri içeren görüntü (önbellekten de olsa) beklemeden kullanılır.
/// Sunucu görüntüsünde gider yoksa veya [timeout] içinde bulunamazsa
/// [gone] olur. Gider bulunmadan gelen akış hatası [failure] verir; gider
/// bulunduktan sonraki hatalar yok sayılır.
class ExpenseLookup extends ChangeNotifier {
  ExpenseLookup(
    this._watch,
    this.expenseId, {
    this.timeout = const Duration(seconds: 10),
  }) {
    _subscribe();
  }

  final Stream<SyncedList<Expense>> Function() _watch;
  final String expenseId;
  final Duration timeout;

  Expense? _found;
  Expense? _latest;
  DataFailure? _failure;
  bool _gone = false;
  bool _disposed = false;

  /// true iken "sunucuda yok" sayfayı kapatmaz (sayfanın kendi silmesi).
  bool holdGone = false;
  StreamSubscription<SyncedList<Expense>>? _sub;
  Timer? _timer;

  /// İlk bulunan değer; alanlar bununla bir kez dolar.
  Expense? get found => _found;

  /// Son görüntüdeki değer; Kaydet bununla karşılaştırır.
  Expense? get latest => _latest;
  DataFailure? get failure => _failure;
  bool get gone => _gone;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _subscribe() {
    _sub?.cancel();
    _timer?.cancel();
    _failure = null;
    if (_found == null) _timer = Timer(timeout, _close);
    _sub = _watch().listen(_onValue, onError: _onError);
  }

  void _onValue(SyncedList<Expense> list) {
    final match = list.items
        .where((e) => e.value.id == expenseId)
        .map((e) => e.value)
        .firstOrNull;
    if (match == null) {
      if (!list.isFromCache && !holdGone) _close();
      return;
    }
    _timer?.cancel();
    _found ??= match;
    _latest = match;
    _failure = null;
    _notify();
  }

  void _onError(Object error) {
    if (_found != null) return;
    _timer?.cancel();
    _sub?.cancel();
    _sub = null;
    _failure = error is DataException ? error.failure : DataFailure.unknown;
    _notify();
  }

  void _close() {
    if (_gone) return;
    _gone = true;
    _timer?.cancel();
    _sub?.cancel();
    _sub = null;
    _notify();
  }

  /// "Tekrar dene": abonelik ve 10 saniyelik süre yeniden başlar.
  void retry() {
    if (_gone) return;
    _subscribe();
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _sub?.cancel();
    super.dispose();
  }
}
