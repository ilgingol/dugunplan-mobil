import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import '../domain/profile_repository.dart';

/// Hesap ekranlarının hata ve bilgi metinleri (P-3.8, P-3.11).
abstract final class AccountTexts {
  static const network =
      'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.';
  static const unknown = 'Bir sorun oluştu. Tekrar dene.';
  static const emailInUse =
      'Bu e-posta adresiyle zaten bir hesap var. Giriş yapmayı dene.';
  static const resetSent =
      'Bu adres kayıtlıysa şifre yenileme bağlantısı gönderildi.';
  static const notVerified = 'E-posta adresin henüz doğrulanmadı.';
  static const verificationSent = 'Doğrulama bağlantısı gönderildi.';
  static const nameUpdated = 'Adın güncellendi.';
  static const notAcknowledged =
      'Değişiklik henüz sunucuya ulaşmadı. İnternet gelince gönderilecek.';
  static const pending = 'Sunucuya gönderilmeyi bekliyor';
  static const passwordHint = 'En az 8 karakter, bir harf ve bir rakam';
  static const roleNote =
      'Hesabın çift olarak açılır. Rol talebi yönetici onaylayana kadar ek yetki vermez.';
}

/// P-3.8 tablosu.
String authMessage(AuthFailure failure) => switch (failure) {
  AuthFailure.invalidCredentials => 'E-posta veya şifre hatalı.',
  AuthFailure.tooManyRequests =>
    'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
  AuthFailure.network => AccountTexts.network,
  AuthFailure.userDisabled => 'Bu hesapla giriş yapılamıyor.',
  AuthFailure.operationNotAllowed => 'E-posta ile giriş şu anda kapalı.',
  _ => AccountTexts.unknown,
};

/// P-3.11 ad güncelleme hata metinleri.
String profileMessage(ProfileFailure failure) => switch (failure) {
  ProfileFailure.network => AccountTexts.network,
  ProfileFailure.permissionDenied => 'Bu işlem için yetkin yok.',
  ProfileFailure.unknown => AccountTexts.unknown,
};

String roleLabel(UserRole role) => switch (role) {
  UserRole.couple => 'Çift',
  UserRole.organizer => 'Organizatör',
  UserRole.vendor => 'Tedarikçi',
  UserRole.admin => 'Yönetici',
};

String requestNote(RequestedRole requested, UserRole role) {
  final head = switch (requested) {
    RequestedRole.organizer =>
      'Organizatör rolü talebin yönetici incelemesini bekliyor.',
    RequestedRole.vendor =>
      'Tedarikçi rolü talebin yönetici incelemesini bekliyor.',
  };
  return role == UserRole.couple
      ? '$head Onaylanana kadar çift olarak devam edersin.'
      : head;
}
