// P-3.1, P-3.3 — İzlenebilirlik eşleştirmesi (20.12.2026).
enum Stage { signedOut, unverified, verified }

typedef Identity = ({String uid, String email, bool verified});
const roles = {
  'couple': 'Çift',
  'organizer': 'Organizatör',
  'vendor': 'Tedarikçi',
};
String? validateName(String? name) {
  final text = name?.trim() ?? '';
  return text.isEmpty || text.runes.length > 120
      ? 'Adın 1–120 karakter olmalı.'
      : null;
}

class AccountFailure implements Exception {
  final String message;
  const AccountFailure(this.message);
}

abstract interface class Account {
  Stream<Identity?> watch();
  Future<void> login(String email, String password);
  Future<Identity> register(String email, String password);
  Future<void> reset(String email);
  Future<void> refresh();
  Future<void> resend();
  Future<void> logout();
}
