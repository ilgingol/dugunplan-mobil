import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../account/presentation/texts.dart';
import '../domain/event_repository.dart';
import '../domain/event_rules.dart';
import '../domain/organizer_code.dart';
import '../domain/organizer_code_repository.dart';
import 'event_texts.dart';

enum SettingsOp { save, assign, remove, archive }

/// S06 düğün ayarları işlemleri (P-4.10). Ekran kapandıktan sonra durum
/// yazmaz. Bir işlem sürerken yeni işlem başlamaz.
class EventSettingsViewModel extends ChangeNotifier {
  EventSettingsViewModel({
    required this.eventId,
    required this.myUid,
    required this._events,
    required this._codes,
    this.ackTimeout = const Duration(seconds: 10),
  });

  final String eventId;
  final String myUid;
  final EventRepository Function() _events;
  final OrganizerCodeRepository Function() _codes;
  final Duration ackTimeout;

  SettingsOp? _busy;
  int _gen = 0;
  Timer? _timer;
  bool _disposed = false;
  int _lookupGen = 0;

  /// Form kartının hata kutusu ve notu (kaydetme, arşivleme).
  String? formError;
  String? formNote;

  /// Organizatör kartının hata kutusu ve notu.
  String? cardError;
  String? cardNote;

  /// Kod alanının hata metni.
  String? codeError;

  /// Bulunan ve eklenebilecek organizatör kodu.
  OrganizerCode? found;
  bool checking = false;

  /// Arşivleme onaylandı veya süre doldu; sayfa kapanır.
  bool archived = false;

  SettingsOp? get busy => _busy;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _run(
    SettingsOp op,
    Future<void> Function() action, {
    required void Function() onAck,
    required void Function(EventFailure failure) onError,
    required void Function() onTimeout,
  }) async {
    if (_busy != null) return;
    final gen = ++_gen;
    _busy = op;
    _notify();
    _timer?.cancel();
    _timer = Timer(ackTimeout, () {
      if (gen != _gen || _busy != op) return;
      // Onay gelmedi: gösterge biter, düğmeler normal kurala döner.
      _busy = null;
      onTimeout();
      _notify();
    });
    try {
      await action();
      if (gen == _gen) onAck();
    } catch (e) {
      if (gen == _gen) onError(failureOf(e));
    } finally {
      if (gen == _gen) {
        _timer?.cancel();
        _busy = null;
        _notify();
      }
    }
  }

  Future<void> save(String title, String city) {
    formError = formNote = null;
    return _run(
      SettingsOp.save,
      () => _events().updateDetails(eventId, title, city),
      onAck: () => formNote = EventTexts.saved,
      onError: (failure) {
        formNote = null;
        formError = eventMessage(failure);
      },
      onTimeout: () => formNote = AccountTexts.notAcknowledged,
    );
  }

  /// Alan değişince önceki sonuç, alan hatası ve kart hata kutusu silinir;
  /// geçerli kodda lookup kendiliğinden yapılır.
  Future<void> codeChanged(String text) async {
    final gen = ++_lookupGen;
    found = null;
    codeError = null;
    cardError = null;
    checking = false;
    final code = normalizeOrganizerCode(text);
    if (code == null) {
      if (text.replaceAll('-', '').length >= 8) codeError = EventTexts.badCode;
      _notify();
      return;
    }
    checking = true;
    _notify();
    try {
      final result = await _codes().lookup(code);
      if (gen != _lookupGen) return;
      if (result == null || result.uid == myUid) {
        codeError = EventTexts.badCode;
      } else {
        found = result;
      }
    } catch (e) {
      if (gen != _lookupGen) return;
      cardError = eventMessage(failureOf(e));
    }
    checking = false;
    _notify();
  }

  void _resetCode() {
    _lookupGen++;
    found = null;
    codeError = null;
    checking = false;
  }

  Future<void> assign() {
    final code = found;
    if (code == null) return Future.value();
    cardError = cardNote = null;
    return _run(
      SettingsOp.assign,
      () => _events().assignOrganizer(eventId, code),
      onAck: () {
        cardNote = EventTexts.added;
        _resetCode();
      },
      onError: (failure) {
        cardNote = null;
        if (failure == EventFailure.permissionDenied) {
          // Kod yenilenmiş, ad değişmiş veya organizatör etkin değil.
          found = null;
          codeError = EventTexts.badCode;
        } else {
          cardError = eventMessage(failure);
        }
      },
      onTimeout: () => cardNote = AccountTexts.notAcknowledged,
    );
  }

  Future<void> remove() {
    cardError = cardNote = null;
    _resetCode();
    return _run(
      SettingsOp.remove,
      () => _events().removeOrganizer(eventId),
      onAck: () => cardNote = EventTexts.removed,
      onError: (failure) {
        cardNote = null;
        cardError = eventMessage(failure);
      },
      onTimeout: () => cardNote = AccountTexts.notAcknowledged,
    );
  }

  Future<void> archive() {
    formError = formNote = null;
    return _run(
      SettingsOp.archive,
      () => _events().archive(eventId),
      onAck: () => archived = true,
      onError: (failure) => formError = eventMessage(failure),
      onTimeout: () => archived = true,
    );
  }

  void clearFormMessage() {
    if (formError == null && formNote == null) return;
    formError = formNote = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
