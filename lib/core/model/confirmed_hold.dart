/// Son onaylı değeri saklar (P-8.12).
///
/// Bekleyen yazması olan görüntü saklanan değeri değiştirmez; böylece
/// sunucu onayı gelene kadar son onaylı değer gösterilebilir. P-3.5'teki
/// kesinleşmiş profil davranışının genel hâlidir.
class ConfirmedHold<T> {
  T? _value;

  /// Saklanan son onaylı değer; henüz yoksa null.
  T? get value => _value;

  /// [pending] false ise [current] saklanır; true ise saklanan değişmez.
  void update(T current, {required bool pending}) {
    if (!pending) _value = current;
  }

  void reset() => _value = null;
}
