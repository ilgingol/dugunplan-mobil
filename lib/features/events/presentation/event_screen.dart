import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../../plan/presentation/plan_links.dart';
import '../../plan/presentation/plan_texts.dart';
import '../../plan/presentation/plan_view.dart';
import '../../plan/presentation/plan_view_model.dart';
import '../domain/event_rules.dart';
import 'event_settings_view.dart';
import 'event_texts.dart';
import 'event_view_model.dart';
import 'today.dart';
import 'widgets/event_widgets.dart';

/// Düğün sayfası (P-4.6, P-5.5): /dugunler/:id ve /organizator/:id S07 Plan
/// özetini, /dugunler/:id/ayarlar düğün ayarlarını verir. Tek AccountScaffold
/// burada kurulur; görünümler yalnız içerik verir.
class EventScreen extends ConsumerStatefulWidget {
  const EventScreen({
    super.key,
    required this.eventId,
    required this.owner,
    this.settings = false,
  });

  final String eventId;

  /// /dugunler/... ise true.
  final bool owner;

  /// /dugunler/:id/ayarlar ise true.
  final bool settings;

  @override
  ConsumerState<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends ConsumerState<EventScreen> {
  late final EventViewModel _vm = EventViewModel(
    () => ref.read(eventRepositoryProvider).watch(widget.eventId),
    settings: widget.settings,
  );

  /// S07'nin bölüm haritası ve abonelikleri; ayarlar sayfasında yoktur.
  late final Map<PlanSection, PlanOpener> _links = ref.read(planLinksProvider);
  PlanViewModel? _plan;
  late DateTime _today = turkeyToday(ref.read(nowProvider)());
  late final ResumeObserver _resume;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    if (!widget.settings) {
      // Bölüm abonelikleri sayfa açılınca kurulur; belgeyi beklemez.
      _plan = PlanViewModel(
        sections: _links.keys.toSet(),
        eventId: widget.eventId,
        budgets: () => ref.read(budgetRepositoryProvider),
        guests: () => ref.read(guestRepositoryProvider),
        tables: () => ref.read(tableRepositoryProvider),
        tasks: () => ref.read(taskRepositoryProvider),
      );
    }
    _vm.addListener(_onVm);
    _resume = ResumeObserver(() {
      if (!mounted) return;
      setState(() => _today = turkeyToday(ref.read(nowProvider)()));
    });
  }

  void _onVm() {
    if (_vm.failure != null || _vm.closed) _plan?.stop();
    if (_vm.toPlan) {
      _toPlan();
      return;
    }
    if (!_vm.closed || _left || !mounted) return;
    _left = true;
    final role = ref.read(sessionProvider).state.shown?.role;
    // Bildirim derleme sırasında gelebilir; çıkış bir sonraki karede yapılır.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(startPathOf(role));
    });
  }

  /// Ayarlar sayfasından S07'ye dönüş (P-5.5): alttaki sayfa S07 ise pop,
  /// değilse ayarlar sayfası S07 ile değiştirilir.
  void _toPlan() {
    if (_left || !mounted) return;
    _left = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final plan = Paths.event(widget.eventId);
      final matches = GoRouter.of(context)
          .routerDelegate
          .currentConfiguration
          .matches;
      if (matches.length >= 2 &&
          matches[matches.length - 2].matchedLocation == plan) {
        context.pop();
      } else {
        context.pushReplacement(plan);
      }
    });
  }

  /// Sayfanın "Tekrar dene"si belge ve bölüm aboneliklerini yeniden kurar.
  void _retry() {
    _vm.retry();
    _plan?.restart();
  }

  void _openSettings() => context.push(Paths.eventSettings(widget.eventId));

  @override
  void dispose() {
    _resume.dispose();
    _vm.removeListener(_onVm);
    _vm.dispose();
    _plan?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) =>
        widget.settings ? _settingsPage() : _planPage(context),
  );

  Widget _settingsPage() {
    final item = _vm.item;
    final failure = _vm.failure;
    final Widget content;
    if (failure != null) {
      content = LoadErrorView(
        title: EventTexts.eventError,
        failure: failure,
        onRetry: _vm.retry,
      );
    } else if (item == null || _vm.toPlan) {
      content = const SkeletonBox(height: 160, radius: 20);
    } else {
      content = EventSettingsView(item: item, onArchived: _toPlan);
    }
    return AccountScaffold(
      title: EventTexts.settings,
      showBack: true,
      children: [content],
    );
  }

  Widget _planPage(BuildContext context) {
    final item = _vm.item;
    final failure = _vm.failure;
    final gear =
        widget.owner && failure == null && item != null && !item.event.archived;
    return AccountScaffold(
      title: PlanTexts.title,
      showBack: true,
      animate: false,
      actions: gear
          ? [
              IconButton(
                onPressed: _openSettings,
                tooltip: PlanTexts.settings,
                icon: const Icon(
                  Icons.settings_outlined,
                  size: 24,
                  color: Palette.ink,
                ),
              ),
              const SizedBox(width: 4),
            ]
          : null,
      children: [
        if (failure != null)
          LoadErrorView(
            title: EventTexts.eventError,
            failure: failure,
            onRetry: _retry,
          )
        else
          PlanView(
            eventId: widget.eventId,
            item: item,
            owner: widget.owner,
            vm: _plan!,
            links: _links,
            today: _today,
          ),
      ],
    );
  }
}
