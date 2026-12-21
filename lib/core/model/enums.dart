/// Birden çok koleksiyonda kullanılan değer kümeleri (P-2.6).
/// Firestore'a enum adıyla, küçük harfli yazılır.
library;

/// Gider ve hizmet kategorileri. Türkçe karşılıkları ilgili modülde.
enum ServiceCategory {
  venue,
  catering,
  photo,
  music,
  attire,
  flowers,
  invitation,
  other,
}

/// Teklif ve rezervasyonun hedef ilan türü.
enum ItemType { venue, service }
