import 'dart:async';

import 'package:dugunplan/app/app.dart';
import 'package:dugunplan/app/bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AC-2.4 başarılı başlatma ready durumuna geçer', () async {
    final bootstrap = FirebaseBootstrap(initializer: () async {});
    expect(bootstrap.value, FirebaseStatus.starting);
    await bootstrap.start();
    expect(bootstrap.value, FirebaseStatus.ready);
  });

  test('AC-2.4 başlatma hatası failed durumu olarak okunur', () async {
    final bootstrap = FirebaseBootstrap(
      initializer: () async => throw StateError('bağlantı yok'),
    );
    await bootstrap.start();
    expect(bootstrap.value, FirebaseStatus.failed);
  });

  test('AC-2.4 başlatma birden çok çağrıda bir kez yapılır', () async {
    var calls = 0;
    final bootstrap = FirebaseBootstrap(initializer: () async => calls++);
    await Future.wait([bootstrap.start(), bootstrap.start()]);
    await bootstrap.start();
    expect(calls, 1);
  });

  testWidgets('AC-2.4 açılış ekranı Firebase sonucunu beklemez', (
    tester,
  ) async {
    final pending = Completer<void>();
    final bootstrap = FirebaseBootstrap(initializer: () => pending.future);
    unawaited(bootstrap.start());
    await tester.pumpWidget(const DugunPlanApp());
    await tester.pumpAndSettle();
    expect(bootstrap.value, FirebaseStatus.starting);
    expect(find.text('DüğünPlan'), findsOneWidget);
    expect(
      find.text('Düğün hazırlıklarını tek yerden planla.'),
      findsOneWidget,
    );
    pending.complete();
    await tester.pump();
    expect(bootstrap.value, FirebaseStatus.ready);
    expect(find.byType(DugunPlanApp), findsOneWidget);
  });
}
