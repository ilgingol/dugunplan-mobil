import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/model/synced.dart';
import '../../guests/domain/guest_rules.dart';
import '../domain/seating_rules.dart';
import '../domain/seating_table.dart';

/// S12'nin pencerelere verdiği anlık görüntü (P-8.7).
class SeatingSnapshot {
  const SeatingSnapshot({
    required this.views,
    required this.unseated,
    required this.writable,
  });

  /// tableViewsOf sırasıyla bütün masalar.
  final List<TableView> views;

  /// Kişi ekleme adayları (unseatedRows).
  final List<GuestRow> unseated;
  final bool writable;

  TableView? viewOf(String tableId) {
    for (final v in views) {
      if (v.table.value.id == tableId) return v;
    }
    return null;
  }

  /// Davetlinin oturduğu masa.
  TableView? viewOfGuest(String guestId) {
    for (final v in views) {
      if (v.table.value.guestIds.contains(guestId)) return v;
    }
    return null;
  }
}

/// S12'nin sayfaya özel görünüm seçimi (P-8.6); varsayılan Plan.
class SeatingViewChoice extends ValueNotifier<bool> {
  SeatingViewChoice() : super(false);

  bool get list => value;

  void select({required bool list}) => value = list;
}

/// Masa formunun verisi (P-8.8).
///
/// Yeni masada yalnız aynı ad denetimi ve önerilen ad için masaları tutar;
/// akış hatası ekranı değiştirmez. Düzenlemede masa bulunduğunda (önbellekten
/// de olsa) [ready] olur; sunucu görüntüsünde masa yoksa veya [timeout]
/// içinde bulunamazsa [gone] olur. Form dolmadan gelen akış hatası
/// [failure] verir; dolduktan sonraki hatalar yok sayılır.
class TableFormData extends ChangeNotifier {
  TableFormData({
    required this.watchTables,
    this.tableId,
    this.timeout = const Duration(seconds: 10),
  }) {
    _subscribe();
  }

  final Stream<SyncedList<SeatingTable>> Function() watchTables;

  /// null: yeni masa.
  final String? tableId;
  final Duration timeout;

  List<Synced<SeatingTable>> _tables = const [];
  bool _settled = false;
  SeatingTable? _found;
  SeatingTable? _latest;
  DataFailure? _failure;
  bool _gone = false;
  bool _disposed = false;

  /// true iken "sunucuda yok" sayfayı kapatmaz (sayfanın kendi silmesi).
  bool holdGone = false;

  StreamSubscription<Object>? _sub;
  Timer? _timer;

  /// Son okunan masalar (bekleyenler dahil); ilk görüntüden önce boş.
  List<Synced<SeatingTable>> get tables => _tables;

  /// Sunucu görüntüsü veya masa içeren önbellek görüntüsü geldi.
  bool get settled => _settled;

  bool get ready => _found != null;
  SeatingTable? get found => _found;
  SeatingTable? get latest => _latest;
  DataFailure? get failure => _failure;
  bool get gone => _gone;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _subscribe() {
    _cancel();
    _failure = null;
    if (tableId != null && !ready) _timer = Timer(timeout, _onTimeout);
    _sub = watchTables().listen(_onTables, onError: _onError);
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
    _sub?.cancel();
    _sub = null;
  }

  void _onTables(SyncedList<SeatingTable> list) {
    _tables = list.items;
    if (!list.isFromCache || list.items.isNotEmpty) _settled = true;
    final id = tableId;
    if (id != null) {
      final match = list.items
          .where((t) => t.value.id == id)
          .map((t) => t.value)
          .firstOrNull;
      if (match == null) {
        if (!list.isFromCache && !holdGone) {
          _close();
          return;
        }
      } else {
        _found ??= match;
        _latest = match;
        _timer?.cancel();
        _timer = null;
        _failure = null;
      }
    }
    _notify();
  }

  void _onTimeout() {
    if (!ready) _close();
  }

  void _onError(Object error) {
    if (tableId == null || ready) return;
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

  /// "Tekrar dene": abonelik ve 10 saniyelik süre yeniden başlar.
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

/// S10 ve S11'in masa akışı (P-8.8): ekranın hazır olmasını beklemez;
/// hatası ekranı değiştirmez.
class GuestTablesFeed extends ChangeNotifier {
  GuestTablesFeed(Stream<SyncedList<SeatingTable>> Function() watch) {
    _sub = watch().listen(
      (list) {
        _tables = list.items;
        _notify();
      },
      onError: (Object _) {
        _failed = true;
        _notify();
      },
    );
  }

  StreamSubscription<Object>? _sub;
  List<Synced<SeatingTable>>? _tables;
  bool _failed = false;
  bool _disposed = false;

  /// Son okunan masalar; görüntü gelmeden veya hatadan sonra yazma için
  /// kullanılmaz.
  List<Synced<SeatingTable>> get tables => _tables ?? const [];

  /// Koltuk bırakan yazmalar yalnız bu true iken yapılır.
  bool get usable => _tables != null && !_failed;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
