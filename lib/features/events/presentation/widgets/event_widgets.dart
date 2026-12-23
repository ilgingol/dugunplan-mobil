import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme.dart';
import '../../../account/domain/account_rules.dart';
import '../../../account/presentation/texts.dart';
import '../../../account/presentation/widgets/account_widgets.dart';
import '../../../account/presentation/widgets/motion.dart';
import '../../domain/event_repository.dart';
import '../../domain/event_rules.dart';
import '../event_texts.dart';
import 'wedding_cover.dart';

const _serif = 'serif';

/// "{başlık}, {uzun tarih}, {şehir}, {n} gün kaldı" (P-4.8).
String cardSemantics(String title, String dateKey, String city, int days) {
  final tail = days > 0
      ? '$days gün kaldı'
      : days == 0
      ? 'bugün'
      : 'günü geçti';
  return '$title, ${formatLongDate(dateKey)}, $city, $tail';
}

/// Kalan gün gösterimi: sayı ve alt metin, "Bugün" veya "Geçti" (P-4.7).
class Countdown extends StatelessWidget {
  const Countdown({
    super.key,
    required this.days,
    required this.size,
    required this.unit,
    this.alignEnd = false,
  });

  final int days;
  final double size;
  final String unit;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final number = TextStyle(
      fontFamily: _serif,
      fontSize: size,
      height: 1.1,
      color: Palette.burgundy,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.center,
      children: days > 0
          ? [
              Text('$days', style: number),
              Text(
                unit,
                style: const TextStyle(fontSize: 12, color: Palette.muted),
              ),
            ]
          : days == 0
          ? [Text(EventTexts.today, style: number)]
          : [
              const Text(
                EventTexts.past,
                style: TextStyle(fontSize: 14, color: Palette.muted),
              ),
            ],
    );
  }
}

/// Kapağın sol üstündeki etiket.
class CoverLabel extends StatelessWidget {
  const CoverLabel({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .9),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: 14, color: Palette.noteText),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Palette.noteText),
            ),
          ),
        ],
      ),
    ),
  );
}

enum BannerSize { hero, preview }

/// Büyük kart ve önizleme kartı (P-4.7).
class BannerCard extends StatelessWidget {
  const BannerCard({
    super.key,
    required this.season,
    required this.title,
    this.titleMuted = false,
    this.dateLine,
    this.days,
    this.label,
    this.size = BannerSize.hero,
    this.onTap,
    this.semanticsLabel,
    this.light = CoverLight.evening,
  });

  final Season season;

  /// Kapak ışığı (P-5.7).
  final CoverLight light;
  final String title;
  final bool titleMuted;

  /// Null ise tarih satırı yoktur.
  final String? dateLine;

  /// Null ise kalan gün sütunu yoktur.
  final int? days;
  final Widget? label;
  final BannerSize size;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final hero = size == BannerSize.hero;
    final card = Material(
      color: Palette.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Palette.cardLine),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: hero ? 2.5 : 3.5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CoverImage(
                    season: season,
                    window: CoverWindow.banner,
                    light: light,
                  ),
                  if (label != null)
                    Positioned(
                      left: 10,
                      top: 10,
                      right: 10,
                      child: Align(alignment: Alignment.topLeft, child: label),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: _serif,
                            fontSize: hero ? 20 : 17,
                            height: 1.25,
                            color: titleMuted
                                ? Palette.muted
                                : Palette.burgundy,
                          ),
                        ),
                        if (dateLine != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            dateLine!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: hero ? 13 : 12,
                              color: Palette.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (days != null) ...[
                    const SizedBox(width: 10),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        border: Border(
                          left: BorderSide(color: Palette.divider),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Countdown(
                          days: days!,
                          size: hero ? 28 : 24,
                          unit: EventTexts.daysLeft,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (semanticsLabel == null) return card;
    return Semantics(
      label: semanticsLabel,
      button: onTap != null,
      excludeSemantics: true,
      child: card,
    );
  }
}

/// Liste ve S07 için büyük kart (P-4.8, P-5.6). Işık düğünün kimliğinden
/// seçilir; [onTap] null ise kart dokunulamaz ve düğme olarak okunmaz.
class EventHeroCard extends StatelessWidget {
  const EventHeroCard({
    super.key,
    required this.item,
    required this.today,
    this.onTap,
    this.showOrganizer = true,
  });

  final EventItem item;
  final DateTime today;
  final VoidCallback? onTap;
  final bool showOrganizer;

  @override
  Widget build(BuildContext context) {
    final event = item.event;
    final days = daysUntil(event.dateKey, today);
    final Widget? label = item.hasPendingWrites
        ? const CoverLabel(icon: Icons.schedule, text: AccountTexts.pending)
        : showOrganizer && event.organizerName != null
        ? CoverLabel(
            icon: Icons.how_to_reg_outlined,
            text: EventTexts.organizerLabel(event.organizerName!),
          )
        : null;
    return BannerCard(
      season: seasonOf(event.dateKey),
      light: coverLightOf(event.id),
      title: event.title,
      dateLine: '${formatLongDate(event.dateKey)} · ${event.city}',
      days: days,
      label: label,
      onTap: onTap,
      semanticsLabel: cardSemantics(
        event.title,
        event.dateKey,
        event.city,
        days,
      ),
    );
  }
}

/// Küçük düğün kartı (P-4.7).
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.item,
    required this.today,
    required this.onTap,
  });

  final EventItem item;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final event = item.event;
    final days = daysUntil(event.dateKey, today);
    const shape = BorderRadius.only(
      topLeft: Radius.circular(26),
      topRight: Radius.circular(26),
      bottomLeft: Radius.circular(10),
      bottomRight: Radius.circular(10),
    );
    return Semantics(
      label: cardSemantics(event.title, event.dateKey, event.city, days),
      button: true,
      excludeSemantics: true,
      child: Material(
        color: Palette.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Palette.cardLine),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 62,
                  foregroundDecoration: BoxDecoration(
                    borderRadius: shape,
                    border: Border.all(color: Palette.gold),
                  ),
                  child: ClipRRect(
                    borderRadius: shape,
                    child: CoverImage(
                      season: seasonOf(event.dateKey),
                      window: CoverWindow.thumb,
                      light: coverLightOf(event.id),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Palette.ink,
                        ),
                      ),
                      Text(
                        '${formatDate(event.dateKey)} · ${event.city}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Palette.muted,
                        ),
                      ),
                      if (item.hasPendingWrites) ...[
                        const SizedBox(height: 4),
                        const RoleChip(
                          AccountTexts.pending,
                          icon: Icons.schedule,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Countdown(
                  days: days,
                  size: 20,
                  unit: EventTexts.days,
                  alignEnd: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 32 dp baş harf düğmesi; S04'ü açar (P-4.7).
class InitialsButton extends StatelessWidget {
  const InitialsButton({super.key, required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: Semantics(
      button: true,
      label: EventTexts.profile,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.burgundy,
                shape: BoxShape.circle,
              ),
              child: Text(
                initialsOf(name),
                style: const TextStyle(
                  fontFamily: _serif,
                  fontSize: 15,
                  color: Palette.ivory,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Organizatör satırı (P-4.7).
class OrganizerRow extends StatelessWidget {
  const OrganizerRow({
    super.key,
    required this.name,
    required this.subtitle,
    this.check = false,
  });

  final String name;
  final String subtitle;
  final bool check;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palette.selectedBox,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.burgundy,
                shape: BoxShape.circle,
              ),
              child: Text(
                initialsOf(name),
                style: const TextStyle(
                  fontFamily: _serif,
                  fontSize: 16,
                  color: Palette.ivory,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Palette.ink,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Palette.muted),
                ),
              ],
            ),
          ),
          if (check)
            const ExcludeSemantics(
              child: Icon(
                Icons.check_circle_outline,
                size: 20,
                color: Palette.success,
              ),
            ),
        ],
      ),
    ),
  );
}

/// Kod gösterimi: kod varsa "7K3Q-9XMP", yoksa durum metni (P-4.7).
class CodeDisplay extends StatelessWidget {
  const CodeDisplay({super.key, this.code, this.status});

  final String? code;
  final String? status;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palette.fieldFill,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Semantics(
        liveRegion: true,
        child: Text(
          code == null ? status ?? '' : formatOrganizerCode(code!),
          textAlign: TextAlign.center,
          style: code == null
              ? const TextStyle(fontSize: 14, color: Palette.muted)
              : const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 26,
                  letterSpacing: 3,
                  color: Palette.ink,
                ),
        ),
      ),
    ),
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(.5),
      const Radius.circular(12),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Palette.lockedLine;
    final path = Path()..addRRect(rrect);
    for (final ui.PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 4), paint);
        distance += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => false;
}

/// Değiştirilemeyen tarih kutusu (P-4.7).
class LockedDateBox extends StatelessWidget {
  const LockedDateBox({super.key, required this.date});

  /// "12 Haziran 2027".
  final String date;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${EventTexts.dateLabel}, $date, ${EventTexts.locked}',
    excludeSemantics: true,
    container: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          EventTexts.dateLabel,
          style: TextStyle(fontSize: 12, color: Palette.burgundy),
        ),
        const SizedBox(height: 4),
        // Kesik çizgi beyaz zeminin üstünde çizilir; altta kalırsa görünmez.
        CustomPaint(
          foregroundPainter: const _DashedBorder(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Palette.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 20,
                      color: Palette.fieldIcon,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        date,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Palette.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      EventTexts.locked,
                      style: TextStyle(fontSize: 11, color: Palette.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Arşiv satırı; satırın tamamı dokunulabilir (P-4.7).
class ArchiveRow extends StatelessWidget {
  const ArchiveRow({
    super.key,
    required this.count,
    required this.expanded,
    required this.onTap,
  });

  final int count;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: Palette.divider)),
    ),
    child: Semantics(
      button: true,
      expanded: expanded,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                const ExcludeSemantics(
                  child: Icon(
                    Icons.archive_outlined,
                    size: 20,
                    color: Palette.muted,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    EventTexts.archived(count),
                    style: const TextStyle(fontSize: 14, color: Palette.muted),
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: Palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Düz renkli yer tutucu (P-4.7).
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, required this.height, required this.radius});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: Palette.skeleton,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// Liste yükleniyor: büyük ve küçük kart yer tutucusu (P-4.8).
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: EventTexts.loading,
    container: true,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 4),
        SkeletonBox(height: 200, radius: 20),
        SizedBox(height: 10),
        SkeletonBox(height: 84, radius: 16),
      ],
    ),
  );
}

/// Yükleme hatası görünümü (P-4.7).
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({
    super.key,
    required this.title,
    required this.failure,
    required this.onRetry,
  });

  final String title;
  final EventFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 16),
      StatusIcon(
        failure == EventFailure.network ? Icons.wifi_off : Icons.error_outline,
      ),
      const SizedBox(height: 16),
      Semantics(
        liveRegion: true,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: Palette.ink),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        eventMessage(failure),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14, color: Palette.muted),
      ),
      const SizedBox(height: 20),
      PrimaryButton(label: EventTexts.retry, onPressed: onRetry),
    ],
  );
}

/// Bölüm başlığı (P-4.7).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Palette.ink,
        ),
      ),
    ),
  );
}

/// Bilgi satırı: simge, etiket ve değer (P-4.7).
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        ExcludeSemantics(child: Icon(icon, size: 20, color: Palette.fieldIcon)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Palette.muted),
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 16, color: Palette.ink),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Boş liste kemerli çizimi: 195×150 dp, durum simgesi gibi belirir.
class EmptyArch extends StatelessWidget {
  const EmptyArch({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: Center(
      child: PopIn(
        child: SizedBox(
          width: 195,
          height: 150,
          child: CustomPaint(painter: ArchPainter()),
        ),
      ),
    ),
  );
}

/// Onay iletişim kutusu (P-4.7); onaylanırsa true.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String text,
  required String confirm,
  Color confirmColor = Palette.burgundy,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Palette.muted),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(EventTexts.cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: confirmColor),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
