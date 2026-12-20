// P-2.1, P-2.2
import '../../../core/data/record_codec.dart';
import '../../../core/data/collections.dart';
import '../domain/tasks.dart';

final class WeddingTaskDto implements RecordCodec<WeddingTask> {
  const WeddingTaskDto();
  @override
  String get collection => Collections.tasks;
  @override
  WeddingTask decode(String id, Fields map) {
    final r = RecordReader(id, map, const {
      'eventId',
      'title',
      'description',
      'dueAt',
      'assigneeUid',
      'status',
      'createdAt',
      'updatedAt',
    });
    final v = WeddingTask(
      id: id,
      eventId: r.text('eventId', max: 120),
      title: r.text('title', max: 120),
      description: r.text('description', max: 1000),
      dueAt: r.instant('dueAt'),
      assigneeUid: map['assigneeUid'] == null
          ? null
          : r.text('assigneeUid', max: 120),
      status: r.text(
        'status',
        values: const {'pending', 'in_progress', 'done'},
      ),
      createdAt: r.instant('createdAt'),
      updatedAt: r.instant('updatedAt'),
    );

    return v;
  }

  @override
  Fields encode(WeddingTask v) {
    final result = <String, Object?>{
      'eventId': v.eventId,
      'title': v.title,
      'description': v.description,
      'dueAt': v.dueAt.toUtc(),
      'assigneeUid': v.assigneeUid,
      'status': v.status,
      'createdAt': v.createdAt.toUtc(),
      'updatedAt': v.updatedAt.toUtc(),
    };
    decode(v.id, result);
    return result;
  }
}
