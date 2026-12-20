// P-3.4 — Auth oturumu değişmeden önce Firestore bağlantılarını kapat.
import 'dart:async';

class SessionStreams {
  static final _apps = <String, SessionStreams>{};
  static SessionStreams forApp(String name) =>
      _apps.putIfAbsent(name, SessionStreams.new);

  final _readers = <_Reader>{};
  final _cancelling = <Future<void>>{};
  bool _closing = false;

  Stream<T> watch<T>(Stream<T> Function() source) {
    return Stream<T>.multi((sink) {
      StreamSubscription<T>? subscription;
      late final _Reader reader;
      void finish() {
        _readers.remove(reader);
        sink.close();
      }

      void start() {
        if (sink.isClosed || !_readers.contains(reader)) return;
        subscription = source().listen(
          sink.add,
          onError: sink.addError,
          onDone: finish,
        );
      }

      Future<void> stop() async {
        final old = subscription;
        subscription = null;
        if (old == null) return;
        final pending = old.cancel();
        _cancelling.add(pending);
        try {
          await pending;
        } finally {
          _cancelling.remove(pending);
        }
      }

      reader = (start: start, stop: stop, finish: finish);
      _readers.add(reader);
      sink.onCancel = () {
        _readers.remove(reader);
        return stop();
      };
      if (!_closing) start();
    });
  }

  Future<void> signOut(Future<void> Function() action) async {
    if (_closing) throw StateError('Oturum kapatılıyor.');
    _closing = true;
    try {
      final current = _readers.toList();
      await Future.wait([..._cancelling, for (final r in current) r.stop()]);
      await action();
    } catch (_) {
      _closing = false;
      for (final r in _readers.toList()) {
        r.start();
      }
      rethrow;
    }
    for (final r in _readers.toList()) {
      r.finish();
    }
    _closing = false;
  }
}

typedef _Reader = ({
  void Function() start,
  Future<void> Function() stop,
  void Function() finish,
});
