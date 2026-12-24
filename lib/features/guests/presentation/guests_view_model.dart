import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/model/synced.dart';
import '../domain/guest.dart';
import '../domain/rsvp.dart';

/// S10'un sayfaya özel süzgeci (P-7.6). Seçili çipe yeniden dokunmak bir
/// şey değiştirmez; süzgeç "Tümü" (null) ile kalkar.
class GuestsFilter extends ValueNotifier<RsvpStatus?> {
  GuestsFilter() : super(null);

  void select(RsvpStatus? status) => value = status;
}

/// S11'in verisi (P-7.8): davetliler (aynı ad uyarısı için) ve düzenlemede
/// davetlinin ve yanıtının bulunması.
///
/// Form, davetli bulunduğunda ve yanıt akışı o kimliğin yanıtını içeren bir
/// görüntü (önbellekten de olsa) ya da sunucudan bir görüntü verdiğinde
/// dolar ([ready]). Sunucu görüntüsünde davetli yoksa veya [timeout]
/// içinde bulunamazsa [gone] olur. Form dolmadan gelen akış hatası
/// [failure] verir; dolduktan sonraki hatalar yok sayılır.
class GuestFormData extends ChangeNotifier {
  GuestFormData({
    required this.watchGuests,
    required this.watchRsvps,
    this.guestId,
    this.timeout = const Duration(seconds: 10),
  }) {
    _subscribe();
  }

  final Stream<SyncedList<Guest>> Function() watchGuests;
  final Stream<SyncedList<Rsvp>> Function() watchRsvps;

  /// null: yeni davetli; yalnız davetliler dinlenir.
  final String? guestId;
  final Duration timeout;

  List<Synced<Guest>>? _guests;
  Guest? _found;
  RsvpStatus? _foundStatus;
  Guest? _latest;
  RsvpStatus? _latestStatus;
  bool _rsvpReady = false;
  bool _hasRsvp = false;
  DataFailure? _failure;
  bool _gone = false;
  bool _disposed = false;

  /// true iken "sunucuda yok" sayfayı kapatmaz (sayfanın kendi silmesi).
  bool holdGone = false;

  final _subs = <StreamSubscription<Object>>[];
  Timer? _timer;

  /// Son görüntüdeki davetliler; ilk görüntüden önce null.
  List<Synced<Guest>>? get guests => _guests;

  bool get ready => _found != null && _foundStatus != null;

  /// İlk bulunan değerler; alanlar bunlarla bir kez dolar.
  Guest? get found => ready ? _found : null;
  RsvpStatus? get foundStatus => ready ? _foundStatus : null;

  /// Son görüntüdeki değerler; Kaydet bunlarla karşılaştırır.
  Guest? get latest => _latest;
  RsvpStatus? get latestStatus => _latestStatus;

  /// Okunan yanıtlarda bu kimlikte belge var.
  bool get hasRsvp => _hasRsvp;
  DataFailure? get failure => _failure;
  bool get gone => _gone;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _subscribe() {
    _cancel();
    _failure = null;
    final editing = guestId != null;
    if (editing && !ready) _timer = Timer(timeout, _onTimeout);
    _subs.add(watchGuests().listen(_onGuests, onError: _onError));
    if (editing) {
      _subs.add(watchRsvps().listen(_onRsvps, onError: _onError));
    }
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  void _onGuests(SyncedList<Guest> list) {
    _guests = list.items;
    final id = guestId;
    if (id != null) {
      final match = list.items
          .where((g) => g.value.id == id)
          .map((g) => g.value)
          .firstOrNull;
      if (match == null) {
        if (!list.isFromCache && !holdGone) {
          _close();
          return;
        }
      } else {
        _found ??= match;
        _latest = match;
      }
    }
    _checkReady();
    _notify();
  }

  void _onRsvps(SyncedList<Rsvp> list) {
    final match = list.items.where((r) => r.value.id == guestId).firstOrNull;
    _hasRsvp = match != null;
    if (match != null || !list.isFromCache) {
      final status = match?.value.status ?? RsvpStatus.pending;
      _foundStatus ??= status;
      _latestStatus = status;
      _rsvpReady = true;
    }
    _checkReady();
    _notify();
  }

  void _checkReady() {
    if (_found != null && _rsvpReady) {
      _timer?.cancel();
      _timer = null;
      _failure = null;
    }
  }

  void _onTimeout() {
    if (ready) return;
    if (_found == null) {
      _close();
      return;
    }
    // Davetli bulundu ama yanıt gelmedi: O-4'teki network hatası.
    _cancel();
    _failure = DataFailure.network;
    _notify();
  }

  void _onError(Object error) {
    if (guestId == null || ready) return;
    _cancel();
    _failure = error is DataException ? error.failure : DataFailure.unknown;
    _notify();
  }

  void _close() {
    if (_gone) return;
    _gone = true;
    _cancel();
    _notify();
  }

  /// "Tekrar dene": abonelikler ve 10 saniyelik süre yeniden başlar.
  void retry() {
    if (_gone) return;
    _subscribe();
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancel();
    super.dispose();
  }
}
