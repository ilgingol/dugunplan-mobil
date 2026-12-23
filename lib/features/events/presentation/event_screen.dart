import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import 'event_info_view.dart';
import 'event_settings_view.dart';
import 'event_texts.dart';
import 'event_view_model.dart';
import 'widgets/event_widgets.dart';

/// /dugunler/:id ve /organizator/:id düğün sayfası (P-4.6). Tek
/// AccountScaffold burada kurulur; görünümler yalnız içerik verir. Böylece
/// görünüm değişince giriş animasyonu tekrar başlamaz.
class EventScreen extends ConsumerStatefulWidget {
  const EventScreen({super.key, required this.eventId, required this.owner});

  final String eventId;

  /// /dugunler/:id ise true.
  final bool owner;

  @override
  ConsumerState<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends ConsumerState<EventScreen> {
  late final EventViewModel _vm = EventViewModel(
    () => ref.read(eventRepositoryProvider).watch(widget.eventId),
    owner: widget.owner,
  );
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onVm);
  }

  void _onVm() {
    if (!_vm.closed || _left || !mounted) return;
    _left = true;
    final role = ref.read(sessionProvider).state.shown?.role;
    // Bildirim derleme sırasında gelebilir; çıkış bir sonraki karede yapılır.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(startPathOf(role));
    });
  }

  /// Arşivlenince veya kayıt tamamlanınca S05'e dönülür (P-4.10).
  void _back() {
    if (_left || !mounted) return;
    _left = true;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Paths.events);
    }
  }

  @override
  void dispose() {
    _vm.removeListener(_onVm);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final view =
          _vm.view ?? (widget.owner ? EventView.settings : EventView.info);
      final title = view == EventView.settings
          ? EventTexts.settings
          : EventTexts.info;
      final item = _vm.item;
      final failure = _vm.failure;
      final Widget content;
      if (failure != null) {
        content = LoadErrorView(
          title: EventTexts.eventError,
          failure: failure,
          onRetry: _vm.retry,
        );
      } else if (item == null || _vm.view == null) {
        content = const SkeletonBox(height: 160, radius: 20);
      } else if (_vm.view == EventView.settings) {
        content = EventSettingsView(item: item, onArchived: _back);
      } else {
        content = EventInfoView(event: item.event);
      }
      return AccountScaffold(title: title, showBack: true, children: [content]);
    },
  );
}
