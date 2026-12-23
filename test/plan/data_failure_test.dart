import 'package:dugunplan/core/model/synced.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AC-5.4 dataFailureOf her kodu çevirir', () {
    expect(dataFailureOf('unavailable'), DataFailure.network);
    expect(dataFailureOf('deadline-exceeded'), DataFailure.network);
    expect(dataFailureOf('permission-denied'), DataFailure.permissionDenied);
    expect(dataFailureOf('internal'), DataFailure.unknown);
    expect(dataFailureOf('not-found'), DataFailure.unknown);
    expect(dataFailureOf('bilinmeyen-kod'), DataFailure.unknown);
    expect(dataFailureOf(''), DataFailure.unknown);
  });
}
