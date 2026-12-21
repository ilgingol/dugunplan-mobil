import 'dart:io';

import 'package:dugunplan/main.dart' as entry;
import 'package:dugunplan/app/coast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Ağ istemcileri engelliyken gerçek giriş noktası açılır', (
    tester,
  ) async {
    final attempts = <String>[];
    Never reject(String operation) {
      attempts.add(operation);
      throw SocketException(operation);
    }

    await IOOverrides.runZoned(
      () => HttpOverrides.runZoned(() async {
        entry.main();
        await tester.pump();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 5));
        expect(find.text('DüğünPlan'), findsOneWidget);
        expect(
          find.text('Düğün hazırlıklarını tek yerden planla.'),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate((w) => w is CustomPaint && w.painter is Coast),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }, createHttpClient: (_) => reject('HttpClient')),
      socketConnect: (host, port, {sourceAddress, sourcePort = 0, timeout}) =>
          reject('Socket.connect'),
      socketStartConnect: (host, port, {sourceAddress, sourcePort = 0}) =>
          reject('Socket.startConnect'),
    );
    expect(attempts, isEmpty);
  });
}
