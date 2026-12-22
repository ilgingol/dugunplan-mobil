/// Kullanıcı profili depo arayüzü (P-3.4). Firebase türü içermez.
library;

import 'app_user.dart';

/// users/{uid} belgesinin anlık görüntüsü.
class ProfileSnapshot {
  const ProfileSnapshot({
    required this.profile,
    required this.hasPendingWrites,
    required this.isFromCache,
  });

  /// Belge yoksa null.
  final AppUser? profile;

  /// Yerelde sunucuya ulaşmamış yazma var.
  final bool hasPendingWrites;

  /// Görüntü sunucudan değil, önbellekten geldi.
  final bool isFromCache;
}

enum ProfileFailure { network, permissionDenied, unknown }

/// Depo işlemlerinin ve profil akışının bildirdiği hata.
class ProfileException implements Exception {
  const ProfileException(this.failure);

  final ProfileFailure failure;

  @override
  String toString() => 'ProfileException(${failure.name})';
}

/// Firestore hata kodunu uygulamanın hata türüne çevirir.
ProfileFailure profileFailureOf(String code) => switch (code) {
  'unavailable' || 'deadline-exceeded' => ProfileFailure.network,
  'permission-denied' => ProfileFailure.permissionDenied,
  _ => ProfileFailure.unknown,
};

abstract interface class ProfileRepository {
  Stream<ProfileSnapshot> watch(String uid);

  /// Belgeyi oluşturur; sunucu onayıyla tamamlanır.
  Future<void> create(AppUser profile);

  /// Yalnız displayName alanını yazar; sunucu onayıyla tamamlanır.
  Future<void> updateDisplayName(String uid, String name);
}
