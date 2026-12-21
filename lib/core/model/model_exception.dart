/// Geçersiz Firestore verisi için hata (P-2.5).
///
/// Mesaj geliştirici içindir; arayüz metni değildir ve kullanıcıya doğrudan
/// gösterilmez.
class ModelException implements Exception {
  const ModelException(this.collection, this.field, this.reason);

  final String collection;
  final String field;
  final String reason;

  @override
  String toString() => 'ModelException($collection.$field): $reason';
}
