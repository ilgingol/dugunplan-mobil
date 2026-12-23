import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../domain/event_rules.dart';
import '../domain/wedding_event.dart';
import 'event_texts.dart';
import 'widgets/event_widgets.dart';

/// Düğün bilgileri görünümü (P-4.11): salt okunur, düzenleme düğmesi yok.
class EventInfoView extends ConsumerWidget {
  const EventInfoView({super.key, required this.event});

  final WeddingEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = turkeyToday(ref.read(nowProvider)());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BannerCard(
          season: seasonOf(event.dateKey),
          title: event.title,
          days: daysUntil(event.dateKey, today),
        ),
        const SizedBox(height: 12),
        FormCard(
          children: [
            InfoRow(
              icon: Icons.calendar_today_outlined,
              label: EventTexts.dateLabel,
              value: formatLongDate(event.dateKey),
            ),
            const Divider(height: 1, thickness: 1, color: Palette.divider),
            InfoRow(
              icon: Icons.place_outlined,
              label: EventTexts.cityLabel,
              value: event.city,
            ),
          ],
        ),
        const SizedBox(height: 12),
        InfoNote(
          event.archived ? EventTexts.archivedNote : EventTexts.infoNote,
          live: false,
        ),
      ],
    );
  }
}
