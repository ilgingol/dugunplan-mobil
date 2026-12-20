// P-3.2 — İzlenebilirlik eşleştirmesi (20.12.2026).
final class UserProfile {
  final String id;
  final String displayName;
  final String email;
  final String role;
  final String desiredRole;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.role,
    required this.desiredRole,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });
}

abstract interface class UserProfileRepository {
  Future<void> create(
    String uid,
    String email,
    String name,
    String desiredRole,
  );
  Stream<UserProfile?> watch(String id);
  Future<void> updateDisplayName(String uid, String name);
}
