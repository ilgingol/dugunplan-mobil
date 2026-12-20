// P-3.4, AC-3.4 — Oturum değişimi ve canlı sorgular.
import 'dart:async';

import 'package:dugunplan/core/data/session_streams.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AC-3.4 İptal bitmeden çıkış başlamaz, geç okuma başlatılmaz', () async {
    final scope = SessionStreams();
    final barrier = Completer<void>();
    final events = StreamController<int>(onCancel: () => barrier.future);
    final done = scope.watch(() => events.stream).drain<void>();
    var signedOut = false;
    final exit = scope.signOut(() async {
      signedOut = true;
    });
    var lateReads = 0;
    final lateDone = scope.watch(() {
      lateReads++;
      return Stream.value(1);
    }).drain<void>();
    await Future<void>.delayed(Duration.zero);
    expect(signedOut, isFalse);
    expect(events.hasListener, isFalse);
    barrier.complete();
    await Future.wait([exit, done, lateDone]);
    expect(lateReads, 0);
    expect(signedOut, isTrue);
    await events.close();
  });
  test(
    'AC-3.4 Başarısız çıkışta akış yeniden açılır ve yetki hatası görünür',
    () async {
      final scope = SessionStreams();
      final events = StreamController<int>.broadcast();
      final values = <int>[];
      final errors = <Object>[];
      final sub = scope
          .watch(() => events.stream)
          .listen(values.add, onError: errors.add);
      await expectLater(
        scope.signOut(() async {
          throw StateError('offline');
        }),
        throwsStateError,
      );
      events.add(42);
      events.addError(StateError('permission-denied'));
      await Future<void>.delayed(Duration.zero);
      expect(values, [42]);
      expect(errors.single, isA<StateError>());
      await sub.cancel();
      expect(events.hasListener, isFalse);
      await events.close();
    },
  );
  test('AC-3.4 Eski oturum yeni hesabın olaylarını alamaz', () async {
    final a = SessionStreams.forApp('a'), b = SessionStreams.forApp('b');
    final events = StreamController<int>.broadcast();
    final old = a.watch(() => events.stream).toList();
    final other = b.watch(() => events.stream).toList();
    events.add(1);
    await Future<void>.delayed(Duration.zero);
    await a.signOut(() async {});
    final fresh = a.watch(() => events.stream).toList();
    events.add(2);
    await events.close();
    expect(await old, [1]);
    expect(await other, [1, 2]);
    expect(await fresh, [2]);
  });
  test('AC-3.4 Çıkış daha önce başlatılan iptali de bekler', () async {
    final scope = SessionStreams();
    final barrier = Completer<void>();
    final events = StreamController<int>(onCancel: () => barrier.future);
    final sub = scope.watch(() => events.stream).listen((_) {});
    final pending = sub.cancel();
    bool called = false;
    final exit = scope.signOut(() async {
      called = true;
    });
    await Future<void>.delayed(Duration.zero);
    expect(called, isFalse);
    barrier.complete();
    await Future.wait([pending, exit]);
    await events.close();
  });
}
