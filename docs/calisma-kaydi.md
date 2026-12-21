# Çalışma kaydı

[Kayıtlar işlem sırasındadır. Güncel sonuçlara git.](#yeniden-uretim)

## 21.12.2026 · P01 planı

Yeni yerel Git dizini açıldı. [Kurulum promptu ve kabul kriterleri](../prompts/01-kurulum.md) hazırlandı. Android uygulaması oluşturulmadı. Bu dizinde Flutter analizi, testler, APK derlemesi ve cihaz doğrulaması henüz çalıştırılmadı.


Plan kapsamı 22 hedef ekran, 15 koleksiyon ve dört roldür. P-1.1–P-1.5 henüz uygulanmadı. Bu plan için kullanılan kaynaklar ders duyurusu, öğretim elemanının flutter_pdp örneğindeki prompt düzeni ve DüğünPlan için belirlenen iş ihtiyaçlarıdır.

## 21.12.2026 · P01 yerel inceleme

Kullanıcı gönderimi inceleme sonrasına erteledi. Yerel plan kaydı 9e80eeb esas alındı. Görsel önizleme için P-1.6 kodlama öncesinde eklendi. Bu adım için uzak dal doğrulaması yapılmadan yerelde devam edilmesi istendi.

### P01 uygulama ve doğrulama sonuçları

- P-1.1 — `flutter doctor -v` ve `flutter devices` ile Flutter 3.47.6, Dart 3.13.5, JDK 21, Android SDK 36 ve bağlı Android cihaz kontrol edildi. Flutter PATH ve Visual Studio C++ uyarıları var. Android araç zinciri hazır.
- P-1.2 — Boş çalışma dizininde `flutter create --offline --no-pub --platforms=android --org com.ilgingol.yeni --project-name dugunplan dugunplan` çalıştırıldı. Namespace, applicationId ve Kotlin paketi `com.ilgingol.yeni.dugunplan`. `flutter pub get --offline` başarılı. Firebase ve harici çalışma zamanı paketi eklenmedi.
- P-1.3 ve P-1.6 — Flutter Canvas ile kıyı, gün batımı ve alyanslar çizildi. [360×800 önizlemesi](ekranlar/P01.png) Flutter test ortamından alındı. Yerel önizlemede Georgia ve Roboto kullanıldı. Android sistem serif yazısı cihazda farklı görünebilir.
- P-1.4 — `dart format` uygulandı. `flutter test --no-pub -r expanded` ile 360×800 ve 412×915 boyutlarında 1,0 ve 1,3 yazı ölçeklerinde dört test geçti. Dört yerel görüntüde taşma görülmedi.
- P-1.5 — `flutter analyze --no-pub` sorun bildirmedi. `flutter build apk --debug --no-pub` Gradle indirme izninde durdu. Kurulu Gradle ile çevrimdışı derleme girişimi, tanılama trafiğinin içeriği doğrulanamadığından otomatik onay denetiminde engellendi. APK kimliği ve cihazda çevrimdışı açılış doğrulanmadı. Telefona yükleme yapılmadı.

### 21.12.2026 · P-1.5 ve P-1.6 cihaz kontrolü

Masaüstüne aktarılan 37 dosyanın içeriği eşleşti. 44 yerel belge bağlantısının hedefi bulundu. Aktarımdan sonraki tekrar analizinde otomatik denetim işlemi durdurdu. Yukarıdaki dört widget testi ve analiz sonucu ilk çalıştırmaya aittir.

Kullanıcı onayıyla geçici doğrulama kopyasında Gradle 9.3.1 ve JDK 21 kullanıldı. Geçici Flutter SDK klasöründe Git bilgileri bulunmadığı için yerel Gradle başlangıç betiği Flutter araçlarını Dart üzerinden çağırdı. Uygulama kodu değişmedi. Gradle --offline --no-daemon --console=plain -I flutter-local.gradle :app:assembleDebug başarılı oldu (3 dk 30 sn). Gradle ve SDK sürüm uyarıları vardı.

aapt dump badging ile com.ilgingol.yeni.dugunplan doğrulandı. Samsung A32 üzerinde adb install başarılı oldu. adb shell am start -W ilk beklemede zaman aşımına uğradı. Android daha sonra 14,575 saniyede ekranı gösterdi. Ön plandaki MainActivity ve cihaz görüntüsü kontrol edildi. Başlık, çizim ve açıklama görünür, taşma yok. P01 yalnız açılış ekranını içerir. Cihazın interneti kapatılarak ayrıca test yapılmadı. GitHub gönderimi yapılmadı.

<a id="yeniden-uretim"></a>

## 21.12.2026 · P01 denetim sonrası sonuçlar

P-1.7–P-1.10.1, mevcut ekranın ölçülerini belgelemek ve test kapsamını genişletmek için eklendi. P-1.1–P-1.6 korundu. Önce gereksinimler kaydedildi, sonra testler yazıldı. Uygulama kodu, paketler ve Android kaynakları değişmedi. Yukarıdaki telefon sonucu aynı uygulama koduyla üretilen APK’ya aittir.

### İlk 12 testin doğrulaması

Flutter 3.47.6, Dart 3.13.5 ve Windows üzerinde masaüstü dosyalarının yerel çalışma kopyası kullanıldı. Bağımlılıklar `flutter pub get --offline --enforce-lockfile` ile doğrulandı. `dart format lib test` uygulandı. İlk görsel referans yalnız çizim için üretildi ve gözle incelendi. İlk turda dört testte gereksiz semantik dinleyicisi test bitiminde açık kaldı. Flutter test ortamının sağladığı semantik destek kullanılarak bu tekrar kaldırıldı. Otomatik onay denetimi ilk çalıştırmayı durdurdu. Tanılama riski için kullanıcı onayı alındıktan sonra testler ve analiz tekrarlandı.

| Komut veya senaryo | P01 | Boş şablondan deneme |
|---|---|---|
| flutter analyze --no-pub | Sorun yok | Sorun yok |
| flutter test --no-pub -r expanded | 12/12 | 12/12 |
| 360×800 ve 412×915, 1,0 ve 1,3 ölçekleri | 4/4 | 4/4 |
| Çizim, dört yerleşim ve semantik kontrolü, %200 metin, Android kaynakları | 7/7 | 7/7 |
| main ile HTTP ve soket engeli | 1/1 | 1/1 |

### Yeniden üretim sınırı

Ayrı boş dizinde `flutter create --offline --no-pub --platforms=android --org com.ilgingol.yeni --project-name dugunplan dugunplan` çalıştırıldı. Yeni şablona ölçü tarifinden ayrı Dart kodu ve Android kaynakları yazıldı. Ortak testler ve [çizim referansı](../test/goldens/coast.png) uygulama yazıldıktan sonra karşılaştırma için eklendi. İkinci projenin bağımlılıkları `flutter pub get --offline` ile çözüldü. 260×300 kıyı çizimi aynı test ortamında referansla eşleşti. Son testlerde referans güncelleme seçeneği kullanılmadı.

Aynı asistan ilk uygulama kodunu önceden incelemişti. Başka bir geliştiricinin yalnız belgelerden yaptığı kör deneme henüz yok. Tam ekranın farklı Android sürümlerinde piksel eşitliği veya ikinci APK doğrulanmadı. Bağımsız deneme için yalnız AGENTS.md, prompts ve docs/01–06 metinlerini paylaş. Geliştirici teslim ettikten sonra test klasörünü ekle, referansı değiştirmeden testleri çalıştır ve farkları kaydet.

### Çevrimdışı durum

[Yerel test](../test/offline_test.dart) giriş noktası ve ilk beş saniye boyunca HttpClient, Socket.connect ve Socket.startConnect girişimlerini engelledi. Başlık, açıklama ve çizim bulundu. Deneme sayısı sıfırdı. Uygulamanın lib dizininde Flutter Material, dart:math ve kendi dosyaları dışında içe aktarma görülmedi. Yerel test işletim sistemindeki bütün trafiği izlemez.

Android emülatörü donanım hızlandırmasına erişemedi, yazılımsal deneme de açılışı tamamlamadı. A32’nin bağlantı ayarları değiştirilmedi. Fiziksel cihazdaki kontrol daha sonra kullanıcı tarafından yapıldı.

### Samsung A32 · İnternetsiz açılış (manuel)

Kullanıcı, telefonun internetini kapattıktan sonra DüğünPlan’ı açtığında gün batımı ve alyanslı ekranın göründüğünü bildirdi. AC-1.5 ve AC-1.10 kapsamındaki çevrimdışı açılış kontrolü kullanıcı gözlemine göre geçti. Ağ durumu ve işlem sonlandırma ayrıca ADB ile ölçülmedi. Bu sonuç 12 otomatik teste dahil değildir.

GitHub’a gönderim yapılmadı. Önerilen yerel kayıt mesajları `docs(P01): çizim ölçülerini ve kabul koşullarını tanımla` ve `test(P01): açılış, erişilebilirlik ve görsel eşleşmeyi doğrula`.

## 21.12.2026 · P-1.11–P-1.13 son denetimi

Plan 3a1fc78, gereksinim düzeltmeleri e74b11e, uygulama 6d99f05 ve testler e52a29b yerel kayıtlardadır. İlk altı prompt ve daha sonraki iyileştirmeler kendi açıklamalarıyla korundu. Uygulama daha önce yerelde çalıştırılmıştı. Bu kayıtlar mevcut dosyaları ve yeni kontrolleri düzenler.

- S04 yalnız doğrulanmış etkin hesaplarda açılır. S15 fiyatı olmayan mekân ve hizmetlerde teklif metni gösterir. Bu kararlar plan kapsamındadır. Firebase değişikliği yapılmadı.
- Beş yeni ekran testi yatay, kısa, orta ve dar alanlarda oranı, metin sınırlarını ve kaydırmayı kontrol etti. Beklenen genişlikler 160, 160, 160, 204.8 ve 132 dp olarak doğrulandı.
- Android simgesindeki dört yol dosyadan okunarak Flutter Canvas ile 324×324 boyutunda çizildi. [Simge referansı](../test/goldens/launcher.png) gözle incelendi. Ayrı kopyada bordo zemini beyaz yapınca karşılaştırma beklendiği gibi başarısız oldu (99.923 piksel farkı). Deneme kopyasının rengi geri alındı. Cihaz başlatıcısındaki maskeler bu karşılaştırmaya dahil değildir.
- e52a29b yerel Git paketinden boş bir dizine açıldı. Flutter 3.47.6, Dart 3.13.5, JDK 21 ve Android SDK 36 kullanıldı. `flutter pub get --offline --enforce-lockfile` geçti. `flutter analyze --no-pub` sorun bildirmedi. `flutter test --no-pub -r expanded` 18/18 geçti. Dört temel test, on iki görsel ve kaynak testi, bir simge testi ve bir ağ testi çalıştı. Bu turda telefon testi tekrarlanmadı.
- İlk standart derleme denemesi tanılama için otomatik onay denetiminde durdu. Yeniden onay alındı. Temiz Git kopyasında standart Flutter komutu `flutter build apk --debug --no-pub` özel Gradle başlatma betiği olmadan 208,4 saniyede başarılı oldu. Flutter komutlarında sürüm kontrolü kapatıldı. Yerel Flutter SDK, Dart paket önbelleği ve Gradle 9.3.1 dağıtım önbelleği kullanıldı. Sıfır önbellekli bir makine denenmedi.
- aapt dump badging sonucu paket com.ilgingol.yeni.dugunplan, sürüm 1.0.0+1, etkinlik MainActivity. APK depoya eklenmedi. 84 yerel Markdown bağlantısı ve bölüm hedefi doğrulandı.

<a id="p-114-sonuc"></a>

## 22.12.2026 · P-1.14 kör yeniden üretim

Plan a66ec5a kaydında koddan önce kaydedildi. Asıl uygulama kodu, testler ve önceki kayıtlar değişmedi. GitHub gönderimi yapılmadı. Telefon ve APK adımları bu görevde çalıştırılmadı.

### Yöntem

Türkçe karakter içermeyen boş bir geçici dizine yalnız AGENTS.md, docs/01–06 (altı dosya), prompts/README.md ve prompts/01-kurulum.md kopyalandı. lib, test, android, docs/ekranlar, README.md, docs/calisma-kaydi.md, pubspec dosyaları ve Git geçmişi kopyalanmadı. Bu konuşmayı ve mevcut kodu görmemiş, boş bağlamla başlatılan yeni bir yapay zekâ ajanı (Claude) P-1.1–P-1.13 kapsamını yalnız bu belgelerden uyguladı. Dizin dışını okumama kuralı talimatla verildi, teknik olarak engellenmedi. Ajan aynı model ailesindendir. Bu deneme insan geliştiricinin bağımsız denemesi yerine geçmez.

### Sonuçlar

| Kontrol | Sonuç |
|---|---|
| Ajanın kendi `flutter analyze --no-pub` sonucu | Sorun yok |
| Ajanın kendi `flutter test --no-pub` sonucu | 32/32 geçti |
| Asıl 18 test ajanın kodunda, referanslar güncellenmeden | 18/18 geçti |
| Asıl testlerle `flutter analyze --no-pub` | Sorun yok |
| Ajanın ürettiği coast.png ve launcher.png ile asıl referanslar | Bayt düzeyinde aynı |

Ajanın tek başına ürettiği kıyı çizimi ve simge referansları asıl dosyalarla birebir eşleşti. Ekran yerleşimi, metin sınırları, semantik, Android kaynakları ve ağ engeli testleri de geçti. Flutter 3.47.6, Dart 3.13.5 ve yerel paket önbelleği kullanıldı.

### Ajanın yorumladığı belge maddeleri

Testler geçse de aşağıdaki noktalar belgelerde açık değildir. Ajan bunları kendisi yorumladı.

- Çizim adım 4: her çizgide üç rastgele değerin okunma sırası (y, x, uzunluk) yazılmamış. Sıra değişirse bütün yansımalar değişir.
- Çizgi kalınlıklarının genişlik/260 ile ölçeklenip ölçeklenmeyeceği belirtilmemiş.
- Servi gövdesinin rengi, gövdenin taçtan önce çizilmesi ve yıldız eğrilerindeki kontrol noktası yorumla belirlendi.
- “Büyük yazı” (P-1.11) için oran verilmemiş. Ajan 2,0 kullandı.
- “Ekran yüksekliği” SafeArea yerine tam ekran yüksekliği olarak okundu.
- Simge çizgi uçları ve NormalTheme arka planı tanımlı değil.
- P-1.10.1 için izin verilen içe aktarma listesi ve P-1.9 için kontrast formülü (WCAG) belirtilmemiş.
- P-1.2 kök README dosyasını korumayı söylüyor ancak kör denemede README verilmedi. Şablondaki mipmap simgeleri ajan tarafından silindi. Asıl projede bu dosyalar Git kaydında duruyor.

Bu maddeler P01’in çalışmasını etkilemedi. Netleştirmeleri gerekirse yeni numaralı bir görevle yapılmalıdır. Bu kayıtta prompt değiştirilmedi.

### Kapsam dışı kalanlar

Kör kopyada APK derlemesi, aapt kontrolü, cihaz kurulumu, çevrimdışı telefon testi, `flutter doctor -v` ve `flutter devices` çalıştırılmadı. Kopyadaki kod asıl projeye aktarılmadı.

## 22.12.2026 · P02 planı

[P02 promptları ve kabul kriterleri](../prompts/02-firebase-veri.md) koddan önce yazıldı. [Mimari belgesine](03-technical-architecture.md#klasör-yapısı) klasör ağacı, ders örneğiyle eşleme ve Firebase yapılandırma kararı eklendi. .gitignore dosyasına .firebaserc, Firebase emülatör günlükleri ve node_modules eklendi. Uygulama kodu, paketler ve Android dosyaları değişmedi. Firebase projesi oluşturulmadı. Analiz, test, derleme ve cihaz kontrolü bu kayıtta çalıştırılmadı.

Ortam ön kontrolünde Node 22.15.0, npm 10.9.2 ve Java 21.0.1 bulundu. Firebase CLI ve FlutterFire CLI kurulu değil. Plan, Firebase CLI'ı firebase/ klasöründe geliştirme bağımlılığı olarak kullanır ve FlutterFire CLI gerektirmez. P-2.1'den önce kullanıcının Firebase konsolu adımlarını tamamlaması gerekir.

Karar: Profil okuma, [yetki belgesine](06-authentication-authorization.md) uygun olarak doğrulanmış ve etkin hesapla sınırlıdır. Etkin olmayan hesabın durumunu ekranda nasıl göstereceği P03 planında ele alınacak.

## 22.12.2026 · P02 plan düzeltmesi

dcce69f planı kod yazılmadan önce incelendi. Önceki metin korunarak [P-2.10–P-2.12](../prompts/02-firebase-veri.md#p-210) eklendi. Bulunan eksikler: etkin olmayan veya profili olmayan kullanıcının durumunu ayırt edememesi, yöneticinin onaylanan rol talebini temizleyememesi, çevrimdışı önbellekte bekleyen yazmanın onaylı gösterilme riski, tutar üst sınırının olmaması, emülatörün ilk indirmesinin belirtilmemesi ve doğrulanmamış hesap için eksik kural testi.

docs/03 bekleyen yazma kararıyla, docs/04 tutar aralığıyla, docs/06 kendi profilini okuma ve rol talebini silme kuralıyla güncellendi. Uygulama kodu, paketler ve Android dosyaları değişmedi. Firebase projesi oluşturulmadı. Analiz, test ve cihaz kontrolü bu kayıtta çalıştırılmadı.
