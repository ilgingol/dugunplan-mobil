import '../../../core/model/synced.dart';
import '../../guests/domain/guest.dart';
import '../../guests/domain/guest_rules.dart';
import '../../guests/domain/rsvp.dart';
import '../../plan/domain/plan_rules.dart';
import 'seat_release.dart';
import 'seating_table.dart';

/// Masa düzeni kuralları (P-8.1). Saf işlevlerdir; Flutter ve Firebase
/// içermez.

/// Bir yerleştirme yazmasındaki en çok kişi (P-8.3'teki belge sınırı).
const seatBatchLimit = 5;

final _chunks = RegExp(r'\d+|\D+');
bool _isDigits(String s) => s.codeUnitAt(0) >= 0x30 && s.codeUnitAt(0) <= 0x39;

int _compareDigits(String a, String b) {
  final x = a.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final y = b.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  if (x.length != y.length) return x.length < y.length ? -1 : 1;
  final c = x.compareTo(y);
  if (c != 0) return c < 0 ? -1 : 1;
  if (a.length != b.length) return a.length < b.length ? -1 : 1;
  return 0;
}

/// Masa adlarının sırası: Türkçe harf sırası, sayılar sayı değeriyle.
int compareTableLabels(String a, String b) {
  final x = _chunks.allMatches(nameKey(a)).map((m) => m[0]!).toList();
  final y = _chunks.allMatches(nameKey(b)).map((m) => m[0]!).toList();
  final n = x.length < y.length ? x.length : y.length;
  for (var i = 0; i < n; i++) {
    final dx = _isDigits(x[i]);
    final dy = _isDigits(y[i]);
    final int c;
    if (dx && dy) {
      c = _compareDigits(x[i], y[i]);
    } else if (dx != dy) {
      c = dx ? -1 : 1;
    } else {
      final xs = x[i];
      final ys = y[i];
      // Biri diğerinin başıysa ve ardından parça geliyorsa kısa olan önce.
      c = xs == ys ? 0 : _textOrder(xs, ys);
    }
    if (c != 0) return c;
  }
  if (x.length != y.length) return x.length < y.length ? -1 : 1;
  return a.compareTo(b);
}

int _textOrder(String a, String b) {
  // compareGuestNames eşit anahtarlarda a.compareTo(b) döner; burada
  // anahtarlar farklıdır.
  final c = compareGuestNames(a, b);
  return c < 0 ? -1 : (c > 0 ? 1 : 0);
}

/// Aynı adlı masa var mı (bekleyenler dahil, [exceptId] hariç).
bool tableNameTaken(
  String name,
  List<Synced<SeatingTable>> tables, {
  String? exceptId,
}) {
  final key = nameKey(name);
  if (key.isEmpty) return false;
  return tables.any(
    (t) => t.value.id != exceptId && nameKey(t.value.label) == key,
  );
}

/// Yeni masa için önerilen ad: "Masa {k}", k = masa sayısı + 1'den başlayıp
/// boş ilk ad.
String defaultTableLabel(List<Synced<SeatingTable>> tables) {
  var k = tables.length + 1;
  while (tableNameTaken('Masa $k', tables)) {
    k++;
  }
  return 'Masa $k';
}

/// S12'de bir masa.
class TableView {
  const TableView({required this.table, required this.seated});

  final Synced<SeatingTable> table;

  /// Masadaki okunmuş davetliler, Türkçe ad sırasıyla.
  final List<GuestRow> seated;

  int get occupied => table.value.guestIds.length;
  int get capacity => table.value.capacity;
  int get free => capacity - occupied;
  bool get full => free <= 0;
}

/// Bütün masalar (bekleyenler dahil), ad sırasıyla.
List<TableView> tableViewsOf(
  List<Synced<SeatingTable>> tables,
  List<Synced<Guest>> guests,
  List<Synced<Rsvp>> rsvps,
) {
  final rows = {
    for (final r in guestRowsOf(guests, rsvps)) r.guest.value.id: r,
  };
  final views = [
    for (final t in tables)
      TableView(
        table: t,
        seated: [
          for (final id in t.value.guestIds)
            if (rows[id] != null) rows[id]!,
        ]..sort(_byName),
      ),
  ];
  views.sort((a, b) {
    final c = compareTableLabels(a.table.value.label, b.table.value.label);
    return c != 0 ? c : a.table.value.id.compareTo(b.table.value.id);
  });
  return views;
}

int _byName(GuestRow a, GuestRow b) {
  final c = compareGuestNames(a.guest.value.name, b.guest.value.name);
  return c != 0 ? c : a.guest.value.id.compareTo(b.guest.value.id);
}

/// Davetli okunmuş bir masada mı; sahipsiz tableId masasız sayılır.
bool isSeated(Guest guest, List<Synced<SeatingTable>> tables) {
  final id = guest.tableId;
  return id != null && tables.any((t) => t.value.id == id);
}

/// Davetlinin masası (okunmuşsa).
SeatingTable? tableOf(Guest guest, List<Synced<SeatingTable>> tables) {
  final id = guest.tableId;
  if (id == null) return null;
  for (final t in tables) {
    if (t.value.id == id) return t.value;
  }
  return null;
}

/// Kişi ekleme adayları: "Geliyor" ve masasız (bekleyenler dahil).
List<GuestRow> unseatedRows(
  List<Synced<Guest>> guests,
  List<Synced<Rsvp>> rsvps,
  List<Synced<SeatingTable>> tables,
) => [
  for (final r in guestRowsOf(guests, rsvps))
    if (r.status == RsvpStatus.attending && !isSeated(r.guest.value, tables)) r,
];

class SeatingTotals {
  const SeatingTotals({
    required this.seats,
    required this.occupied,
    required this.seated,
    required this.unseated,
    required this.hasPending,
  });

  final int seats;
  final int occupied;
  final int seated;
  final int unseated;
  final bool hasPending;

  int get free => seats - occupied;
}

/// Özet kartının sayıları; yalnız onaylı veri (O-4).
SeatingTotals seatingTotals(
  List<Synced<SeatingTable>> tables,
  List<Synced<Guest>> guests,
  List<Synced<Rsvp>> rsvps,
) {
  final confirmed = tables.where((t) => !t.hasPendingWrites);
  final s = seatingOf(tables, guests, rsvps);
  return SeatingTotals(
    seats: confirmed.fold(0, (sum, t) => sum + t.value.capacity),
    occupied: confirmed.fold(0, (sum, t) => sum + t.value.guestIds.length),
    seated: s.seated,
    unseated: s.attending - s.seated,
    hasPending: s.hasPending,
  );
}

/// Koltuk bırakma kararı. Yalnız masa akışı en az bir görüntü vermişken
/// çağrılır (P-8.8).
SeatRelease? seatReleaseOf(Guest guest, List<Synced<SeatingTable>> tables) {
  final id = guest.tableId;
  if (id == null) return null;
  return SeatRelease(tables.any((t) => t.value.id == id) ? id : null);
}

String seatCountLabel(int occupied, int capacity) => '$occupied/$capacity';

String freeLabel(int free) => '$free boş koltuk';

const fullLabel = 'Dolu';
