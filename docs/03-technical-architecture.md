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

### Oturum, yönlendirme ve emülatör bağlantısı

P03'ten itibaren DugunPlanApp kendi ProviderScope'unu kurar ve MaterialApp.router kullanır. Firebase hazır olana ve oturum ile profil okunana kadar P01 açılış sayfası görünür; bu sırada animasyon kullanılmaz. Oturum durumu (oturumsuz, doğrulanmamış, profil yok, etkin değil, etkin) tek yerde türetilir ve GoRouter yönlendirmesini belirler. Hesap işlemleri ekrandan bağımsız, uygulama ömürlü bir denetleyicide yürür; böylece yönlendirme ekranı kapatsa da işlem yarıda kalmaz. E-posta doğrulandıktan sonra kimlik jetonu tazelenmeden doğrulanmış durum yayılmaz; önbellekten gelen "belge yok" ve yalnız yerelde bekleyen profil kesin durum sayılmaz. Durum kaynaklı sayfa değişimleri geçişsizdir. Ayrıntı [P-3.5](../prompts/03-hesap.md#p-35) içindedir.

Telefon denemesi canlı projeye yazmaz. Hata ayıklama derlemesi `--dart-define=DUGUNPLAN_EMULATOR=true` ile Auth (9099) ve Firestore (8085) emülatörlerine bağlanır; telefon `adb reverse` ile bilgisayara yönlenir. Şifresiz HTTP izni yalnız debug kaynaklarında ve yalnız 127.0.0.1/localhost içindir. Release derleme her zaman gerçek Firebase'i kullanır.

### Düğün modülü ve role göre başlangıç

P04'ten itibaren etkin hesabın başlangıç sayfası role göre seçilir: çift S05, organizatör S21; tedarikçi ve yönetici kendi sayfaları gelene kadar S04. Rol kesinleşmiş profilden okunur; rol değişince önceki rolün sayfaları yığından çıkar. Düğün ekranları lib/features/events altındadır ve P03'ün ortak arayüz parçalarını taşımadan kullanır. Organizatör ataması organizer_codes koleksiyonundaki 8 karakterlik kodla yapılır; ücretsiz planda sunucu işlevi olmadığı için kodun güncel olduğunu ve organizatörün etkin olduğunu güvenlik kuralları denetler. Kapak resimleri docs/ekranlar/P04-kapak.js tarifine göre CustomPainter ile çizilir; resim dosyası, internet ve ek paket kullanılmaz. Paylaşım için share_plus eklenir. Liste sıralaması istemcide yapıldığı için birleşik indeks gerekmez.

P05'te düğün kartı S07 Plan özetini açar; düğün ayarları /dugunler/:id/ayarlar yolundadır. S07 lib/features/plan altındadır. budgets, expenses, guests, rsvps, tables ve tasks için yalnız okuma depoları ve okuma kuralları eklenir; her bölüm kendi aboneliğini kurar, önbellek ve hata kuralları bölüm bazındadır. Ekranı henüz yapılmamış bölüm, bölüm haritasında bulunmadığı için hiç okuma yapmaz; sonraki modül haritaya kendi satırını ekleyerek bölümü açar. Kapaklara docs/ekranlar/P05-kapak.js tarifine göre sabah ve gece ışıkları eklenir; ışık düğün kimliğinden FNV-1a özetiyle seçilir.

P06'da S07'nin bölüm haritasına bütçe satırı eklenir; S08 /dugunler/:id/butce ve /organizator/:id/butce yolundadır, S09 aynı yolun altında yeni gider için /yeni, düzenleme için gider kimliğiyle açılır. Bütçe ve gider yazmaları BudgetRepository'dedir ve sunucu onayını bekler; onay 10 saniyede gelmezse ekran kapanır, kayıt bekleme etiketiyle görünür. P06'dan itibaren her modülde tekrar eden kurallar [ortak kurallar](../prompts/00-ortak-kurallar.md) dosyasındadır.
