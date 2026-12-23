import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';
import '../../../core/model/values.dart';

/// organizer_codes koleksiyonu (P-4.2). Belge kimliği koddur.
class OrganizerCode {
  const OrganizerCode({
    required this.code,
    required this.uid,
    required this.displayName,
  });

  factory OrganizerCode.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {'uid', 'displayName'});
    return OrganizerCode(
      code: Values.organizerCode(collection, 'id', id),
      uid: r.id('uid'),
      displayName: r.text('displayName', min: 2, max: 60),
    );
  }

  static const collection = Collections.organizerCodes;

  final String code;
  final String uid;
  final String displayName;

  Map<String, Object?> _fields() => {'uid': uid, 'displayName': displayName};

  Map<String, Object?> toMap() =>
      OrganizerCode.fromMap(code, _fields())._fields();

  @override
  bool operator ==(Object other) =>
      other is OrganizerCode &&
      other.code == code &&
      other.uid == uid &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(code, uid, displayName);
}
