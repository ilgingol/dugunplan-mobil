import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../domain/event_repository.dart';
import '../domain/event_rules.dart';
import 'event_form_screen.dart';
import 'event_settings_view_model.dart';
import 'event_texts.dart';
import 'widgets/event_widgets.dart';

final _trailingCode = RegExp(r'[A-Za-z0-9]{4}-?[A-Za-z0-9]{4}$');
final _lowerAscii = RegExp('[a-z]');

/// Organizatör kodu alanının biçimlendiricileri (P-4.10), sırasıyla.
final organizerCodeFormatters = <TextInputFormatter>[
  // Paylaşılan metin yapıştırılınca yalnız sondaki kod kalır.
  TextInputFormatter.withFunction((oldValue, newValue) {
    final text = newValue.text;
    if (text.length <= 9) return newValue;
    final match = _trailingCode.firstMatch(text);
    if (match == null) return newValue;
    final code = match.group(0)!;
    return TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
  }),
  FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9-]')),
  TextInputFormatter.withFunction(
    (oldValue, newValue) => newValue.copyWith(
      text: newValue.text.replaceAllMapped(
        _lowerAscii,
        (m) => m.group(0)!.toUpperCase(),
      ),
    ),
  ),
];

/// S06 Düğün ayarları görünümü (P-4.10); yalnız içerik öğelerini verir.
class EventSettingsView extends ConsumerStatefulWidget {
  const EventSettingsView({
    super.key,
    required this.item,
    required this.onArchived,
  });

  final EventItem item;
  final VoidCallback onArchived;

  @override
  ConsumerState<EventSettingsView> createState() => _EventSettingsViewState();
}

class _EventSettingsViewState extends ConsumerState<EventSettingsView> {
  late final EventSettingsViewModel _vm = EventSettingsViewModel(
    eventId: widget.item.event.id,
    myUid: ref.read(sessionProvider).state.user?.uid ?? '',
    events: () => ref.read(eventRepositoryProvider),
    codes: () => ref.read(organizerCodeRepositoryProvider),
  );
  late final _title = TextEditingController(text: widget.item.event.title);
  late final _city = TextEditingController(text: widget.item.event.city);
  final _code = TextEditingController();
  final _cityFocus = FocusNode();
  bool _titleEdited = false;
  bool _cityEdited = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onVm);
  }

  void _onVm() {
    if (_vm.archived && !_left) {
      _left = true;
      widget.onArchived();
    }
  }

  @override
  void didUpdateWidget(EventSettingsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Canlı güncelleme kullanıcının değiştirdiği alanı ezmez.
    final event = widget.item.event;
    if (!_titleEdited && _title.text != event.title) _title.text = event.title;
    if (!_cityEdited && _city.text != event.city) _city.text = event.city;
  }

  @override
  void dispose() {
    _vm.removeListener(_onVm);
    _vm.dispose();
    _title.dispose();
    _city.dispose();
    _code.dispose();
    _cityFocus.dispose();
    super.dispose();
  }

  bool get _canSave {
    final event = widget.item.event;
    final title = _title.text.trim();
    final city = _city.text.trim();
    return _vm.busy == null &&
        (title != event.title || city != event.city) &&
        titleError(_title.text) == null &&
        cityError(_city.text) == null;
  }

  void _save() {
    if (_canSave) _vm.save(_title.text, _city.text);
  }

  Future<void> _archive() async {
    if (_vm.busy != null) return;
    final ok = await confirmDialog(
      context,
      title: EventTexts.archiveTitle,
      text: EventTexts.archiveText,
      confirm: EventTexts.archiveConfirm,
      confirmColor: Palette.error,
    );
    if (ok && mounted) _vm.archive();
  }

  void _remove() {
    _code.clear();
    _vm.remove();
  }

  List<Widget> _organizerCard() {
    final event = widget.item.event;
    final busy = _vm.busy;
    return [
      if (_vm.cardError != null) ...[
        ErrorBox(_vm.cardError!),
        const SizedBox(height: 12),
      ],
      if (event.hasOrganizer) ...[
        OrganizerRow(
          name: event.organizerName!,
          subtitle: EventTexts.thisOrganizer,
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: EventTexts.removeOrganizer,
          busyLabel: EventTexts.removing,
          busy: busy == SettingsOp.remove,
          onPressed: busy == null ? _remove : null,
        ),
      ] else ...[
        AccountField(
          label: EventTexts.codeLabel,
          controller: _code,
          icon: Icons.key_outlined,
          hintText: EventTexts.codeHint,
          helper: EventTexts.codeHelper,
          errorText: _vm.codeError,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          monospace: true,
          inputFormatters: organizerCodeFormatters,
          maxLength: 9,
          action: TextInputAction.done,
          onChanged: _vm.codeChanged,
          onSubmitted: (_) => FocusScope.of(context).unfocus(),
        ),
        if (_vm.checking) ...[
          const SizedBox(height: 10),
          const Row(
            children: [
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 8),
              Text(
                EventTexts.checkingCode,
                style: TextStyle(fontSize: 12, color: Palette.muted),
              ),
            ],
          ),
        ],
        if (_vm.found != null) ...[
          const SizedBox(height: 10),
          OrganizerRow(
            name: _vm.found!.displayName,
            subtitle: EventTexts.organizer,
            check: true,
          ),
        ],
        const SizedBox(height: 10),
        PrimaryButton(
          label: EventTexts.addOrganizer,
          busyLabel: EventTexts.adding,
          busy: busy == SettingsOp.assign,
          onPressed: busy == null && _vm.found != null ? _vm.assign : null,
        ),
      ],
      if (_vm.cardNote != null) ...[
        const SizedBox(height: 12),
        InfoNote(_vm.cardNote!),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_vm, _title, _city]),
    builder: (context, _) {
      final event = widget.item.event;
      final today = turkeyToday(ref.read(nowProvider)());
      final busy = _vm.busy;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EventPreview(
            eventId: event.id,
            title: _title.text,
            dateKey: event.dateKey,
            city: _city.text,
            today: today,
          ),
          const SizedBox(height: 12),
          Form(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: FormCard(
              children: [
                if (_vm.formError != null) ...[
                  ErrorBox(_vm.formError!),
                  const SizedBox(height: 12),
                ],
                AccountField(
                  label: EventTexts.titleLabel,
                  controller: _title,
                  icon: Icons.favorite_border,
                  validator: (value) => titleError(value ?? ''),
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) {
                    _titleEdited = true;
                    _vm.clearFormMessage();
                  },
                  onSubmitted: (_) => _cityFocus.requestFocus(),
                ),
                const SizedBox(height: 12),
                LockedDateBox(date: formatDate(event.dateKey)),
                const SizedBox(height: 12),
                AccountField(
                  label: EventTexts.cityLabel,
                  controller: _city,
                  icon: Icons.place_outlined,
                  focusNode: _cityFocus,
                  validator: (value) => cityError(value ?? ''),
                  textCapitalization: TextCapitalization.words,
                  action: TextInputAction.done,
                  onChanged: (_) {
                    _cityEdited = true;
                    _vm.clearFormMessage();
                  },
                  onSubmitted: (_) {
                    if (_canSave) {
                      _save();
                    } else {
                      FocusScope.of(context).unfocus();
                    }
                  },
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: EventTexts.save,
                  busyLabel: EventTexts.saving,
                  busy: busy == SettingsOp.save,
                  onPressed: _canSave ? _save : null,
                ),
                if (_vm.formNote != null) ...[
                  const SizedBox(height: 12),
                  InfoNote(_vm.formNote!),
                ],
              ],
            ),
          ),
          const SectionTitle(EventTexts.organizer),
          FormCard(children: _organizerCard()),
          const SizedBox(height: 14),
          Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Palette.error),
              onPressed: busy == null ? _archive : null,
              icon: const Icon(Icons.archive_outlined, size: 18),
              label: const Text(EventTexts.archive),
            ),
          ),
        ],
      );
    },
  );
}
