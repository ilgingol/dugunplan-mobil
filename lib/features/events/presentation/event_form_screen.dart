import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../domain/event_rules.dart';
import '../domain/wedding_event.dart';
import 'event_form_view_model.dart';
import 'event_texts.dart';
import 'widgets/event_widgets.dart';

/// Önizleme kartı: alanlar değiştikçe güncellenir (P-4.9, P-4.10). Kapak
/// ışığı [eventId]'den seçilir (P-5.7).
class EventPreview extends StatelessWidget {
  const EventPreview({
    super.key,
    required this.eventId,
    required this.title,
    required this.dateKey,
    required this.city,
    required this.today,
  });

  final String eventId;
  final String title;
  final String? dateKey;
  final String city;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final name = title.trim();
    final place = city.trim();
    final date = dateKey == null ? null : formatLongDate(dateKey!);
    final line = switch ((date, place.isEmpty)) {
      (final String d, false) => '$d · $place',
      (final String d, true) => d,
      (null, false) => place,
      (null, true) => EventTexts.dateCityPlaceholder,
    };
    return BannerCard(
      size: BannerSize.preview,
      season: seasonOf(dateKey ?? dateKeyOf(today)),
      light: coverLightOf(eventId),
      title: name.isEmpty ? EventTexts.titlePlaceholder : name,
      titleMuted: name.isEmpty,
      dateLine: line,
      days: dateKey == null ? null : daysUntil(dateKey!, today),
    );
  }
}

/// S06 Yeni düğün (P-4.9).
class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key});

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  late final EventFormViewModel _vm = EventFormViewModel(
    () => ref.read(eventRepositoryProvider),
  );
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _date = TextEditingController();
  final _city = TextEditingController();
  final _cityFocus = FocusNode();

  /// Tarih alanı klavyenin "sonraki" eylemiyle atlanır (P-4.9).
  final _dateFocus = FocusNode(skipTraversal: true);
  String? _dateKey;

  /// Form açılınca bir kez alınır; önizlemenin ışığı ve oluşturulan düğünün
  /// kimliğidir. Hata sonrası yeniden gönderimde de aynıdır (P-5.5).
  late final String _eventId;
  bool _submitted = false;
  bool _closed = false;

  DateTime get _today => turkeyToday(ref.read(nowProvider)());

  @override
  void initState() {
    super.initState();
    _eventId = _vm.newId();
    _vm.addListener(_onVm);
  }

  void _onVm() {
    if (_vm.done && !_closed && mounted) {
      _closed = true;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Paths.events);
      }
    }
  }

  @override
  void dispose() {
    _vm.removeListener(_onVm);
    _vm.dispose();
    _title.dispose();
    _date.dispose();
    _city.dispose();
    _cityFocus.dispose();
    _dateFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = _today;
    final first = DateTime(today.year, today.month, today.day);
    final last = DateTime(today.year + 10, today.month, today.day);
    final selected = _dateKey;
    final initial = selected == null
        ? first
        : DateTime(
            int.parse(selected.substring(0, 4)),
            int.parse(selected.substring(5, 7)),
            int.parse(selected.substring(8, 10)),
          );
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      currentDate: first,
      initialDate: initial.isBefore(first) ? first : initial,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dateKey = dateKeyOf(picked);
      _date.text = formatDate(_dateKey!);
    });
    _vm.clearMessage();
  }

  void _submit() {
    if (_vm.busy) return;
    setState(() => _submitted = true);
    if (!_form.currentState!.validate()) return;
    final uid = ref.read(sessionProvider).state.user?.uid;
    if (uid == null) return;
    _vm.create(
      WeddingEvent(
        id: _eventId,
        ownerUid: uid,
        title: _title.text.trim(),
        dateKey: _dateKey!,
        city: _city.text.trim(),
        archived: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_vm, _title, _city]),
    builder: (context, _) {
      final today = _today;
      return AccountScaffold(
        title: EventTexts.newEvent,
        showBack: true,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              EventTexts.preview,
              style: TextStyle(fontSize: 12, color: Palette.muted),
            ),
          ),
          const SizedBox(height: 2),
          EventPreview(
            eventId: _eventId,
            title: _title.text,
            dateKey: _dateKey,
            city: _city.text,
            today: today,
          ),
          const SizedBox(height: 12),
          Form(
            key: _form,
            autovalidateMode: _submitted
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            child: FormCard(
              children: [
                if (_vm.error != null) ...[
                  ErrorBox(_vm.error!),
                  const SizedBox(height: 12),
                ],
                AccountField(
                  label: EventTexts.titleLabel,
                  controller: _title,
                  icon: Icons.favorite_border,
                  validator: (value) => titleError(value ?? ''),
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => _vm.clearMessage(),
                  onSubmitted: (_) => _cityFocus.requestFocus(),
                ),
                const SizedBox(height: 12),
                AccountField(
                  label: EventTexts.dateLabel,
                  controller: _date,
                  icon: Icons.calendar_today_outlined,
                  focusNode: _dateFocus,
                  readOnly: true,
                  hintText: EventTexts.pickDay,
                  validator: (_) => dateError(_dateKey, today),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 12),
                AccountField(
                  label: EventTexts.cityLabel,
                  controller: _city,
                  icon: Icons.place_outlined,
                  focusNode: _cityFocus,
                  validator: (value) => cityError(value ?? ''),
                  textCapitalization: TextCapitalization.words,
                  action: TextInputAction.done,
                  onChanged: (_) => _vm.clearMessage(),
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const InfoNote(
            EventTexts.lockNote,
            icon: Icons.lock_outline,
            live: false,
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: EventTexts.create,
            busyLabel: EventTexts.creating,
            busy: _vm.busy,
            onPressed: _submit,
          ),
        ],
      );
    },
  );
}
