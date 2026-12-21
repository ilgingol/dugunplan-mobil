import 'package:dugunplan/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in [const Size(360, 800), const Size(412, 915)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('Açılış: $size, metin ölçeği $scale', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(() {
          tester.view.reset();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });
        await tester.pumpWidget(const DugunPlanApp());
        await tester.pumpAndSettle();
        final title = find.text('DüğünPlan');
        final caption = find.text('Düğün hazırlıklarını tek yerden planla.');
        expect(title, findsOneWidget);
        expect(caption, findsOneWidget);
        expect(
          tester.getRect(caption).top - tester.getRect(title).bottom,
          closeTo(12, .01),
        );
        expect(tester.getRect(title).center.dx, closeTo(size.width / 2, .1));
        expect(tester.getRect(caption).bottom, lessThanOrEqualTo(size.height));
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
