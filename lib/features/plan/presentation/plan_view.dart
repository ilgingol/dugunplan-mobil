import 'package:flutter/material.dart';

import '../../account/presentation/widgets/account_widgets.dart';
import '../../account/presentation/widgets/motion.dart';
import '../../events/domain/event_repository.dart';
import '../../events/presentation/widgets/event_widgets.dart';
import 'plan_links.dart';
import 'plan_texts.dart';
import 'plan_view_model.dart';
import 'widgets/plan_sections.dart';
import 'widgets/plan_widgets.dart';

/// S07 Plan özeti içeriği (P-5.8). Belge gelene kadar yalnız büyük kart yer
/// tutucusu görünür. Giriş denetleyicisi sayfa açılışında bir kez oynar;
/// durum geçişlerinde tekrar başlamaz (P-5.6).
class PlanView extends StatefulWidget {
  const PlanView({
    super.key,
    required this.eventId,
    required this.item,
    required this.owner,
    required this.vm,
    required this.links,
    required this.today,
  });

  final String eventId;

  /// Null ise belge henüz gelmedi.
  final EventItem? item;
  final bool owner;
  final PlanViewModel vm;
  final Map<PlanSection, PlanOpener> links;
  final DateTime today;

  @override
  State<PlanView> createState() => _PlanViewState();
}

class _PlanViewState extends State<PlanView> with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  /// Çubuk saati: girişle aynı karede başlar (P-5.6).
  late final AnimationController _bars = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  bool _started = false;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _entrance.value = 1;
      _bars.value = 1;
    } else {
      afterFirstFrames().then((_) {
        if (!mounted) return;
        _entrance.forward();
        _bars.forward();
      });
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _bars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PlanMotion(
    entrance: _entrance,
    bars: _bars,
    still: _still,
    child: ListenableBuilder(
      listenable: widget.vm,
      builder: (context, _) => _content(context),
    ),
  );

  Widget _content(BuildContext context) {
    final item = widget.item;
    if (item == null) {
      return EntrySlot(
        slot: 0,
        child: Semantics(
          label: PlanTexts.loading,
          container: true,
          child: const SkeletonBox(height: 200, radius: 20),
        ),
      );
    }
    final archived = item.event.archived;
    final hero = EntrySlot(
      slot: 0,
      child: EventHeroCard(
        item: item,
        today: widget.today,
        showOrganizer: widget.owner,
      ),
    );
    final Widget? note = archived
        ? const InfoNote(
            PlanTexts.archivedNote,
            live: false,
            icon: Icons.archive_outlined,
          )
        : widget.owner
        ? null
        : const InfoNote(
            PlanTexts.organizerNote,
            live: false,
            icon: Icons.info_outline,
          );
    final noteSlot = note == null ? null : EntrySlot(slot: 1, child: note);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (archived && noteSlot != null) ...[
          noteSlot,
          const SizedBox(height: 10),
        ],
        hero,
        if (!archived && noteSlot != null) ...[
          const SizedBox(height: 10),
          noteSlot,
        ],
        for (final section in PlanSection.values) ...[
          const SizedBox(height: 10),
          EntrySlot(
            slot: 2 + section.index,
            child: PlanSectionCard(
              section: section,
              state: widget.vm.stateOf(section),
              opener: _opener(context, section),
              today: widget.today,
              archived: archived,
              onRetry: () => widget.vm.retry(section),
            ),
          ),
        ],
      ],
    );
  }

  VoidCallback? _opener(BuildContext context, PlanSection section) {
    final open = widget.links[section];
    if (open == null) return null;
    return () => open(context, widget.eventId);
  }
}
