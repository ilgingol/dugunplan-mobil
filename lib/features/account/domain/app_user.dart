import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

enum UserRole { couple, organizer, vendor, admin }

/// Kayıtta talep edilebilecek roller. Talep yetki sağlamaz.
enum RequestedRole { organizer, vendor }

/// users koleksiyonu. Belge kimliği Auth uid değeridir.
class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.role,
    this.requestedRole,
    required this.active,
  });

  factory AppUser.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'displayName',
      'role',
      'requestedRole',
      'active',
    });
    return AppUser(
      id: r.documentId(id),
      displayName: r.text('displayName', min: 2, max: 60),
      role: r.choice('role', UserRole.values),
      requestedRole: r.optionalChoice('requestedRole', RequestedRole.values),
      active: r.boolean('active'),
    );
  }

  static const collection = Collections.users;

  final String id;
  final String displayName;
  final UserRole role;
  final RequestedRole? requestedRole;
  final bool active;

  Map<String, Object?> _fields() => {
    'displayName': displayName,
    'role': role.name,
    'requestedRole': ?requestedRole?.name,
    'active': active,
  };

  /// Doğrulanmış ve kırpılmış Firestore verisi. Belge kimliği dahil değildir.
  Map<String, Object?> toMap() => AppUser.fromMap(id, _fields())._fields();

  AppUser copyWith({
    String? displayName,
    UserRole? role,
    RequestedRole? requestedRole,
    bool clearRequestedRole = false,
    bool? active,
  }) => AppUser(
    id: id,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    requestedRole: clearRequestedRole
        ? null
        : requestedRole ?? this.requestedRole,
    active: active ?? this.active,
  );

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.displayName == displayName &&
      other.role == role &&
      other.requestedRole == requestedRole &&
      other.active == active;

  @override
  int get hashCode => Object.hash(id, displayName, role, requestedRole, active);
}
