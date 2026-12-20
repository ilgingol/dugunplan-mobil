// P-4.1, P-4.2, P-4.3
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/events.dart';

final eventsProvider = Provider<WeddingEventRepository>(
  (ref) => throw StateError('Düğün servisi eksik'),
);
final pageProvider = StreamProvider.autoDispose
    .family<List<WeddingEvent>, EventPageKey>(
      (ref, key) => ref.watch(eventsProvider).list(key),
    );
final weddingProvider = StreamProvider.autoDispose
    .family<WeddingEvent?, String>(
      (ref, id) => ref.watch(eventsProvider).watch(id),
    );
final mutationProvider = AutoDisposeNotifierProvider<EventModel, bool>(
  EventModel.new,
);

class EventModel extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;
  Future<String?> submit(WeddingEvent? event, EventDraft? draft) async {
    if (state) return 'İşlem sürüyor.';
    final link = ref.keepAlive();
    state = true;
    try {
      final repo = ref.read(eventsProvider);
      if (draft == null) {
        await repo.archive(event!);
      } else {
        await repo.save(draft, event);
      }
      return null;
    } on EventFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Kaydedilemedi. Bağlantını kontrol edip tekrar dene.';
    } finally {
      state = false;
      link.close();
    }
  }
}
