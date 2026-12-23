import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../domain/event_repository.dart';
import '../domain/event_rules.dart';
import 'event_texts.dart';
import 'events_view_model.dart';
import 'today.dart';
import 'widgets/event_widgets.dart';

/// Öne çıkan düğün büyük kartta, diğerleri küçük kartlarda (P-4.8, P-4.11).
List<Widget> eventCards({
  required List<EventItem> items,
  required DateTime today,
  required void Function(String id) onOpen,
  bool showOrganizer = true,
}) {
  final byId = {for (final item in items) item.event.id: item};
  final (featured, others) = splitActive([
    for (final item in items) item.event,
  ], today);
  return [
    if (featured != null)
      EventHeroCard(
        item: byId[featured.id]!,
        today: today,
        showOrganizer: showOrganizer,
        onTap: () => onOpen(featured.id),
      ),
    for (final (index, event) in others.indexed) ...[
      if (featured != null || index > 0) const SizedBox(height: 10),
      EventCard(
        item: byId[event.id]!,
        today: today,
        onTap: () => onOpen(event.id),
      ),
    ],
  ];
}

/// S05 Düğünlerim (P-4.8).
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  late final SessionController _session = ref.read(sessionProvider);
  late final String _uid = _session.state.user!.uid;
  late final EventsViewModel _vm = EventsViewModel(
    () => ref.read(eventRepositoryProvider).watchOwned(_uid),
  );
  late DateTime _today = turkeyToday(ref.read(nowProvider)());
  late final ResumeObserver _resume;
  bool _archiveOpen = false;

  @override
  void initState() {
    super.initState();
    _resume = ResumeObserver(() {
      if (!mounted) return;
      setState(() => _today = turkeyToday(ref.read(nowProvider)()));
    });
  }

  @override
  void dispose() {
    _resume.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _open(String id) => context.push(Paths.event(id));

  List<Widget> _archive(List<EventItem> archived) {
    if (archived.isEmpty) return const [];
    final sorted = sortArchived([for (final item in archived) item.event]);
    final byId = {for (final item in archived) item.event.id: item};
    return [
      const SizedBox(height: 14),
      ArchiveRow(
        count: archived.length,
        expanded: _archiveOpen,
        onTap: () => setState(() => _archiveOpen = !_archiveOpen),
      ),
      if (_archiveOpen)
        for (final event in sorted) ...[
          const SizedBox(height: 10),
          Opacity(
            opacity: .6,
            child: EventCard(
              item: byId[event.id]!,
              today: _today,
              onTap: () => _open(event.id),
            ),
          ),
        ],
    ];
  }

  Widget _createButton() => PrimaryButton(
    label: EventTexts.createEvent,
    icon: Icons.add,
    onPressed: () => context.push(Paths.newEvent),
  );

  List<Widget> _content() {
    final items = _vm.items;
    final failure = _vm.failure;
    if (failure != null) {
      return [
        LoadErrorView(
          title: EventTexts.listError,
          failure: failure,
          onRetry: _vm.retry,
        ),
      ];
    }
    if (items == null) return const [ListSkeleton()];
    final active = [
      for (final item in items)
        if (!item.event.archived) item,
    ];
    final archived = [
      for (final item in items)
        if (item.event.archived) item,
    ];
    if (active.isEmpty) {
      return [
        const SizedBox(height: 18),
        const EmptyArch(),
        const SizedBox(height: 8),
        const Text(
          EventTexts.emptyTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 22,
            color: Palette.burgundy,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          EventTexts.emptyText,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Palette.muted),
        ),
        const SizedBox(height: 20),
        _createButton(),
        ..._archive(archived),
      ];
    }
    return [
      const SizedBox(height: 4),
      ...eventCards(items: active, today: _today, onOpen: _open),
      ..._archive(archived),
      const SizedBox(height: 16),
      _createButton(),
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_session, _vm]),
    builder: (context, _) {
      final name = _session.state.shown?.displayName ?? '';
      return AccountScaffold(
        title: EventTexts.myEvents,
        actions: [
          InitialsButton(name: name, onTap: () => context.push(Paths.profile)),
        ],
        children: _content(),
      );
    },
  );
}
