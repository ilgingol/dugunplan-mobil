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

Form → ViewModel → depo arayüzü → Firebase uygulaması → güvenlik kuralları. Çift dokunmayı işlem boyunca engelle. Yetki reddinde veriyi kaldır. Geçici bağlantı hatasında girdiyi koru. Birden çok belgeye bağlı güncellemelerde işlem kullan. Sunucu onayı bekleyen kaydı kesinleşmiş gösterme. Firestore çevrimdışı önbelleği Android varsayılanında açık kalır. Önbellekteki bekleyen yazma onay sayılmaz ve toplamlara eklenmez.

## Test sınırları

Test ikameleri yalnız testlerde kullanılır. Test verisi Firebase emülatöründe oluşturulur. Çevrimiçi kabul deneyi ayrıca yeni ve yetkili test ortamında gerçekleştirilir. Sırlar, cihaz seri numarası ve kişisel bilgiler günlüklerde yer almaz.

## Klasör yapısı

P02 ile oluşturulacak ve sonraki modüllerde genişleyecek düzen aşağıdadır. Her modül yalnız ihtiyaç duyduğu klasörleri açar.

```text
dugunplan/
├── AGENTS.md                 çalışma kuralları
├── docs/                     01–06 gereksinimleri, çalışma kaydı, ekran görüntüleri
├── prompts/                  numaralı modül promptları ve izlenebilirlik tablosu
├── firebase/                 firestore.rules, indeksler, emülatör ayarı, kural testleri
├── lib/
│   ├── main.dart
│   ├── app/                  başlatma, tema, yönlendirme, oturum kontrolü
│   ├── core/                 ortak değer kuralları, koleksiyon adları, ortak bileşenler
│   └── features/
│       └── <modül>/
│           ├── domain/       değişmez modeller, iş kuralları, depo arayüzleri
│           ├── data/         Firestore dönüşümü ve depo uygulaması
│           └── presentation/ ekranlar ve ViewModel
├── test/                     Dart birim, widget ve görsel testleri
└── android/
```

Modül klasörleri: account, events, budget, guests, seating, tasks, catalog, quotes, bookings, payments, admin.

### Ders örneğiyle eşleme

Ders duyurusundaki klasör yapısı örnek olarak verilmiştir. Karşılıkları:

| Örnek yapı | DüğünPlan |
|---|---|
| docs/01–06 | docs/01–06, aynı adlarla |
| docs/modules/*.md | prompts/NN-*.md. Her modül dosyası amaç, veri, ekran, iş kuralı, yetki, hata, test ve çıktı bölümlerini içerir |
| docs/prompts/*.md | prompts/ ve izlenebilirlik için prompts/README.md |
| lib/core | lib/core |
| lib/models | lib/features/*/domain |
| lib/repositories, lib/services | lib/features/*/data ve domain içindeki depo arayüzleri |
| lib/providers | lib/features/*/presentation içindeki ViewModel'ler |
| lib/screens, lib/widgets | lib/features/*/presentation ve lib/core |

### Firebase yapılandırması

Android, google-services.json dosyasını Google Services Gradle eklentisiyle okur. Dart kodu Firebase.initializeApp() çağrısını seçeneksiz yapar ve firebase_options.dart kullanmaz. google-services.json, firebase_options.dart ve .firebaserc Git dışındadır. Temiz bir kopyada analiz ve testler bu dosyalar olmadan çalışır. Yalnız APK derlemesi google-services.json ister. Kural testleri canlı projeye bağlanmayan demo-dugunplan kimliğiyle Firestore emülatöründe çalışır.
