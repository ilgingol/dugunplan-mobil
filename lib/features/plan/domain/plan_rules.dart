/// S07 Plan özetinin saf kuralları (P-5.3). Flutter ve Firebase kullanmaz.
///
/// Bekleyen yazması olan belge (yeni ya da düzenlenmiş) toplamlara ve
/// sayılara katılmaz; Firestore yerel görüntüde onaylı eski değeri vermez.
/// Görev listesi toplam olmadığı için bekleyen görev sıralamaya katılır.
library;

import '../../../core/model/synced.dart';
import '../../budget/domain/budget.dart';
import '../../budget/domain/expense.dart';
import '../../events/domain/event_rules.dart';
import '../../guests/domain/guest.dart';
import '../../guests/domain/rsvp.dart';
import '../../seating/domain/seating_table.dart';
import '../../tasks/domain/plan_task.dart';

bool _anyPending(Iterable<Synced<Object?>> items) =>
    items.any((i) => i.hasPendingWrites);

class BudgetSummary {
  const BudgetSummary({
    required this.spent,
    required this.target,
    required this.hasPending,
  });

  /// Onaylı giderlerin toplamı (kuruş).
  final int spent;

  /// Hedef (kuruş); bütçe belgesi yoksa null.
  final int? target;
  final bool hasPending;

  /// Aşağı yuvarlanmış yüzde; hedef yoksa null.
  int? get percent => target == null ? null : spent * 100 ~/ target!;

  /// Kalan; hedef yoksa veya aşıldıysa null.
  int? get remaining =>
      target != null && spent <= target! ? target! - spent : null;

  /// Aşım; hedef yoksa veya aşılmadıysa null.
  int? get over => target != null && spent > target! ? spent - target! : null;

  /// Hedef yok ve onaylı gider yok.
  bool get noTarget => target == null && spent == 0;
}

BudgetSummary budgetSummaryOf(
  SyncedDoc<Budget>? budget,
  List<Synced<Expense>> expenses,
) {
  var spent = 0;
  for (final e in expenses) {
    if (!e.hasPendingWrites) spent += e.value.amountKurus;
  }
  final item = budget?.item;
  return BudgetSummary(
    spent: spent,
    target: item?.value.targetKurus,
    hasPending: (item?.hasPendingWrites ?? false) || _anyPending(expenses),
  );
}

class AttendanceSummary {
  const AttendanceSummary({
    required this.attending,
    required this.pending,
    required this.declined,
    required this.hasPending,
  });

  final int attending;
  final int pending;
  final int declined;
  final bool hasPending;

  int get total => attending + pending + declined;
}

/// Onaylı davetlilerin durumları; yanıtı olmayan bekliyor sayılır.
Map<String, RsvpStatus> _statuses(
  List<Synced<Guest>> guests,
  List<Synced<Rsvp>> rsvps,
) {
  final answers = <String, RsvpStatus>{
    for (final r in rsvps)
      if (!r.hasPendingWrites) r.value.guestId: r.value.status,
  };
  return {
    for (final g in guests)
      if (!g.hasPendingWrites)
        g.value.id: answers[g.value.id] ?? RsvpStatus.pending,
  };
}

AttendanceSummary attendanceOf(
  List<Synced<Guest>> guests,
  List<Synced<Rsvp>> rsvps,
) {
  final statuses = _statuses(guests, rsvps).values;
  int count(RsvpStatus s) => statuses.where((v) => v == s).length;
  return AttendanceSummary(
    attending: count(RsvpStatus.attending),
    pending: count(RsvpStatus.pending),
    declined: count(RsvpStatus.declined),
    hasPending: _anyPending(guests) || _anyPending(rsvps),
  );
}

class SeatingSummary {
  const SeatingSummary({
    required this.tableCount,
    required this.attending,
    required this.seated,
    required this.hasPending,
  });

  final int tableCount;
  final int attending;
  final int seated;
  final bool hasPending;
}

SeatingSummary seatingOf(
  List<Synced<SeatingTable>> tables,
  List<Synced<Guest>> guests,
  List<Synced<Rsvp>> rsvps,
) {
  final statuses = _statuses(guests, rsvps);
  // P-8.1: tableId'si okunmuş ve onaylı bir masayı göstermeyen (sahipsiz)
  // davetli yerleşmiş sayılmaz.
  final confirmed = {
    for (final t in tables)
      if (!t.hasPendingWrites) t.value.id,
  };
  var seated = 0;
  for (final g in guests) {
    final tableId = g.value.tableId;
    if (g.hasPendingWrites || tableId == null) continue;
    if (!confirmed.contains(tableId)) continue;
    if (statuses[g.value.id] == RsvpStatus.attending) seated++;
  }
  return SeatingSummary(
    tableCount: tables.where((t) => !t.hasPendingWrites).length,
    attending: statuses.values.where((s) => s == RsvpStatus.attending).length,
    seated: seated,
    hasPending:
        _anyPending(tables) || _anyPending(guests) || _anyPending(rsvps),
  );
}

class TaskSummary {
  const TaskSummary({
    required this.open,
    required this.total,
    required this.hasPending,
  });

  /// Tamamlanmamış görevler, sıralı.
  final List<PlanTask> open;
  final int total;
  final bool hasPending;

  PlanTask? get next => open.isEmpty ? null : open.first;
  List<PlanTask> get following => open.skip(1).take(2).toList();
  bool get empty => total == 0;
  bool get allDone => total > 0 && open.isEmpty;
}

/// Tarihliler artan sırada (en eski geciken başta), sonra tarihsizler;
/// eşitlikte başlık, sonra kimlik.
int compareTasks(PlanTask a, PlanTask b) {
  final da = a.dueDate;
  final db = b.dueDate;
  if (da != db) {
    if (da == null) return 1;
    if (db == null) return -1;
    return da.compareTo(db);
  }
  final byTitle = a.title.compareTo(b.title);
  return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
}

TaskSummary tasksOf(List<Synced<PlanTask>> tasks) {
  final open = [
    for (final t in tasks)
      if (!t.value.done) t.value,
  ]..sort(compareTasks);
  return TaskSummary(
    open: List.unmodifiable(open),
    total: tasks.length,
    hasPending: _anyPending(tasks),
  );
}

/// "26 Aralık"; 183 gün veya daha uzaksa "26 Aralık 2027".
String shortDate(String dateKey, DateTime today) {
  if (daysUntil(dateKey, today).abs() >= 183) return formatDate(dateKey);
  final parts = dateKey.split('-');
  return '${int.parse(parts[2])} ${monthNames[int.parse(parts[1]) - 1]}';
}

/// Görevin tarih satırı: "3 gün sonra · 26 Aralık", "2 gün gecikti · 21 Aralık".
String dueText(String dateKey, DateTime today) {
  final d = daysUntil(dateKey, today);
  final date = shortDate(dateKey, today);
  final String lead;
  if (d < 0) {
    lead = '${-d} gün gecikti';
  } else if (d == 0) {
    lead = 'Bugün';
  } else if (d == 1) {
    lead = 'Yarın';
  } else if (d <= 13) {
    lead = '$d gün sonra';
  } else if (d <= 59) {
    lead = '${d ~/ 7} hafta sonra';
  } else if (d <= 364) {
    lead = '${d ~/ 30} ay sonra';
  } else {
    lead = '${d ~/ 365} yıl sonra';
  }
  return '$lead · $date';
}

/// Sayıya Türkçe iyelik eki: 40 → "40'ı", 2 → "2'si", 100 → "100'ü".
/// Ek, sayının okunuşundaki son kelimeye göre seçilir.
String possessive(int n) {
  const ones = ['', 'i', 'si', 'ü', 'ü', 'i', 'sı', 'si', 'i', 'u'];
  const tens = ['', 'u', 'si', 'u', 'ı', 'si', 'ı', 'i', 'i', 'ı'];
  final String suffix;
  if (n == 0) {
    suffix = 'ı';
  } else if (n % 10 != 0) {
    suffix = ones[n % 10];
  } else if (n ~/ 10 % 10 != 0) {
    suffix = tens[n ~/ 10 % 10];
  } else if (n ~/ 100 % 10 != 0) {
    suffix = 'ü';
  } else if (n ~/ 1000 % 1000 != 0) {
    suffix = 'i';
  } else {
    suffix = 'u';
  }
  return "$n'$suffix";
}
