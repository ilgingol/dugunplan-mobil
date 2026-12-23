import 'organizer_code.dart';

/// Organizatörün kendi kodları (P-4.5).
class OwnCodeSnapshot {
  const OwnCodeSnapshot({required this.codes, required this.isFromCache});

  final List<OrganizerCode> codes;
  final bool isFromCache;
}

/// Hatalar EventException ile bildirilir.
abstract interface class OrganizerCodeRepository {
  Stream<OwnCodeSnapshot> watchOwn(String uid);

  /// Yalnız sunucudan okur; belge yoksa null.
  Future<OrganizerCode?> lookup(String code);

  Future<OrganizerCode> create(String uid, String displayName);

  Future<OrganizerCode> regenerate(String uid, String displayName);

  Future<void> syncName(String code, String displayName);
}
