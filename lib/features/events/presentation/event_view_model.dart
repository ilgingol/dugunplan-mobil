import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/event_repository.dart';
import 'event_texts.dart';

enum EventView { settings, info }

/// Düğün sayfasının belge durumu (P-4.6).
///
/// Görünüm ilk belgeye göre bir kez seçilir. Önbellekten gelen belge hemen
/// gösterilir. permission-denied, sunucudan "belge yok" veya 10 saniyede
/// belge gelmemesi [closed] yapar; network ve unknown hata görünümü verir.
class EventViewModel extends ChangeNotifier {
  EventViewModel(
    this._watch, {
    required this.owner,
    this.timeout = const Duration(seconds: 10),
  }) {
    _subscribe();
  }

  final Stream<EventSnapshot> Function() _watch;
  final bool owner;
  final Duration timeout;

  EventItem? _item;
  EventView? _view;
  EventFailure? _failure;
  bool _closed = false;
  StreamSubscription<EventSnapshot>? _sub;
  Timer? _timer;
  bool _disposed = false;

  EventItem? get item => _item;
  EventView? get view => _view;
  EventFailure? get failure => _failure;
  bool get closed => _closed;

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
    _view ??= owner && !item.event.archived
        ? EventView.settings
        : EventView.info;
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
