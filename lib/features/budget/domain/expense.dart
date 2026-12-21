import '../../../core/firebase/collections.dart';
import '../../../core/model/enums.dart';
import '../../../core/model/map_reader.dart';

/// expenses koleksiyonu. Bir düğünün birden çok gideri olabilir.
class Expense {
  const Expense({
    required this.id,
    required this.eventId,
    required this.category,
    required this.amountKurus,
    this.note,
  });

  factory Expense.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'eventId',
      'category',
      'amountKurus',
      'note',
    });
    return Expense(
      id: r.documentId(id),
      eventId: r.id('eventId'),
      category: r.choice('category', ServiceCategory.values),
      amountKurus: r.kurus('amountKurus'),
      note: r.optionalText('note', min: 1, max: 200),
    );
  }

  static const collection = Collections.expenses;

  final String id;
  final String eventId;
  final ServiceCategory category;
  final int amountKurus;
  final String? note;

  Map<String, Object?> _fields() => {
    'eventId': eventId,
    'category': category.name,
    'amountKurus': amountKurus,
    'note': ?note,
  };

  Map<String, Object?> toMap() => Expense.fromMap(id, _fields())._fields();

  Expense copyWith({
    ServiceCategory? category,
    int? amountKurus,
    String? note,
    bool clearNote = false,
  }) => Expense(
    id: id,
    eventId: eventId,
    category: category ?? this.category,
    amountKurus: amountKurus ?? this.amountKurus,
    note: clearNote ? null : note ?? this.note,
  );

  @override
  bool operator ==(Object other) =>
      other is Expense &&
      other.id == id &&
      other.eventId == eventId &&
      other.category == category &&
      other.amountKurus == amountKurus &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, eventId, category, amountKurus, note);
}
