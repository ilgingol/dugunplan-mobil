import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/event_repository.dart';
import 'event_texts.dart';

/// S05 ve S21 listesinin yükleme durumu (P-4.8, P-4.11).
///
/// Önbellekten gelen boş liste yükleniyor durumunu değiştirmez; önbellekten
/// gelen dolu liste hemen gösterilir. 10 saniyede sunucu yanıtı yoksa ve
/// gösterilen düğün yoksa network hatası verilir; sonradan gelen görüntü
/// hatanın yerini alır.
class EventsViewModel extends ChangeNotifier {
  EventsViewModel(this._watch, {this.timeout = const Duration(seconds: 10)}) {
    _subscribe();
  }

  final Stream<EventListSnapshot> Function() _watch;
  final Duration timeout;

  List<EventItem>? _items;
  EventFailure? _failure;
  bool _fromServer = false;
  StreamSubscription<EventListSnapshot>? _sub;
  Timer? _timer;
  bool _disposed = false;

  /// Yüklenmiş liste; yükleniyor veya hata durumunda null.
  List<EventItem>? get items => _items;
  EventFailure? get failure => _failure;
  bool get loading => _items == null && _failure == null;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _subscribe() {
    _sub?.cancel();
    _timer?.cancel();
    _items = null;
    _failure = null;
    _fromServer = false;
    _timer = Timer(timeout, _onTimeout);
    _sub = _watch().listen(_onSnapshot, onError: _onError);
  }

  void _onSnapshot(EventListSnapshot snapshot) {
    if (snapshot.isFromCache &&
        snapshot.items.isEmpty &&
        !_fromServer &&
        _items == null) {
      return;
    }
    if (!snapshot.isFromCache) {
      _fromServer = true;
      _timer?.cancel();
    }
    _items = snapshot.items;
    _failure = null;
    _notify();
  }

  void _onTimeout() {
    if (_fromServer || _items != null) return;
    _failure = EventFailure.network;
    _notify();
  }

  void _onError(Object error) {
    _timer?.cancel();
    _sub?.cancel();
    _sub = null;
    _items = null;
    _failure = failureOf(error);
    _notify();
  }

  /// "Tekrar dene": abonelik yeniden başlar, yükleniyor durumuna dönülür.
  void retry() {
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
