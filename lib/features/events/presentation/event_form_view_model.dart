import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/event_repository.dart';
import '../domain/wedding_event.dart';
import 'event_texts.dart';

/// S06 yeni düğün gönderimi (P-4.9). Sunucu onayında veya 10 saniye sonra
/// [done] olur ve sayfa kapanır.
class EventFormViewModel extends ChangeNotifier {
  EventFormViewModel(
    this._repository, {
    this.ackTimeout = const Duration(seconds: 10),
  });

  final EventRepository Function() _repository;
  final Duration ackTimeout;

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

  String newId() => _repository().newId();

  Future<void> create(WeddingEvent event) async {
    if (_busy || _done) return;
    _busy = true;
    error = null;
    _notify();
    _timer?.cancel();
    _timer = Timer(ackTimeout, () {
      if (_done || !_busy) return;
      _done = true;
      _notify();
    });
    try {
      await _repository().create(event);
      _done = true;
    } catch (e) {
      if (!_done) error = eventMessage(failureOf(e));
    } finally {
      _timer?.cancel();
      _busy = false;
      _notify();
    }
  }

  void clearMessage() {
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
