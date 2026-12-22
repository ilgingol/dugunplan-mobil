/// Kimlik doğrulama depo arayüzü (P-3.4). Firebase türü içermez.
library;

/// Oturum açmış kullanıcı. Değişmez değer nesnesi.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.emailVerified,
    this.displayName,
  });

  final String uid;
  final String email;
  final bool emailVerified;
  final String? displayName;

  @override
  bool operator ==(Object other) =>
      other is AuthUser &&
      other.uid == uid &&
      other.email == email &&
      other.emailVerified == emailVerified &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(uid, email, emailVerified, displayName);
}

enum AuthFailure {
  invalidCredentials,
  invalidEmail,
  emailInUse,
  weakPassword,
  tooManyRequests,
  network,
  userDisabled,
  operationNotAllowed,
  unknown,
}

/// Depo işlemlerinin bildirdiği hata.
class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException(${failure.name})';
}

/// Firebase Auth hata kodunu uygulamanın hata türüne çevirir.
///
/// invalid-email girişte hesap varlığını belli etmemek için
/// invalidCredentials, kayıtta ise alan hatası olarak invalidEmail olur.
AuthFailure authFailureOf(String code, {required bool registering}) =>
    switch (code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => AuthFailure.invalidCredentials,
      'invalid-email' =>
        registering ? AuthFailure.invalidEmail : AuthFailure.invalidCredentials,
      'email-already-in-use' => AuthFailure.emailInUse,
      'weak-password' => AuthFailure.weakPassword,
      'too-many-requests' => AuthFailure.tooManyRequests,
      'network-request-failed' => AuthFailure.network,
      'user-disabled' => AuthFailure.userDisabled,
      'operation-not-allowed' => AuthFailure.operationNotAllowed,
      _ => AuthFailure.unknown,
    };

abstract interface class AuthRepository {
  /// Oturumdaki kullanıcı; dinlemeye başlayınca güncel değer de gelir.
  Stream<AuthUser?> userChanges();

  Future<void> signIn(String email, String password);

  /// Hesabı açar ve oturumu başlatır; ardından Firebase kullanıcı adını yazar.
  Future<void> register(String email, String password, String displayName);

  Future<void> sendEmailVerification();

  /// Kullanıcıyı yeniler ve kimlik jetonunu zorla tazeler.
  Future<void> reloadUser();

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}
