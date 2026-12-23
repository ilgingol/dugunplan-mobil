import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/event_repository.dart';
import 'event_texts.dart';

/// Düğün sayfasının belge durumu (P-4.6, P-5.5).
///
/// Önbellekten gelen belge hemen gösterilir. permission-denied, sunucudan
/// "belge yok" veya 10 saniyede belge gelmemesi [closed] yapar; network ve
/// unknown hata görünümü verir. Ayarlar sayfasında ilk belge arşivliyse
/// [toPlan] olur ve sayfa S07'ye döner.
class EventViewModel extends ChangeNotifier {
  EventViewModel(
    this._watch, {
    this.settings = false,
    this.timeout = const Duration(seconds: 10),
  }) {
    _subscribe();
  }

  final Stream<EventSnapshot> Function() _watch;

  /// /dugunler/:id/ayarlar ise true.
  final bool settings;
  final Duration timeout;

  EventItem? _item;
  EventFailure? _failure;
  bool _closed = false;
  bool _toPlan = false;
  StreamSubscription<EventSnapshot>? _sub;
  Timer? _timer;
  bool _disposed = false;

  EventItem? get item => _item;
  EventFailure? get failure => _failure;
  bool get closed => _closed;

  /// Ayarlar sayfası açılırken düğün zaten arşivliydi.
  bool get toPlan => _toPlan;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _subscribe() {
    _sub?.cancel();
    _timer?.cancel();
    _failure = null;
    if (_item == null) _timer = Timer(timeout, _close);
    _sub = _watch().listen(_onSnapshot, onError: _onError);
  }

  void _onSnapshot(EventSnapshot snapshot) {
    final item = snapshot.item;
    if (item == null) {
      // Önbellekten gelen "belge yok" kesin bilgi sayılmaz.
      if (!snapshot.isFromCache) _close();
      return;
    }
    _timer?.cancel();
    if (settings && _item == null && item.event.archived) {
      _toPlan = true;
      _sub?.cancel();
      _sub = null;
    }
    _item = item;
    _failure = null;
    _notify();
  }

  void _onError(Object error) {
    final failure = failureOf(error);
    if (failure == EventFailure.permissionDenied) {
      _close();
      return;
    }
    _timer?.cancel();
    _sub?.cancel();
    _sub = null;
    _failure = failure;
    _notify();
  }

  void _close() {
    if (_closed) return;
    _closed = true;
    _timer?.cancel();
    _sub?.cancel();
    _sub = null;
    _notify();
  }

  /// "Tekrar dene": abonelik yeniden başlar.
  void retry() {
    if (_closed) return;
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
