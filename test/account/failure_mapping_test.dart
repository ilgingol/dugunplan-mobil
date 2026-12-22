import 'package:dugunplan/features/account/domain/auth_repository.dart';
import 'package:dugunplan/features/account/domain/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AC-3.4 Auth hata kodları', () {
    const both = {
      'invalid-credential': AuthFailure.invalidCredentials,
      'wrong-password': AuthFailure.invalidCredentials,
      'user-not-found': AuthFailure.invalidCredentials,
      'email-already-in-use': AuthFailure.emailInUse,
      'weak-password': AuthFailure.weakPassword,
      'too-many-requests': AuthFailure.tooManyRequests,
      'network-request-failed': AuthFailure.network,
      'user-disabled': AuthFailure.userDisabled,
      'operation-not-allowed': AuthFailure.operationNotAllowed,
      'bilinmeyen-kod': AuthFailure.unknown,
    };
    for (final MapEntry(:key, :value) in both.entries) {
      test(key, () {
        expect(authFailureOf(key, registering: false), value);
        expect(authFailureOf(key, registering: true), value);
      });
    }
    test('invalid-email girişte ve kayıtta farklıdır', () {
      expect(
        authFailureOf('invalid-email', registering: false),
        AuthFailure.invalidCredentials,
      );
      expect(
        authFailureOf('invalid-email', registering: true),
        AuthFailure.invalidEmail,
      );
    });
  });

  group('AC-3.4 Firestore hata kodları', () {
    test('kodlar', () {
      expect(profileFailureOf('unavailable'), ProfileFailure.network);
      expect(profileFailureOf('deadline-exceeded'), ProfileFailure.network);
      expect(
        profileFailureOf('permission-denied'),
        ProfileFailure.permissionDenied,
      );
      expect(profileFailureOf('bilinmeyen-kod'), ProfileFailure.unknown);
    });
  });
}
