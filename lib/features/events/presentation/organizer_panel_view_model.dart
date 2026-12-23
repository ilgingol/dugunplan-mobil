import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../account/presentation/texts.dart';
import '../domain/event_repository.dart';
import '../domain/event_rules.dart';
import '../domain/organizer_code.dart';
import '../domain/organizer_code_repository.dart';
import 'event_texts.dart';

/// S21 kod kartının durumu (P-4.11).
///
/// Önbellekten gelen dolu liste hemen gösterilir. Sunucudan boş liste gelirse
/// abonelik başına bir kez kod oluşturulur; aynı anda en çok bir create
/// çalışır. 10 saniyede kod yoksa, akış hata verirse veya create başarısız
/// olursa "Kod alınamadı." gösterilir; sonradan gelen kod bunun yerini alır.
class OrganizerPanelViewModel extends ChangeNotifier {
  OrganizerPanelViewModel({
    required this.uid,
    required this._name,
    required this._codes,
    required this._share,
    this.timeout = const Duration(seconds: 10),
    this.copiedFor = const Duration(seconds: 2),
  }) {
    _subscribe();
  }

  final String uid;
  final String Function() _name;
  final OrganizerCodeRepository Function() _codes;
  final Future<void> Function(String text) _share;
  final Duration timeout;
  final Duration copiedFor;

  OrganizerCode? _code;
  bool _failed = false;
  bool _creating = false;
  bool _createdThisRound = false;
  bool _regenerating = false;
  bool _copied = false;
  String? error;
  final _synced = <String>{};
  StreamSubscription<OwnCodeSnapshot>? _sub;
  Timer? _timer;
  Timer? _copiedTimer;
  bool _disposed = false;

  OrganizerCode? get code => _code;
  bool get failed => _code == null && _failed;
  bool get regenerating => _regenerating;
  bool get copied => _copied;

  /// Kod kartındaki düğmeler yalnız kod varken ve işlem yokken etkindir.
  bool get actionsEnabled => _code != null && !_regenerating;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _subscribe() {
    _sub?.cancel();
    _timer?.cancel();
    _failed = false;
    _createdThisRound = false;
    if (_code == null) _timer = Timer(timeout, _onTimeout);
    _sub = _codes().watchOwn(uid).listen(_onSnapshot, onError: _onError);
  }

  void _onSnapshot(OwnCodeSnapshot snapshot) {
    final codes = [...snapshot.codes]..sort((a, b) => a.code.compareTo(b.code));
    if (codes.isNotEmpty) {
      _code = codes.first;
      _failed = false;
      _timer?.cancel();
      _notify();
      if (!snapshot.isFromCache) _syncName();
      return;
    }
    _code = null;
    _notify();
    if (!snapshot.isFromCache) _createOnce();
  }

  void _onTimeout() {
    if (_code != null) return;
    _failed = true;
    _notify();
  }

  void _onError(Object error) {
    _timer?.cancel();
    _sub?.cancel();
    _sub = null;
    _failed = true;
    _notify();
  }

  Future<void> _createOnce() async {
    if (_creating || _createdThisRound) return;
    _createdThisRound = true;
    _creating = true;
    try {
      await _codes().create(uid, _name());
    } catch (_) {
      _failed = true;
      _notify();
    } finally {
      _creating = false;
    }
  }

  /// Gösterilen koddaki ad kesinleşmiş addan farklıysa (kod, ad) çifti başına
  /// bir kez eşitler; hata gösterilmez.
  void _syncName() {
    final code = _code;
    final name = _name();
    if (code == null || name.isEmpty || code.displayName == name) return;
    if (!_synced.add('${code.code}|$name')) return;
    _codes().syncName(code.code, name).catchError((Object _) {});
  }

  /// Kesinleşmiş ad değişince çağrılır.
  void nameChanged() => _syncName();

  /// "Tekrar dene": abonelik yeniden başlar; gerekirse create yeniden denenir.
  void retry() {
    error = null;
    _subscribe();
    _notify();
  }

  Future<void> copy() async {
    final code = _code;
    if (code == null || !actionsEnabled) return;
    error = null;
    await Clipboard.setData(
      ClipboardData(text: formatOrganizerCode(code.code)),
    );
    _copied = true;
    _notify();
    _copiedTimer?.cancel();
    _copiedTimer = Timer(copiedFor, () {
      _copied = false;
      _notify();
    });
  }

  Future<void> share() async {
    final code = _code;
    if (code == null || !actionsEnabled) return;
    error = null;
    _notify();
    try {
      await _share(organizerShareText(code.code));
    } catch (_) {
      // Paylaşım hatası gösterilmez.
    }
  }

  Future<void> regenerate() async {
    if (!actionsEnabled) return;
    _regenerating = true;
    error = null;
    _notify();
    try {
      await _codes().regenerate(uid, _name());
    } catch (e) {
      error = failureOf(e) == EventFailure.network
          ? AccountTexts.network
          : AccountTexts.unknown;
    } finally {
      _regenerating = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _copiedTimer?.cancel();
    _sub?.cancel();
    super.dispose();
  }
}
