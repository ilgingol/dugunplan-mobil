import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/theme.dart';
import '../../account/domain/app_user.dart';
import '../../account/presentation/widgets/account_widgets.dart';
import '../../budget/presentation/budget_view_model.dart';
import '../../events/presentation/event_texts.dart';
import '../../events/presentation/event_view_model.dart';
import '../../events/presentation/widgets/event_widgets.dart';
import '../../seating/domain/seat_release.dart';
import '../../seating/domain/seating_rules.dart';
import '../../seating/presentation/seating_texts.dart';
import '../../seating/presentation/seating_view_model.dart';
import '../domain/guest.dart';
import '../domain/guest_rules.dart';
import '../domain/rsvp.dart';
import 'guests_texts.dart';
import 'guests_view_model.dart';
import 'widgets/guest_widgets.dart';

enum _Action { none, save, saveAndNew, delete }

/// S11 Davetli formu (P-7.8). [guestId] null ise yeni davetlidir.
class GuestFormScreen extends ConsumerStatefulWidget {
  const GuestFormScreen({super.key, required this.eventId, this.guestId});

  final String eventId;
  final String? guestId;

  @override
  ConsumerState<GuestFormScreen> createState() => _GuestFormScreenState();
}

class _GuestFormScreenState extends ConsumerState<GuestFormScreen> {
  late final EventViewModel _event = EventViewModel(
    () => ref.read(eventRepositoryProvider).watch(widget.eventId),
  );
  late final GuestFormData _data = GuestFormData(
    watchGuests: () =>
        ref.read(guestRepositoryProvider).watchGuests(widget.eventId),
    watchRsvps: () =>
        ref.read(guestRepositoryProvider).watchRsvps(widget.eventId),
    guestId: widget.guestId,
  );
  WriteViewModel _write = WriteViewModel();

  /// P-8.8: koltuk bırakma için masalar; formun hazır olmasını beklemez.
  late final GuestTablesFeed _tables = GuestTablesFeed(
    () => ref.read(tableRepositoryProvider).watchTables(widget.eventId),
  );

  /// Yazma başlamadan çıkan hata (masa bilgisi yok).
  String? _blocked;

  /// "Kaydet ve yenisini ekle"den önceki yazmalar; bildirim sırasında
  /// atılamadıkları için sayfa kapanınca atılır.
  final _oldWrites = <WriteViewModel>[];
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _nameFocus = FocusNode();

  /// Yeni davetlinin kimliği; form açılınca bir kez, "Kaydet ve yenisini
  /// ekle"den sonra yeniden alınır.
  late String _id =
      widget.guestId ?? ref.read(guestRepositoryProvider).newGuestId();
  GuestSide? _side;
  RsvpStatus _status = RsvpStatus.pending;
  bool _filled = false;
  bool _submitted = false;
  bool _left = false;
  String? _added;
  _Action _action = _Action.none;

  bool get _editing => widget.guestId != null;

  @override
  void initState() {
    super.initState();
    _event.addListener(_onEvent);
    _data.addListener(_onData);
    _write.addListener(_onWrite);
  }

  void _onEvent() {
    if (_event.closed) {
      _goStart();
      return;
    }
    if (_event.item?.event.archived ?? false) _leave();
  }

  void _onData() {
    if (!_editing) return;
    if (_data.gone) {
      _leave();
      return;
    }
    final found = _data.found;
    if (found != null && !_filled) {
      _filled = true;
      _name.text = found.name;
      _phone.text = found.phone == null ? '' : formatPhone(found.phone!);
      _side = found.side;
      _status = _data.foundStatus!;
    }
  }

  void _onWrite() {
    final write = _write;
    if (write.done) {
      if (_action == _Action.saveAndNew) {
        _startNext();
      } else {
        _leave();
      }
      return;
    }
    if (!write.busy && write.error != null) _data.holdGone = false;
  }

  /// "Kaydet ve yenisini ekle" onaylandı: form yeni davetli için boşalır.
  void _startNext() {
    final name = collapse(_name.text);
    _write.removeListener(_onWrite);
    _oldWrites.add(_write);
    setState(() {
      _write = WriteViewModel()..addListener(_onWrite);
      _added = name;
      _name.clear();
      _phone.clear();
      _status = RsvpStatus.pending;
      _submitted = false;
      _action = _Action.none;
      _id = ref.read(guestRepositoryProvider).newGuestId();
    });
    _nameFocus.requestFocus();
  }

  void _goStart() {
    if (_left || !mounted) return;
    _left = true;
    final role = ref.read(sessionProvider).state.shown?.role;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(startPathOf(role));
    });
  }

  /// S10'a döner.
  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        final organizer =
            ref.read(sessionProvider).state.shown?.role == UserRole.organizer;
        context.go(
          organizer
              ? Paths.organizerGuests(widget.eventId)
              : Paths.guests(widget.eventId),
        );
      }
    });
  }

  @override
  void dispose() {
    _event.removeListener(_onEvent);
    _event.dispose();
    _data.removeListener(_onData);
    _data.dispose();
    _tables.dispose();
    _write.removeListener(_onWrite);
    _write.dispose();
    for (final w in _oldWrites) {
      w.dispose();
    }
    _name.dispose();
    _phone.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  bool get _changed {
    final latest = _data.latest;
    if (latest == null) return true;
    return collapse(_name.text) != latest.name ||
        parsePhone(_phone.text).value != latest.phone ||
        _side != latest.side ||
        _status != _data.latestStatus;
  }

  String? _tableNameOf(Guest guest) => tableOf(guest, _tables.tables)?.label;

  Future<void> _save({required bool andNew}) async {
    if (_write.busy) return;
    setState(() {
      _submitted = true;
      _added = null;
      _blocked = null;
    });
    final name = collapse(_name.text);
    final phone = parsePhone(_phone.text);
    if (name.isEmpty || phone.error != null) return;
    Guest guest;
    final RsvpStatus? status;
    SeatRelease? seat;
    final latest = _data.latest;
    if (_editing && latest != null) {
      guest = latest.copyWith(
        name: name,
        phone: phone.value,
        clearPhone: phone.value == null,
        side: _side,
        clearSide: _side == null,
      );
      status = _status != _data.foundStatus ? _status : null;
      // P-8.8: Geliyor'dan çıkan masalı davetlinin koltuğu boşalır.
      if (latest.tableId != null &&
          _data.foundStatus == RsvpStatus.attending &&
          _status != RsvpStatus.attending) {
        if (!_tables.usable) {
          setState(() => _blocked = SeatingTexts.tablesMissing);
          return;
        }
        final ok = await confirmDialog(
          context,
          title: SeatingTexts.unseatTitle,
          text: SeatingTexts.unseatText(latest.name, _tableNameOf(latest)),
          confirm: SeatingTexts.unseatConfirm(statusLabel(_status)),
        );
        if (!ok || !mounted || _write.busy) return;
        final current = _data.latest ?? latest;
        seat = seatReleaseOf(current, _tables.tables);
        guest = guest.copyWith(clearTableId: true);
      }
    } else {
      guest = Guest(
        id: _id,
        eventId: widget.eventId,
        name: name,
        phone: phone.value,
        side: _side,
      );
      status = _status;
    }
    _action = andNew ? _Action.saveAndNew : _Action.save;
    final toSave = guest;
    _write.run(
      () => ref
          .read(guestRepositoryProvider)
          .saveGuest(toSave, status: status, seat: seat),
    );
  }

  Future<void> _delete() async {
    if (_write.busy) return;
    final latest = _data.latest;
    if (latest == null) return;
    final seated = latest.tableId != null;
    if (seated && !_tables.usable) {
      setState(() => _blocked = SeatingTexts.tablesMissing);
      return;
    }
    setState(() => _blocked = null);
    final ok = await confirmDialog(
      context,
      title: GuestsTexts.deleteTitle,
      text: seated
          ? SeatingTexts.deleteSeatedText(latest.name, _tableNameOf(latest))
          : GuestsTexts.deleteText(latest.name),
      confirm: GuestsTexts.deleteConfirm,
      confirmColor: Palette.error,
    );
    if (!ok || !mounted || _write.busy) return;
    final current = _data.latest ?? latest;
    final seat = seatReleaseOf(current, _tables.tables);
    _action = _Action.delete;
    _data.holdGone = true;
    final hasRsvp = _data.hasRsvp;
    _write.run(
      () => ref
          .read(guestRepositoryProvider)
          .deleteGuest(current.id, hasRsvp: hasRsvp, seat: seat),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      _event,
      _data,
      _tables,
      _write,
      _name,
      _phone,
    ]),
    builder: (context, _) {
      final busy = _write.busy;
      return PopScope(
        canPop: !busy,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: IconButton(
              tooltip: GuestsTexts.close,
              onPressed: busy ? null : () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close),
            ),
            title: Text(
              _editing ? GuestsTexts.editGuest : GuestsTexts.newGuest,
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _body(busy),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _body(bool busy) {
    final failure = _event.failure;
    if (failure != null) {
      return LoadErrorView(
        title: EventTexts.eventError,
        failure: failure,
        onRetry: () {
          _event.retry();
          _data.retry();
        },
      );
    }
    if (_editing && !_data.ready) {
      final readFailure = _data.failure;
      if (readFailure != null) {
        return GuestsErrorCard(
          name: GuestsTexts.guestName,
          failure: readFailure,
          onRetry: _data.retry,
        );
      }
      return Semantics(
        label: GuestsTexts.guestLoading,
        container: true,
        child: const SkeletonBox(height: 200, radius: 16),
      );
    }
    final nameEmpty = collapse(_name.text).isEmpty;
    final phoneError = parsePhone(_phone.text).error;
    final guests = _data.guests;
    final same = guests == null
        ? null
        : sameNameGuest(_name.text, guests, exceptId: widget.guestId);
    final canSave = !busy && (!_editing || _changed);
    void edited() {
      _write.clearError();
      if (_blocked != null) setState(() => _blocked = null);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if ((_blocked ?? _write.error) != null) ...[
          ErrorBox((_blocked ?? _write.error)!),
          const SizedBox(height: 14),
        ],
        if (_added != null) ...[
          _AddedLine(name: _added!),
          const SizedBox(height: 14),
        ],
        AccountField(
          label: GuestsTexts.nameField,
          controller: _name,
          focusNode: _nameFocus,
          icon: Icons.person_outline,
          maxLength: 80,
          showCounter: true,
          textCapitalization: TextCapitalization.words,
          errorText: _submitted && nameEmpty ? GuestsTexts.nameEmpty : null,
          onChanged: (_) => edited(),
        ),
        if (same != null) ...[
          const SizedBox(height: 7),
          _SameNameNote(name: same.name),
        ],
        const SizedBox(height: 14),
        AccountField(
          label: GuestsTexts.phoneField,
          controller: _phone,
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          hintText: GuestsTexts.phoneHint,
          errorText: _submitted && phoneError != null
              ? GuestsTexts.phoneInvalid
              : null,
          onChanged: (_) => edited(),
        ),
        const SizedBox(height: 14),
        const GroupLabel(GuestsTexts.side),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final (i, side) in GuestSide.values.indexed) ...[
              if (i > 0) const SizedBox(width: 7),
              Expanded(
                child: SideChip(
                  side: side,
                  selected: _side == side,
                  onTap: () {
                    edited();
                    setState(() => _side = _side == side ? null : side);
                  },
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        const GroupLabel(GuestsTexts.status),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, status) in statusOrder.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: ResponseTile(
                  status: status,
                  selected: _status == status,
                  onTap: () {
                    edited();
                    setState(() => _status = status);
                  },
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: GuestsTexts.save,
          busyLabel: GuestsTexts.saving,
          busy: busy && _action == _Action.save,
          onPressed: canSave ? () => _save(andNew: false) : null,
        ),
        if (!_editing) ...[
          const SizedBox(height: 10),
          SecondaryButton(
            label: GuestsTexts.saveAndNew,
            busyLabel: GuestsTexts.saving,
            busy: busy && _action == _Action.saveAndNew,
            icon: Icons.person_add_alt_outlined,
            onPressed: busy ? null : () => _save(andNew: true),
          ),
          const SizedBox(height: 12),
          const Text(
            GuestsTexts.formHelp,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Palette.muted),
          ),
        ],
        if (_editing) ...[
          const SizedBox(height: 6),
          Center(
            child: TextButton.icon(
              onPressed: busy ? null : _delete,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: Palette.error,
              ),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(
                busy && _action == _Action.delete
                    ? GuestsTexts.deleting
                    : GuestsTexts.delete,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// "Kaydet ve yenisini ekle"den sonraki başarı satırı; canlı bölge.
class _AddedLine extends StatelessWidget {
  const _AddedLine({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: Row(
      children: [
        const ExcludeSemantics(
          child: Icon(
            Icons.check_circle_outline,
            size: 16,
            color: Palette.success,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            GuestsTexts.added(name),
            style: const TextStyle(fontSize: 13, color: Palette.success),
          ),
        ),
      ],
    ),
  );
}

/// Aynı ad uyarısı (P-7.8); kaydı engellemez.
class _SameNameNote extends StatelessWidget {
  const _SameNameNote({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palette.noteBox,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Icon(Icons.info_outline, size: 17, color: Palette.noteText),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              GuestsTexts.sameName(name),
              style: const TextStyle(fontSize: 12.5, color: Palette.noteText),
            ),
          ),
        ],
      ),
    ),
  );
}
