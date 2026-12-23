import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../domain/event_rules.dart';
import 'event_texts.dart';
import 'events_screen.dart';
import 'events_view_model.dart';
import 'organizer_panel_view_model.dart';
import 'today.dart';
import 'widgets/event_widgets.dart';

/// S21 Organizatör paneli (P-4.11).
class OrganizerPanelScreen extends ConsumerStatefulWidget {
  const OrganizerPanelScreen({super.key});

  @override
  ConsumerState<OrganizerPanelScreen> createState() =>
      _OrganizerPanelScreenState();
}

class _OrganizerPanelScreenState extends ConsumerState<OrganizerPanelScreen> {
  late final SessionController _session = ref.read(sessionProvider);
  late final String _uid = _session.state.user!.uid;
  late final EventsViewModel _list = EventsViewModel(
    () => ref.read(eventRepositoryProvider).watchAssigned(_uid),
  );
  late final OrganizerPanelViewModel _codes = OrganizerPanelViewModel(
    uid: _uid,
    name: () => _session.state.shown?.displayName ?? '',
    codes: () => ref.read(organizerCodeRepositoryProvider),
    share: (text) => ref.read(shareTextProvider)(text),
  );
  late DateTime _today = turkeyToday(ref.read(nowProvider)());
  late final ResumeObserver _resume;
  String? _name;

  @override
  void initState() {
    super.initState();
    _resume = ResumeObserver(() {
      if (!mounted) return;
      setState(() => _today = turkeyToday(ref.read(nowProvider)()));
    });
    _name = _session.state.shown?.displayName;
    _session.addListener(_onSession);
  }

  void _onSession() {
    final name = _session.state.shown?.displayName;
    if (name == null || name == _name) return;
    _name = name;
    _codes.nameChanged();
  }

  @override
  void dispose() {
    _session.removeListener(_onSession);
    _resume.dispose();
    _list.dispose();
    _codes.dispose();
    super.dispose();
  }

  Future<void> _regenerate() async {
    final ok = await confirmDialog(
      context,
      title: EventTexts.newCodeTitle,
      text: EventTexts.newCodeText,
      confirm: EventTexts.newCode,
    );
    if (ok && mounted) _codes.regenerate();
  }

  Widget _codeCard() {
    final code = _codes.code;
    final enabled = _codes.actionsEnabled;
    return FormCard(
      children: [
        const Text(
          EventTexts.yourCode,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Palette.ink,
          ),
        ),
        if (_codes.error != null) ...[
          const SizedBox(height: 8),
          ErrorBox(_codes.error!),
        ],
        const SizedBox(height: 8),
        CodeDisplay(
          code: code?.code,
          status: _codes.failed
              ? EventTexts.codeFailed
              : EventTexts.preparingCode,
        ),
        if (_codes.failed)
          Center(
            child: TextButton(
              onPressed: _codes.retry,
              child: const Text(EventTexts.retry),
            ),
          ),
        const SizedBox(height: 6),
        const Text(
          EventTexts.codeExplain,
          style: TextStyle(fontSize: 12, color: Palette.muted),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: _codes.copied ? EventTexts.copied : EventTexts.copy,
                icon: _codes.copied ? Icons.check : Icons.content_copy,
                onPressed: enabled ? _codes.copy : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SecondaryButton(
                label: EventTexts.share,
                icon: Icons.share_outlined,
                onPressed: enabled ? _codes.share : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Center(
          child: _codes.regenerating
              ? const SizedBox(
                  height: 48,
                  child: Center(
                    child: Text(
                      EventTexts.preparing,
                      style: TextStyle(fontSize: 12, color: Palette.muted),
                    ),
                  ),
                )
              : TextButton.icon(
                  onPressed: enabled ? _regenerate : null,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text(
                    EventTexts.newCode,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
        ),
      ],
    );
  }

  List<Widget> _content() {
    final items = _list.items;
    final failure = _list.failure;
    if (failure != null) {
      return [
        LoadErrorView(
          title: EventTexts.listError,
          failure: failure,
          onRetry: _list.retry,
        ),
      ];
    }
    if (items == null) return const [ListSkeleton()];
    final active = [
      for (final item in items)
        if (!item.event.archived) item,
    ];
    if (active.isEmpty) {
      return [
        const SizedBox(height: 18),
        const EmptyArch(),
        const SizedBox(height: 6),
        const Text(
          EventTexts.emptyOrganizerTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 20,
            color: Palette.burgundy,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          EventTexts.emptyOrganizerText,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Palette.muted),
        ),
        const SizedBox(height: 12),
        _codeCard(),
      ];
    }
    final (featured, _) = splitActive([
      for (final item in active) item.event,
    ], _today);
    final summary = StringBuffer(EventTexts.assigned(active.length));
    if (featured != null) {
      summary.write(
        ' ${EventTexts.nearest(daysUntil(featured.dateKey, _today))}',
      );
    }
    final name = _session.state.shown?.displayName ?? '';
    return [
      Semantics(
        header: true,
        child: Text(
          EventTexts.hello(firstName(name)),
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 22,
            color: Palette.burgundy,
          ),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        summary.toString(),
        style: const TextStyle(fontSize: 13, color: Palette.muted),
      ),
      const SizedBox(height: 4),
      ...eventCards(
        items: active,
        today: _today,
        showOrganizer: false,
        onOpen: (id) => context.push(Paths.organizerEvent(id)),
      ),
      const SizedBox(height: 14),
      _codeCard(),
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_session, _list, _codes]),
    builder: (context, _) => AccountScaffold(
      title: EventTexts.organizerPanel,
      actions: [
        InitialsButton(
          name: _session.state.shown?.displayName ?? '',
          onTap: () => context.push(Paths.profile),
        ),
      ],
      children: _content(),
    ),
  );
}
