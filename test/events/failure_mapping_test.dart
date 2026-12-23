import 'package:dugunplan/features/events/domain/event_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AC-4.5 eventFailureOf her kodu doğru hataya çevirir', () {
    const cases = {
      'unavailable': EventFailure.network,
      'deadline-exceeded': EventFailure.network,
      'permission-denied': EventFailure.permissionDenied,
      'not-found': EventFailure.unknown,
      'aborted': EventFailure.unknown,
      'internal': EventFailure.unknown,
      'failed-precondition': EventFailure.unknown,
      'bilinmeyen-kod': EventFailure.unknown,
      '': EventFailure.unknown,
    };
    cases.forEach((code, failure) {
      expect(eventFailureOf(code), failure, reason: code);
    });
  });
}
