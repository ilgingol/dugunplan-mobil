import '../../../core/model/synced.dart';
import 'plan_task.dart';

/// Görevlerin okuması (P-5.1). Yazma yöntemleri P09'da eklenir. Hatalar
/// akışta DataException olarak bildirilir.
abstract interface class TaskRepository {
  Stream<SyncedList<PlanTask>> watchTasks(String eventId);
}
