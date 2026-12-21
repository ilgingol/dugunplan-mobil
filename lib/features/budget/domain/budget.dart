import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

/// budgets koleksiyonu. Belge kimliği eventId; her düğüne en fazla bir hedef.
class Budget {
  const Budget({required this.id, required this.targetKurus});

  factory Budget.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {'targetKurus'});
    return Budget(id: r.documentId(id), targetKurus: r.kurus('targetKurus'));
  }

  static const collection = Collections.budgets;

  /// Bağlı düğünün kimliği.
  final String id;
  final int targetKurus;

  String get eventId => id;

  Map<String, Object?> _fields() => {'targetKurus': targetKurus};

  Map<String, Object?> toMap() => Budget.fromMap(id, _fields())._fields();

  Budget copyWith({int? targetKurus}) =>
      Budget(id: id, targetKurus: targetKurus ?? this.targetKurus);

  @override
  bool operator ==(Object other) =>
      other is Budget && other.id == id && other.targetKurus == targetKurus;

  @override
  int get hashCode => Object.hash(id, targetKurus);
}
