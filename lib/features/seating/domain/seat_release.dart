/// Koltuk bırakma (P-8.1): davetlinin tableId'si kaldırılır; [tableId]
/// doluysa aynı toplu yazmada o masanın guestIds listesinden de çıkarılır.
/// tableId null ise masa belgesi okunan masalarda yoktur (silinmiş).
class SeatRelease {
  const SeatRelease(this.tableId);

  final String? tableId;

  @override
  bool operator ==(Object other) =>
      other is SeatRelease && other.tableId == tableId;

  @override
  int get hashCode => tableId.hashCode;

  @override
  String toString() => 'SeatRelease($tableId)';
}
