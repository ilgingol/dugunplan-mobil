import 'dart:async';

import 'package:dugunplan/app/app.dart';
import 'package:dugunplan/app/bootstrap.dart';
import 'package:dugunplan/app/coast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _caption = 'Düğün hazırlıklarını tek yerden planla.';

void expectOpeningOnce() {
  expect(find.text('DüğünPlan'), findsOneWidget);
  expect(find.text(_caption), findsOneWidget);
  expect(
    find.byWidgetPredicate((w) => w is CustomPaint && w.painter is Coast),
    findsOneWidget,
  );
}

void main() {
  testWidgets('AC-3.2 const DugunPlanApp() açılış sayfasını gösterir', (
    tester,
  ) async {
    await tester.pumpWidget(const DugunPlanApp());
    await tester.pump();
    expect(find.byType(OpeningPage), findsOneWidget);
    expectOpeningOnce();
    expect(find.text('Bağlantı kurulamadı.'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('AC-3.2 yerel ayar tr_TR', (tester) async {
    await tester.pumpWidget(const DugunPlanApp());
    await tester.pump();
    expect(
      Localizations.localeOf(tester.element(find.byType(OpeningPage))),
      const Locale('tr', 'TR'),
    );
  });

  testWidgets('AC-3.2 failed: içerik birer kez, Tekrar dene retry çağırır', (
    tester,
  ) async {
    var calls = 0;
    Completer<void>? retry;
    final bootstrap = FirebaseBootstrap(
      initializer: () {
        calls++;
        if (calls == 1) return Future.error(StateError('bağlantı yok'));
        return (retry = Completer<void>()).future;
      },
    );
    await bootstrap.start();
    await tester.pumpWidget(DugunPlanApp(bootstrap: bootstrap));
    await tester.pump();
    expect(bootstrap.value, FirebaseStatus.failed);
    expectOpeningOnce();
    expect(find.text('Bağlantı kurulamadı.'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);

    await tester.tap(find.text('Tekrar dene'));
    await tester.pump();
    expect(calls, 2);
    expect(bootstrap.value, FirebaseStatus.starting);
    expect(find.text('Bağlantı kurulamadı.'), findsNothing);
    expect(find.text('Tekrar dene'), findsNothing);
    expectOpeningOnce();
    retry!.completeError(StateError('yine yok'));
    await tester.pump();
    expect(find.text('Bağlantı kurulamadı.'), findsOneWidget);
  });

  testWidgets('AC-3.2 retry yalnız failed durumunda çalışır', (tester) async {
    var calls = 0;
    final bootstrap = FirebaseBootstrap(initializer: () async => calls++);
    await bootstrap.start();
    await bootstrap.retry();
    expect(calls, 1);
    expect(bootstrap.value, FirebaseStatus.ready);
  });
}
