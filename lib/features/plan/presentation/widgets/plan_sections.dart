import 'package:flutter/material.dart';

import '../../../../core/model/money.dart';
import '../../../../core/model/synced.dart';
import '../../../../core/theme.dart';
import '../../../events/domain/event_rules.dart';
import '../../../events/presentation/widgets/event_widgets.dart';
import '../../domain/plan_rules.dart';
import '../plan_links.dart';
import '../plan_texts.dart';
import '../plan_view_model.dart';
import 'plan_widgets.dart';

const _bodyText = TextStyle(fontSize: 13, color: Palette.muted);

IconData sectionIcon(PlanSection s) => switch (s) {
  PlanSection.tasks => Icons.checklist_outlined,
  PlanSection.budget => Icons.account_balance_wallet_outlined,
  PlanSection.guests => Icons.people_outline,
  PlanSection.tables => Icons.event_seat_outlined,
};

/// Yer tutucu yükseklikleri (P-5.8).
double sectionSkeletonHeight(PlanSection s) => switch (s) {
  PlanSection.tasks => 92,
  PlanSection.budget => 84,
  PlanSection.guests => 84,
  PlanSection.tables => 56,
};

/// Bir bölümün kartı: "Yakında", yer tutucu, hata veya içerik.
class PlanSectionCard extends StatelessWidget {
  const PlanSectionCard({
    super.key,
    required this.section,
    required this.state,
    required this.opener,
    required this.today,
    required this.archived,
    required this.onRetry,
  });

  final PlanSection section;

  /// Null ise bölüm haritada yoktur ("Yakında").
  final SectionState? state;
  final VoidCallback? opener;
  final DateTime today;
  final bool archived;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final title = PlanTexts.cardTitle(section);
    if (state == null || opener == null) {
      final text = PlanTexts.soonText(section);
      return PlanCard(
        icon: sectionIcon(section),
        title: title,
        soon: true,
        label: '$title, yakında',
        bodyGap: 4,
        body: text == null ? null : Text(text, style: _bodyText),
      );
    }
    switch (state.phase) {
      case SectionPhase.loading:
        return Semantics(
          label: PlanTexts.sectionLoading(section),
          container: true,
          child: SkeletonBox(
            height: sectionSkeletonHeight(section),
            radius: 16,
          ),
        );
      case SectionPhase.error:
        final failure = state.failure ?? DataFailure.unknown;
        return PlanCard(
          icon: sectionIcon(section),
          title: title,
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  failure == DataFailure.network
                      ? Icons.wifi_off
                      : Icons.error_outline,
                  size: 16,
                  color: Palette.muted,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  PlanTexts.sectionError(section, failure),
                  style: _bodyText,
                ),
              ),
            ],
          ),
          action: FirstStepButton(
            label: PlanTexts.retry,
            icon: Icons.refresh,
            onPressed: onRetry,
          ),
        );
      case SectionPhase.shown:
        final data = state.data!;
        return switch (section) {
          PlanSection.tasks => _tasks(data),
          PlanSection.budget => _budget(data),
          PlanSection.guests => _guests(data),
          PlanSection.tables => _tables(data),
        };
    }
  }

  Widget? _step(String label, IconData icon) => archived
      ? null
      : FirstStepButton(label: label, icon: icon, onPressed: opener!);

  Widget _tasks(SectionData data) {
    final s = tasksOf(data.taskItems);
    const title = 'Sıradaki iş';
    if (s.empty) {
      final text = archived ? PlanTexts.noTasksArchived : PlanTexts.noTasks;
      return PlanCard(
        icon: sectionIcon(section),
        title: title,
        onTap: opener,
        pending: s.hasPending,
        label: _label('$title, $text', s.hasPending),
        body: Text(text, style: _bodyText),
        action: _step(PlanTexts.addTask, Icons.add),
      );
    }
    if (s.allDone) {
      final count = PlanTexts.allDoneCount(s.total);
      return PlanCard(
        icon: sectionIcon(section),
        title: title,
        onTap: opener,
        pending: s.hasPending,
        label: _label('$title, ${PlanTexts.allDone} $count', s.hasPending),
        body: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 26,
              color: Palette.success,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    PlanTexts.allDone,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Palette.ink,
                    ),
                  ),
                  Text(
                    count,
                    style: const TextStyle(fontSize: 12, color: Palette.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final next = s.next!;
    final due = next.dueDate;
    final late = due != null && daysUntil(due, today) < 0;
    final dueLine = due == null ? null : dueText(due, today);
    return PlanCard(
      icon: sectionIcon(section),
      title: title,
      onTap: opener,
      accent: late ? PlanAccent.late : PlanAccent.next,
      pending: s.hasPending,
      label: _label(
        dueLine == null
            ? '$title, ${next.title}'
            : '$title, ${next.title}, $dueLine',
        s.hasPending,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            next.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Palette.ink,
            ),
          ),
          if (dueLine != null) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  late ? Icons.error_outline : Icons.calendar_today_outlined,
                  size: 14,
                  color: late ? Palette.error : Palette.dueText,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    dueLine,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: late ? FontWeight.w500 : FontWeight.w400,
                      color: late ? Palette.error : Palette.dueText,
                    ),
                  ),
                ),
              ],
            ),
          ],
          for (final task in s.following) ...[
            const SizedBox(height: 8),
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Palette.divider)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.radio_button_unchecked,
                      size: 16,
                      color: Palette.softIcon,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Palette.ink,
                        ),
                      ),
                    ),
                    if (task.dueDate != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        shortDate(task.dueDate!, today),
                        style: TextStyle(
                          fontSize: 13,
                          color: daysUntil(task.dueDate!, today) < 0
                              ? Palette.error
                              : Palette.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _budget(SectionData data) {
    final s = budgetSummaryOf(data.budget, data.expenseItems);
    const title = 'Bütçe';
    return PlanCard(
      icon: sectionIcon(section),
      title: title,
      onTap: opener,
      pending: s.hasPending,
      label: _label('$title, ${budgetSummaryLabel(s)}', s.hasPending),
      body: BudgetSummaryBody(summary: s),
      action: s.noTarget
          ? _step(PlanTexts.setTarget, Icons.track_changes)
          : null,
    );
  }

  Widget _guests(SectionData data) {
    final s = attendanceOf(data.guestItems, data.rsvpItems);
    const title = 'Katılım';
    if (s.total == 0) {
      return PlanCard(
        icon: sectionIcon(section),
        title: title,
        onTap: opener,
        pending: s.hasPending,
        label: _label('$title, ${PlanTexts.noGuests}', s.hasPending),
        body: const Text(PlanTexts.noGuests, style: _bodyText),
        action: _step(PlanTexts.addGuest, Icons.person_add_alt_outlined),
      );
    }
    final parts = <(int, Color, String)>[
      (s.attending, Palette.success, PlanTexts.attending(s.attending)),
      (s.pending, Palette.lockedLine, PlanTexts.pending(s.pending)),
      (s.declined, Palette.declined, PlanTexts.declined(s.declined)),
    ].where((p) => p.$1 > 0).toList();
    final label = [
      title,
      '${s.total} ${PlanTexts.guestsUnit}',
      for (final p in parts) p.$3,
    ].join(', ');
    return PlanCard(
      icon: sectionIcon(section),
      title: title,
      onTap: opener,
      pending: s.hasPending,
      label: _label(label, s.hasPending),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BigNumber(value: '${s.total}', suffix: PlanTexts.guestsUnit),
          const SizedBox(height: 8),
          StackedBar(parts: [for (final p in parts) (p.$1, p.$2)]),
          const SizedBox(height: 7),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final p in parts) LegendItem(color: p.$2, text: p.$3),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tables(SectionData data) {
    // P-8.12: bekleyen yazma varken metin son onaylı listelerden gelir.
    final basis = data.seatingBasis;
    final s = seatingOf(basis.tables, basis.guests, basis.rsvps);
    final pending = data.seatingPending;
    final text = s.tableCount == 0
        ? PlanTexts.noTables
        : s.attending == 0
        ? PlanTexts.noAttending
        : s.seated == 0
        ? PlanTexts.noneSeated(s.attending)
        : s.seated == s.attending
        ? PlanTexts.allSeated(s.attending)
        : PlanTexts.someSeated(s.attending, possessive(s.seated));
    const title = 'Masa düzeni';
    return PlanCard(
      icon: sectionIcon(section),
      title: title,
      subtitle: text,
      onTap: opener,
      pending: pending,
      label: _label('$title, $text', pending),
    );
  }

  static String _label(String text, bool pending) =>
      pending ? '$text, ${PlanTexts.pendingLabel}' : text;
}

/// Bütçe özetinin anlamsal metni, "Bütçe, " öneki olmadan (P-5.9).
String budgetSummaryLabel(BudgetSummary s, {bool zeroWhenNoTarget = false}) {
  if (s.noTarget && !zeroWhenNoTarget) return PlanTexts.noTarget;
  final spent = formatMoney(s.spent);
  final target = s.target;
  if (target == null) {
    return '$spent ${PlanTexts.spent}, ${PlanTexts.noTarget}';
  }
  final over = s.over;
  final head =
      '$spent ${PlanTexts.spent}, hedef ${formatMoney(target)}, '
      'yüzde ${s.percent}';
  return over == null
      ? '$head, ${PlanTexts.left(formatMoney(s.remaining!))}'
      : '$head, ${PlanTexts.over(formatMoney(over))}';
}

/// Bütçe kartının gövdesi: büyük sayı, çubuk ve yüzde ya da aşım satırı
/// (P-5.9). S07 ve S08 birlikte kullanır (P-6.5). [zeroWhenNoTarget] true
/// iken hedef yok ve harcanan 0 durumu da "0 ₺ harcandı" biçiminde çizilir.
class BudgetSummaryBody extends StatelessWidget {
  const BudgetSummaryBody({
    super.key,
    required this.summary,
    this.zeroWhenNoTarget = false,
  });

  final BudgetSummary summary;
  final bool zeroWhenNoTarget;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    if (s.noTarget && !zeroWhenNoTarget) {
      return const Text(PlanTexts.noTarget, style: _bodyText);
    }
    final spent = formatMoney(s.spent);
    final target = s.target;
    if (target == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BigNumber(value: spent, suffix: PlanTexts.spent),
          const SizedBox(height: 4),
          const Text(PlanTexts.noRatio, style: _bodyText),
        ],
      );
    }
    final over = s.over;
    final targetText = formatMoney(target);
    final percent = s.percent!;
    const small = TextStyle(fontSize: 12, color: Palette.ink);
    const alert = TextStyle(fontSize: 12, color: Palette.error);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigNumber(value: spent, suffix: '/ $targetText', alert: over != null),
        const SizedBox(height: 8),
        PlanBar(
          fraction: over == null ? s.spent / target : 1,
          color: over == null ? Palette.burgundy : Palette.error,
        ),
        const SizedBox(height: 5),
        Row(
          children: over == null
              ? [
                  Expanded(
                    child: Text(PlanTexts.percentSpent(percent), style: small),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      PlanTexts.left(formatMoney(s.remaining!)),
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Palette.muted,
                      ),
                    ),
                  ),
                ]
              : [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 14,
                    color: Palette.error,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      PlanTexts.over(formatMoney(over)),
                      style: alert,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(PlanTexts.percent(percent), style: alert),
                ],
        ),
      ],
    );
  }
}
