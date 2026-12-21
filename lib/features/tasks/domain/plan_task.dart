import '../../../core/firebase/collections.dart';
import '../../../core/model/map_reader.dart';

/// tasks koleksiyonu. Düğün başına görev listesi.
class PlanTask {
  const PlanTask({
    required this.id,
    required this.eventId,
    required this.title,
    this.dueDate,
    required this.done,
  });

  factory PlanTask.fromMap(String id, Map<String, Object?> data) {
    final r = MapReader(collection, data, const {
      'eventId',
      'title',
      'dueDate',
      'done',
    });
    return PlanTask(
      id: r.documentId(id),
      eventId: r.id('eventId'),
      title: r.text('title', min: 2, max: 80),
      dueDate: r.optionalDateKey('dueDate'),
      done: r.boolean('done'),
    );
  }

  static const collection = Collections.tasks;

  final String id;
  final String eventId;
  final String title;
  final String? dueDate;
  final bool done;

  Map<String, Object?> _fields() => {
    'eventId': eventId,
    'title': title,
    'dueDate': ?dueDate,
    'done': done,
  };

  Map<String, Object?> toMap() => PlanTask.fromMap(id, _fields())._fields();

  PlanTask copyWith({
    String? title,
    String? dueDate,
    bool clearDueDate = false,
    bool? done,
  }) => PlanTask(
    id: id,
    eventId: eventId,
    title: title ?? this.title,
    dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
    done: done ?? this.done,
  );

  @override
  bool operator ==(Object other) =>
      other is PlanTask &&
      other.id == id &&
      other.eventId == eventId &&
      other.title == title &&
      other.dueDate == dueDate &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, eventId, title, dueDate, done);
}
