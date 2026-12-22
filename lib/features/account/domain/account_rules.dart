/// Hesap formlarının saf Dart kuralları (P-3.6).
///
/// Her doğrulayıcı geçerli değerde null, aksi halde Türkçe hata metni döner.
library;

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _letter = RegExp(r'\p{L}', unicode: true);
final _digit = RegExp(r'[0-9]');

String? emailError(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'E-posta adresini yaz.';
  if (email.length > 254 || !_email.hasMatch(email)) {
    return 'Geçerli bir e-posta adresi yaz.';
  }
  return null;
}

/// Girişte uzunluk denetlenmez.
String? loginPasswordError(String? value) =>
    (value ?? '').isEmpty ? 'Şifreni yaz.' : null;

String? newPasswordError(String? value) {
  final password = value ?? '';
  final ok =
      password.length >= 8 &&
      password.length <= 128 &&
      _letter.hasMatch(password) &&
      _digit.hasMatch(password);
  return ok ? null : 'Şifre en az 8 karakter olmalı, harf ve rakam içermeli.';
}

String? repeatPasswordError(String? value, String password) =>
    (value ?? '') == password ? null : 'Şifreler aynı değil.';

/// AppUser.displayName kuralıyla aynı: kırpılmış 2–60 karakter.
String? nameError(String? value) {
  final length = (value ?? '').trim().length;
  return length >= 2 && length <= 60
      ? null
      : 'Ad 2 ile 60 karakter arasında olmalı.';
}

/// Türkçe kurala göre baş harfler: "ilgın gol" → "İG".
String initialsOf(String name) {
  final letters = <String>[];
  for (final word in name.trim().split(RegExp(r'\s+'))) {
    final match = _letter.firstMatch(word);
    if (match != null) letters.add(match.group(0)!);
  }
  if (letters.isEmpty) return '?';
  final picked = letters.length == 1
      ? [letters.first]
      : [letters.first, letters.last];
  return picked.map(_upperTr).join();
}

String _upperTr(String letter) => switch (letter) {
  'i' => 'İ',
  'ı' => 'I',
  _ => letter.toUpperCase(),
};
