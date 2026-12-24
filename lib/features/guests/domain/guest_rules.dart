import '../../../core/model/synced.dart';
import 'guest.dart';
import 'rsvp.dart';

/// Davetli kuralları (P-7.1): Türkçe harf dönüşümü, sıra, arama, telefon,
/// satırlar ve sayılar. Saf işlevlerdir.

/// Türkçe küçük harf: İ → i, I → ı.
String trLower(String s) =>
    s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

/// Türkçe büyük harf: i → İ, ı → I.
String trUpper(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

final _spaces = RegExp(r'\s+');

/// Baştaki ve sondaki boşluk kırpılır, aradaki boşluklar teke iner.
String collapse(String s) => s.trim().replaceAll(_spaces, ' ');

/// Aynı ad karşılaştırmasının anahtarı.
String nameKey(String name) => trLower(collapse(name));

const _alphabet = 'abcçdefgğhıijklmnoöpqrsştuüvwxyz';

/// Karakterin sırası: boşluk −1, harfler 0–28, diğerleri harflerden sonra
/// kod birimi sırasıyla.
int _rank(int unit) {
  if (unit == 0x20) return -1;
  final i = _alphabet.indexOf(String.fromCharCode(unit));
  return i >= 0 ? i : _alphabet.length + unit;
}

/// Türkçe alfabe sırası (P-7.1).
int compareGuestNames(String a, String b) {
  final x = nameKey(a).codeUnits;
  final y = nameKey(b).codeUnits;
  final n = x.length < y.length ? x.length : y.length;
  for (var i = 0; i < n; i++) {
    final d = _rank(x[i]) - _rank(y[i]);
    if (d != 0) return d < 0 ? -1 : 1;
  }
  if (x.length != y.length) return x.length < y.length ? -1 : 1;
  return a.compareTo(b);
}

/// Harf başlığı: ilk harf büyük; harf değilse "#".
String letterOf(String name) {
  final key = trLower(collapse(name));
  if (key.isEmpty) return '#';
  final first = key[0];
  return _alphabet.contains(first) ? trUpper(first) : '#';
}

/// İlk iki kelimenin baş harfleri.
String initialsOf(String name) {
  final words = collapse(name).split(' ').where((w) => w.isNotEmpty);
  return trUpper(words.take(2).map((w) => w[0]).join());
}

enum PhoneError { invalid }

class PhoneInput {
  const PhoneInput({this.value, this.error});

  /// Sıkıştırılmış telefon; boş girişte null.
  final String? value;
  final PhoneError? error;
}

final _phone = RegExp(r'^\+?[0-9]{10,15}$');

/// Telefon girişi (docs/04): boşluklar silinir, + ile 10–15 rakam.
PhoneInput parsePhone(String input) {
  final compact = input.replaceAll(_spaces, '');
  if (compact.isEmpty) return const PhoneInput();
  if (!_phone.hasMatch(compact)) {
    return const PhoneInput(error: PhoneError.invalid);
  }
  return PhoneInput(value: compact);
}

/// "0XXX XXX XX XX" veya "+90 XXX XXX XX XX"; diğerleri olduğu gibi.
String formatPhone(String phone) {
  String groups(String d) =>
      '${d.substring(0, 3)} ${d.substring(3, 6)} '
      '${d.substring(6, 8)} ${d.substring(8, 10)}';
  if (RegExp(r'^0\d{10}$').hasMatch(phone)) {
    return '0${groups(phone.substring(1))}';
  }
  if (RegExp(r'^\+90\d{10}$').hasMatch(phone)) {
    return '+90 ${groups(phone.substring(3))}';
  }
  return phone;
}

String sideLabel(GuestSide side) => switch (side) {
  GuestSide.bride => 'Gelin tarafı',
  GuestSide.groom => 'Damat tarafı',
  GuestSide.both => 'Ortak',
};

String statusLabel(RsvpStatus status) => switch (status) {
  RsvpStatus.attending => 'Geliyor',
  RsvpStatus.pending => 'Bekliyor',
  RsvpStatus.declined => 'Gelmiyor',
};

/// Ekrandaki yanıt sırası.
const statusOrder = [
  RsvpStatus.attending,
  RsvpStatus.pending,
  RsvpStatus.declined,
];

/// S10'un bir satırı.
class GuestRow {
  const GuestRow({
    required this.guest,
    required this.status,
    required this.pending,
    required this.hasRsvp,
  });

  final Synced<Guest> guest;
  final RsvpStatus status;

  /// Davetlinin veya yanıtının bekleyen yazması var.
  final bool pending;

  /// Okunan yanıtlarda bu kimlikte belge var.
  final bool hasRsvp;
}

/// Bütün davetliler (bekleyenler dahil), Türkçe sırayla.
List<GuestRow> guestRowsOf(
  List<Synced<Guest>> guests,
  List<Synced<Rsvp>> rsvps,
) {
  final answers = {for (final r in rsvps) r.value.guestId: r};
  final rows = [
    for (final g in guests)
      GuestRow(
        guest: g,
        status: answers[g.value.id]?.value.status ?? RsvpStatus.pending,
        pending:
            g.hasPendingWrites ||
            (answers[g.value.id]?.hasPendingWrites ?? false),
        hasRsvp: answers.containsKey(g.value.id),
      ),
  ];
  rows.sort((a, b) {
    final c = compareGuestNames(a.guest.value.name, b.guest.value.name);
    return c != 0 ? c : a.guest.value.id.compareTo(b.guest.value.id);
  });
  return rows;
}

/// Aramaya uyuyor mu; boş sorgu her adla eşleşir.
bool matchesSearch(String name, String query) {
  final q = trLower(collapse(query));
  return q.isEmpty || nameKey(name).contains(q);
}

class StatusCounts {
  const StatusCounts({
    required this.attending,
    required this.pending,
    required this.declined,
  });

  final int attending;
  final int pending;
  final int declined;

  int get total => attending + pending + declined;

  int of(RsvpStatus s) => switch (s) {
    RsvpStatus.attending => attending,
    RsvpStatus.pending => pending,
    RsvpStatus.declined => declined,
  };
}

StatusCounts statusCounts(List<GuestRow> rows) {
  int count(RsvpStatus s) => rows.where((r) => r.status == s).length;
  return StatusCounts(
    attending: count(RsvpStatus.attending),
    pending: count(RsvpStatus.pending),
    declined: count(RsvpStatus.declined),
  );
}

/// Adı aynı olan ilk davetli (bekleyenler dahil, [exceptId] hariç).
Guest? sameNameGuest(
  String name,
  List<Synced<Guest>> guests, {
  String? exceptId,
}) {
  final key = nameKey(name);
  if (key.isEmpty) return null;
  for (final g in guests) {
    if (g.value.id != exceptId && nameKey(g.value.name) == key) {
      return g.value;
    }
  }
  return null;
}
