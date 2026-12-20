// P-4.1, P-4.2, P-4.3
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/shared.dart';
import '../../../core/theme/theme.dart';
import '../domain/events.dart';
import 'event_model.dart';

String displayDate(String key) => key.split('-').reversed.join('.');
const gap = SizedBox(height: 16);
Widget retry(VoidCallback action) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    const Text(
      'Düğün bilgileri alınamadı. Bağlantını ve erişim iznini kontrol et.',
    ),
    TextButton(onPressed: action, child: const Text('Tekrar dene')),
  ],
);
// P-4.4
void backTo(BuildContext context, String fallback, [bool? saved]) {
  if (context.canPop()) {
    context.pop(saved);
  } else {
    context.go(fallback);
  }
}

Widget heading(BuildContext context, String title, {bool editor = false}) =>
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            BackButton(
              onPressed: () => backTo(context, editor ? '/home' : '/profile'),
            ),
            Expanded(child: Text(title, style: AppTypography.serif(25))),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: AppRadius.card,
          child: Image.asset(
            'assets/sunset.png',
            excludeFromSemantics: true,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -.18),
            height: editor ? 96 : 148,
            cacheWidth: 1080,
          ),
        ),
      ],
    );

class EventList extends ConsumerStatefulWidget {
  final String uid;
  final bool organizer;
  const EventList(this.uid, this.organizer, {super.key});
  @override
  ConsumerState<EventList> createState() => _ListState();
}

class _ListState extends ConsumerState<EventList> {
  final history = <WeddingEvent>[];
  Future<void> archive(WeddingEvent event) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Düğün arşivlensin mi?'),
        content: Text(
          '“${event.title}” listede kalacak. Bu işlem geri alınamaz ve düğün artık düzenlenemez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Arşivle'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final error = await ref.read(mutationProvider.notifier).submit(event, null);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error ?? 'Düğün arşivlendi.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final org = widget.organizer;
    final provider = pageProvider((
      uid: widget.uid,
      organizer: org,
      after: history.lastOrNull,
    ));
    final busy = ref.watch(mutationProvider);
    final theme = Theme.of(context);
    return DPScaffold(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          heading(context, org ? 'Atanan düğünler' : 'Düğünlerim'),
          gap,
          if (org) ...[
            const Text('Çiftle paylaşabileceğin organizatör kimliğin'),
            SelectableText(widget.uid),
            gap,
          ],
          if (history.isNotEmpty)
            TextButton(
              onPressed: () => setState(history.removeLast),
              child: const Text('Önceki sayfa'),
            ),
          ref
              .watch(provider)
              .when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => retry(() => ref.invalidate(provider)),
                data: (items) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (items.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_available_outlined,
                                size: 48,
                                color: theme.colorScheme.primary,
                              ),
                              gap,
                              Text(
                                history.isNotEmpty
                                    ? 'Başka düğün yok.'
                                    : org
                                    ? 'Henüz sana atanan bir düğün yok.'
                                    : 'İlk düğününü planla',
                                style: theme.textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                              if (!org && history.isEmpty)
                                const Text(
                                  'Başlık, tarih ve şehirle başlayabilirsin.',
                                  textAlign: TextAlign.center,
                                ),
                            ],
                          ),
                        ),
                      ),
                    for (final e in items)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayDate(e.dateKey),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              Text(e.title, style: AppTypography.serif(22)),
                              Text(e.city),
                              if (e.archived)
                                const Chip(label: Text('Arşivde'))
                              else if (!org) ...[
                                Text(
                                  e.organizerUid == null
                                      ? 'Organizatör atanmadı'
                                      : 'Organizatör atandı',
                                ),
                                Wrap(
                                  children: [
                                    TextButton(
                                      onPressed: busy
                                          ? null
                                          : () => context.push(
                                              '/events/edit/${e.id}',
                                            ),
                                      child: const Text('Düzenle'),
                                    ),
                                    TextButton(
                                      onPressed: busy ? null : () => archive(e),
                                      child: const Text('Arşivle'),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    if (items.length == 20)
                      TextButton(
                        onPressed: () =>
                            setState(() => history.add(items.last)),
                        child: const Text('Sonraki sayfa'),
                      ),
                  ],
                ),
              ),
          if (!org) ...[
            gap,
            DPButton(
              'Düğün oluştur',
              busy
                  ? null
                  : () async {
                      final created = await context.push<bool>(
                        '/events/edit/new',
                      );
                      if (mounted && created == true) setState(history.clear);
                    },
            ),
          ],
        ],
      ),
      alignment: Alignment.topCenter,
    );
  }
}

class EventEditor extends ConsumerWidget {
  final String id;
  const EventEditor(this.id, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newEvent = id == 'new';
    return DPScaffold(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          heading(
            context,
            newEvent ? 'Yeni düğün' : 'Düğünü düzenle',
            editor: true,
          ),
          gap,
          if (newEvent)
            const EventForm(null)
          else
            ref
                .watch(weddingProvider(id))
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) =>
                      retry(() => ref.invalidate(weddingProvider(id))),
                  data: (event) => event == null || event.archived
                      ? const Text('Bu düğün düzenlenemez.')
                      : EventForm(event),
                ),
        ],
      ),
      alignment: Alignment.topCenter,
    );
  }
}

class EventForm extends ConsumerStatefulWidget {
  final WeddingEvent? event;
  const EventForm(this.event, {super.key});
  @override
  ConsumerState<EventForm> createState() => _FormState();
}

class _FormState extends ConsumerState<EventForm> {
  late final WeddingEvent? original;
  @override
  void initState() {
    super.initState();
    original = widget.event;
  }

  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: original?.title);
  late final city = TextEditingController(text: original?.city);
  late final day = TextEditingController(
    text: original == null ? '' : displayDate(original!.dateKey),
  );
  late final organizer = TextEditingController(text: original?.organizerUid);
  @override
  void dispose() {
    for (final c in [title, city, day, organizer]) {
      c.dispose();
    }
    super.dispose();
  }

  String? requiredText(String? s) => s == null || s.trim().isEmpty
      ? 'Bu alan gerekli.'
      : s.trim().runes.length > 120
      ? 'En fazla 120 karakter gir.'
      : null;
  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    // P-4.5 — Yeni anlık görüntü taslağı sessizce değiştirmesin.
    if (original?.updatedAt != widget.event?.updatedAt) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Düğün değişti. Listeye dönüp tekrar aç.'),
        ),
      );
      return;
    }
    final uid = organizer.text.trim();
    final error = await ref.read(mutationProvider.notifier).submit(original, (
      title: title.text.trim(),
      city: city.text.trim(),
      dateKey: dateKeyOf(day.text)!,
      organizerUid: uid.isEmpty ? null : uid,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'Düğün kaydedildi.')));
    if (error == null) backTo(context, '/home', true);
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(mutationProvider);
    return PopScope(
      canPop: !busy,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DPTextField(
                  'Düğün başlığı',
                  title,
                  requiredText,
                  icon: Icons.favorite_border,
                ),
                gap,
                TextFormField(
                  controller: day,
                  readOnly: original != null,
                  decoration: const InputDecoration(
                    labelText: 'Tarih (GG.AA.YYYY)',
                    helperText: 'Kaydettikten sonra tarih değiştirilemez.',
                    helperMaxLines: 2,
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  validator: (s) => dateKeyOf(s ?? '') == null
                      ? 'Geçerli bir tarih gir. Örnek 24.07.2027'
                      : null,
                ),
                gap,
                DPTextField(
                  'Şehir',
                  city,
                  requiredText,
                  icon: Icons.location_on_outlined,
                ),
                gap,
                DPTextField(
                  'Organizatör kimliği',
                  organizer,
                  (s) =>
                      s!.trim().length > 120 ||
                          s.trim().contains(RegExp(r'[\s/]'))
                      ? 'Kimliği kontrol et.'
                      : null,
                  icon: Icons.badge_outlined,
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'İsteğe bağlı. Organizatörün paylaştığı kimliği gir veya boş bırak.',
                  ),
                ),
                gap,
                DPButton('Kaydet', save, busy: busy),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
