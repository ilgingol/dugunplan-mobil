# 03 — Teknik mimari

P01 yalnız Flutter SDK ile açılışı doğrular. Sonraki modüllerde özellik bazlı MVVM kullanılır. Uygulama kurulumu ve yönlendirme lib/app, ortak tema ve bileşenler lib/core, işlevler lib/features altında tutulur.

| Katman | Sorumluluk | Kontrol |
|---|---|---|
| presentation | Ekran ve ViewModel, yükleniyor/veri/boş/hata durumu | Widget testi |
| domain | Değişmez modeller, iş kuralları ve depo arayüzleri | Saf Dart birim testi |
| data | Firestore belgeleri, dönüşüm ve yetki hataları | Dönüşüm ve emülatör testi |
| app | Bağımlılıkların kurulması, oturum ve rota kontrolü | Rol değişiminde geri tuşu ve bağlantı testi |

## Bağımlılık kararları

Firebase Core başlatma, Firebase Auth oturum, Cloud Firestore çevrimiçi veri için planlanır. Riverpod bağımlılıkları ve eşzamanlı yükleme durumunu, GoRouter korumalı sayfa geçişlerini yönetir. İlgili modülün promptu kaydedilmeden paket eklenmez. Sürümler yeni çözümden kilitlenir.

## İşlem akışı

Form → ViewModel → depo arayüzü → Firebase uygulaması → güvenlik kuralları. Çift dokunmayı işlem boyunca engelle. Yetki reddinde veriyi kaldır. Geçici bağlantı hatasında girdiyi koru. Birden çok belgeye bağlı güncellemelerde işlem kullan. Sunucu onayı bekleyen kaydı kesinleşmiş gösterme.

## Test sınırları

Test ikameleri yalnız testlerde kullanılır. Test verisi Firebase emülatöründe oluşturulur. Çevrimiçi kabul deneyi ayrıca yeni ve yetkili test ortamında gerçekleştirilir. Sırlar, cihaz seri numarası ve kişisel bilgiler günlüklerde yer almaz.
