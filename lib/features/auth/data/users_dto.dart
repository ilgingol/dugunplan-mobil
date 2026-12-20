// P-2.1, P-2.2, P-3.2 — İzlenebilirlik eşleştirmesi (20.12.2026).
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/users.dart';

final class UserProfileDto implements RecordCodec<UserProfile> {
  const UserProfileDto();
  @override
  String get collection => Collections.users;
  @override
  UserProfile decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'displayName',
      'email',
      'role',
      'desiredRole',
      'active',
      'createdAt',
      'updatedAt',
    });
    final v = UserProfile(
      id: id,
      displayName: r.text('displayName', max: 120),
      email: r.text('email', max: 120),
      role: r.text(
        'role',
        values: const {'couple', 'organizer', 'vendor', 'admin'},
      ),
      desiredRole: r.text(
        'desiredRole',
        values: const {'couple', 'vendor', 'organizer'},
      ),
      active: r.flag('active'),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );

    return v;
  }

  @override
  Fields encode(UserProfile v) {
    final result = <String, Object?>{
      'displayName': v.displayName,
      'email': v.email,
      'role': v.role,
      'desiredRole': v.desiredRole,
      'active': v.active,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
