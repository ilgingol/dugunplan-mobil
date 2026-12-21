# P01 — Android projesinin kurulumu

## Amaç

Boş bir uygulama dizininden, internet bağlantısı olmadan açılabilen Türkçe bir DüğünPlan başlangıç ekranı oluştur. Bu aşamanın sonunda kullanıcı uygulamanın adını ve amacını görsün.

## Bağlam ve bağımlılıklar

Hedef Android. Flutter, Dart, Android SDK ve uyumlu JDK gereklidir. Önce [çalışma kurallarını](../AGENTS.md) ve [prompt rehberini](README.md) oku. İlk aşama için harici hizmete ihtiyaç yoktur.

## Promptlar

<a id="p-11"></a>

### P-1.1 — Ortam denetimi

```text
Windows üzerinde Flutter ve Dart sürümlerini, JDK yolunu, Android SDK durumunu ve kullanılabilir cihazları kontrol et. flutter doctor -v ve flutter devices çıktılarındaki Android engellerini kişisel yolları ve cihaz seri numaralarını paylaşmadan özetle. Hazır olmayan bir bağımlılığı tamamlandı sayma.
```

<a id="p-12"></a>

### P-1.2 — Android iskeleti

```text
Flutter CLI ile Android hedefli, dugunplan adlı yeni bir proje üret. Uygulama kimliğini önce kontrol et. Önceki uygulamanın cihazdaki verileriyle karışmayacak ayrı bir kimlik kullan. flutter create --platforms=android --org com.ilgingol.yeni --project-name dugunplan dugunplan komutunu kullan. Beklenen Android kimliği com.ilgingol.yeni.dugunplan. Namespace, applicationId ve MainActivity paketinin eşleştiğini doğrula. Şablonu boş geçici bir dizinde üret. Kök README, AGENTS ve PDD belgelerini koru. Paketleri yeni pubspec.yaml üzerinden çöz. Oluşan pubspec.lock dosyasını kaydet. Android adını DüğünPlan olarak ayarla.
```

<a id="p-13"></a>

### P-1.3 — Başlangıç ekranı

```text
docs/05-ui-ux-guidelines.md belgesindeki ölçü ve renkleri uygula. Sayaç örneğini ve ona ait testi kaldır. lib/main.dart giriş noktasından lib/app/app.dart içindeki DugunPlanApp bileşenini başlat. Açık renkli Material 3 temasında DüğünPlan başlığını ve “Düğün hazırlıklarını tek yerden planla.” metnini göster. SafeArea kullan. Yazı büyüdüğünde metinler satır kırabilsin. İşlevsiz düğme veya örnek hesap ekleme.
```

<a id="p-14"></a>

### P-1.4 — Widget testi

```text
test/widget_test.dart içinde 360×800 ve 412×915 boyutlarının her birini 1,0 ve 1,3 metin ölçeğinde dene. Her durumda başlık ve açıklamayı tam metinle birer kez bul. Taşma ve framework hatası olmadığını doğrula. Her testten sonra ekran ayarlarını geri yükle.
```

<a id="p-15"></a>

### P-1.5 — Derleme ve doğrulama

```text
Dart dosyalarını biçimlendir. flutter analyze, flutter test ve flutter build apk --debug çalıştır. Üretilen APK’nın paket kimliğini kontrol et. Uygun emülatörde çevrimdışı açılışı dene. Cihaza yükleme yapılmadıysa bunu açıkça belirt. Sonuçları ve varsa sorunları çalışma kaydına yaz.
```

## Teknik gereksinimler ve iş kuralları

Başlangıç ekranı oturum veya ağ gerektirmez. Ana işlevler sonraki modüllere aittir. Şablonun ürettiği bağımlılıkları gözden geçir. Bu aşamada Firebase SDK veya eski bir uygulamaya ait yapılandırma ekleme.

## Kabul kriterleri ve test senaryoları

| Kriter | İşlem | Beklenen sonuç |
|---|---|---|
| AC-1.1 | Ortamı kontrol et | Araç sürümleri ve Android engelleri kayıtlıdır. |
| AC-1.2 | Paket kimliğini ve kilit dosyasını incele | Kimlik önceki uygulamadan ayrıdır. pub get başarılıdır. Eski PDD dosyaları aktarılmamıştır. |
| AC-1.3 | Başlangıç ekranını incele | Sayaç, yanıltıcı eylem veya ağ isteği yoktur. Belirlenen başlık ve açıklama görünür. |
| AC-1.4 | 360×800 ve 412×915 ekranlarda 1,0 ve 1,3 metin ölçeklerini dene | Dört durumda da başlık ve açıklama birer kez görünür. Taşma veya widget hatası oluşmaz. |
| AC-1.5 | Analiz, test, APK ve çevrimdışı açılışı denetle | Analiz temizdir, testler geçer, APK üretilir ve başlangıç ekranı ağsız açılır. Her sonuç ayrı belgelenir. |

## Kapsam dışı

Firebase projesi, kayıt ve giriş, roller, veritabanı, düğün işlemleri, harici görseller ve canlı yayın bu aşamada yoktur.

## Çıktılar

Planlanan yollar lib/main.dart, lib/app/app.dart, android/app/src/main/AndroidManifest.xml, android/app/build.gradle.kts, pubspec.yaml, pubspec.lock ve test/widget_test.dart. Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.

<a id="p-16"></a>

### P-1.6 — Yerel görsel önizleme

```text
P-1.3 ekranını dışarıdan dosya almadan tasarla. Açık zeminde üstü kemerli bir gün batımı çizimi, kıyı silueti ve alyans ayrıntısı kullan. Çizimi Flutter Canvas ile oluştur. Başlıkta Android sistem serif ailesini kullan. Dekorasyonu ekran okuyucudan gizle. Görünümü gerçek Flutter çıktısı üzerinden değerlendir. Kullanıcının incelemesine kadar kod ve belgeler yalnız yerelde kalacak.
```

**AC-1.6** — Uygulama ağ veya hesap gerektirmez. Çizim oranını korur. Başlık ve açıklama büyük metinde okunabilir kalır. Dört ekran ayarını test et ve önizlemeyi ayrı kaydet.

## P01 ek gereksinimleri

İlk altı prompt korunmuştur. Aşağıdaki maddeler ilk uygulamanın denetiminden sonra eklenmiştir. Yeni kurulumda önce bu bölüm dahil tüm gereksinimleri oku. P-1.1 ve P-1.2 ile başla, P-1.3 ve P-1.6–8 ile arayüzü kur, P-1.4 ve P-1.9 ile test et, P-1.5 ve P-1.10 ile sonucu kaydet.

### Kurulum ve dosya sorumlulukları

Windows için doğrulanan araçlar Flutter 3.47.6, Dart 3.13.5, JDK 21, Android SDK 36, Gradle 9.3.1, Android Gradle Plugin 9.1.0 ve Kotlin 2.4.0. Sürümleri sırasıyla flutter --version, java -version, flutter doctor -v, android/gradle/wrapper/gradle-wrapper.properties ve android/settings.gradle.kts üzerinden karşılaştır. Android lisansları veya SDK eksikse önce ortamı tamamla. Çevrimdışı paket çözümü yalnız önbellek doluysa çalışır.

1. P-1.2 komutunu boş bir üst dizinde çalıştır. Oluşan dugunplan dizininin içeriğini PDD belgeleriyle aynı köke al. İç içe ikinci proje oluşturma. Şablon README ve .gitignore dosyalarıyla proje belgelerinin üzerine yazma. Yerel ayarları, imzaları, derleme çıktılarını ve gizli değerleri izleme.
2. pubspec.yaml içinde ad dugunplan, açıklama “DüğünPlan Android uygulaması”, publish_to none, sürüm 1.0.0+1, Dart ^3.13.5 olsun. Tek çalışma bağımlılığı Flutter SDK. Widget ve görüntü testi için flutter_test SDK, statik kurallar için flutter_lints ^6.0.0 kullan. Material simgelerini etkinleştir. cupertino_icons, Firebase ve harici font ekleme. flutter pub get çalıştır, kilidi kaydet. Sonraki kurulumda flutter pub get --enforce-lockfile ile doğrula.
3. lib/main.dart yalnız uygulamayı başlatsın. lib/app/app.dart içinde DugunPlanApp, OpeningPage ve tema, lib/app/coast.dart içinde sabit Coast çizicisi bulunsun. android/app/src/main/kotlin/com/ilgingol/yeni/dugunplan/MainActivity.kt FlutterActivity türetsin. Statik ekran için yönlendirme, kullanıcı oturumu ve veri katmanı ekleme.
4. test/widget_test.dart P-1.4 matrisini, test/visual_test.dart yerleşim, semantik, Android kaynakları ve referans görselini denetlesin. Testleri proje kökünden çalıştır.

<a id="p-17"></a>

### P-1.7 — Görsel tasarım ve çizim

```text
P-1.3 ve P-1.6 için arayüz belgesinin P01 çizim tarifini sırayla uygula. Boyutları mantıksal piksel üzerinden hesapla. Sabit tohumlu yansımaları her çizimde baştan üret. Kıyı resmini ağ, dosya veya rastgele zaman girdisi olmadan çiz. Başlık, çizim ve açıklamayı ayrı bileşenler olarak ölç.
```

**AC-1.7** — [Ölçü ve katmanlar](../docs/05-ui-ux-guidelines.md#p01-cizim) ile uyumlu 260×300 çizim, 24 ve 12 birim aralık, 228 birim açıklama ve dört ekran ayarında okunur metin. Çizim tekrarında piksel farkı olmamalı.

<a id="p-18"></a>

### P-1.8 — Android simgesi ve ilk kare

```text
android/app/src/main/res altında drawable/dugunplan.xml vektörünü arayüz belgesindeki iki halka ve yıldızla oluştur. AndroidManifest.xml içinde android:icon için @drawable/dugunplan kullan. drawable ve drawable-v21 altındaki launch_background.xml dosyalarını düz fildişi yap. values ve values-night altındaki LaunchTheme bu kaynağı kullansın. Flutter ekranına gecikme veya zamanlayıcı koyma.
```

**AC-1.8** — Manifest doğru etiketi ve simgeyi kullanır. Her iki başlangıç kaynağı #FCF9F6, iki tema da aynı arka plana bağlıdır. Sistem açılış animasyonu cihaz sürümüne göre değişebilir.

<a id="p-19"></a>

### P-1.9 — Görsel doğrulama ve erişilebilirlik

```text
P-1.4 testlerini koru. Dört ayarda çizim boyutunu, metin kutularını ve boşlukları doğrula. 320×480 ve 2 kat yazıda kaydırarak açıklamaya eriş. Semantik ağaçta başlık işaretini, açıklamanın tek kez okunmasını ve dekorasyonun dışlanmasını denetle. Metin kontrastı en az 4,5:1 olsun. Android dosyalarını kontrol et. Sadece çizimi 260×300 boyutunda test/goldens/coast.png ile karşılaştır. İlk referansı ayrı üret ve görsel incelemeden geçir. Normal testte referansı güncelleme.
```

**AC-1.9** — flutter analyze temiz, flutter test başarılı, beklenmedik taşma yok. Renk, konum veya katman bozulması karşılaştırmada yakalanır. Font farklarını çizim karşılaştırmasına dahil etme.

<a id="p-110"></a>

### P-1.10 — Cihaz ve yeniden üretim

```text
P-1.5 sonrasında aapt dump badging ile paket adını kontrol et. flutter devices ile hedefi belirle. Kullanıcı izin verdiyse doğru telefonda kur. Ağsız deneme için bağlantısı kesik emülatör veya kullanıcının bağlantısını kapattığı cihaz seç. Aktif ağ olmadığını kontrol et. Uygulamayı durdurup tekrar aç, Android odağını, iki metni ve çizimi doğrula. Cihaz ayarlarını izinsiz değiştirme. Kişisel veri, cihaz seri numarası veya yerel mutlak yol kaydetme.
Ayrı boş dizinde yalnız bu prompt ve bağlantılı gereksinimleri kullanarak yeni Flutter şablonunda ekranı oluştur. Asıl kaynak, test, simge ve ekran görüntülerini girdi olarak kullanma. Sonra aynı testleri ve referans resmi doğrulama için uygula. Bağımsız geliştirici denemesi ile aynı geliştiricinin kontrollü denemesini ayır. Açık kalanları ve gerçek komut sonuçlarını çalışma kaydına işle.
```

**AC-1.10** — APK, cihaz, ağsız açılış ve karşılaştırma ayrı sonuçlardır. Açık bir bağlantı varken yalnız ağ isteği görülmemesi çevrimdışı test yerine geçmez. Başlangıç ekranından sonra başka sayfa açılması beklenmez.

Kapsam P01 ile sınırlıdır. Yeni özellik, sunucu bağlantısı veya GitHub gönderimi bu görevde yoktur.

<a id="ag-kontrolu"></a>

#### P-1.10.1 — Bağlantı girişimlerini engelleyen yerel kontrol

test/offline_test.dart içinde gerçek main fonksiyonunu çalıştır. Test bölgesinde Dart HTTP istemcisinin oluşturulmasını, Socket.connect ve Socket.startConnect çağrılarını reddet. Dart IOOverrides doğrudan DNS sorgularını kapsamadığından lib içinde izin verilen içe aktarmaları ayrıca kontrol et. İlk karenin ardından başlık, çizim ve açıklamayı doğrula. Yakalanan girişimleri de say. **AC-1.10.1** — Girişim sayısı sıfır olmalı. Bu kontrol Android sisteminin internetsiz başlatılmasıyla ayrı raporlanır.

## P01 son denetiminde eklenen görevler

<a id="p-111"></a>

### P-1.11 — Yatay ekran ve boyut sınırları

800×360 ve 915×412 yatay, 320×480 kısa, 320×640 orta ve 180×640 dar ekranı dene. Büyük yazıda son satıra kaydır. Genişliği ekran yüksekliğinin %32’sinden hesapla, 160–252 dp ile sınırla ve kalan yatay alana sığdır.

**AC-1.11** — Genişlikler sırayla 160, 160, 160, 204.8 ve 132 dp. 260/300 oranı korunur. Çizim ortalanır, metin yatay taşmaz, kaydırma sonrasında açıklama görünür. Widget hatası oluşmaz.

<a id="p-112"></a>

### P-1.12 — Simgenin görsel doğrulaması

Android vektör dosyasından renk, kalınlık ve yolları okuyarak 324×324 görüntü üret. Desteklenmeyen komutları reddet. P-1.8 ile görsel olarak karşılaştır. Referansı normal testte güncelleme.

**AC-1.12** — Simge test/goldens/launcher.png ile eşleşir. Geçici kopyada renk değişimi testi bozar. Cihaza özel simge maskesi kapsam dışındadır.

<a id="p-113"></a>

### P-1.13 — Gereksinimler ve temiz kurulum

S04 profilini doğrulanmış etkin hesaplarla sınırla. Mekân ve hizmet fiyatı bilinmiyorsa S15 davranışını tanımla. P01’e Firebase ekleme. Yalnız Git kaydındaki dosyalarla boş klasörde Flutter 3.47.6 üzerinden kilitli kurulumu, analizi, testleri ve debug APK derlemesini çalıştır. Özel Gradle başlatma betiği kullanma.

**AC-1.13** — İki belge çelişkisi çözülür. Komut sonuçları, paket kimliği ve önbellek kullanımı kaydedilir. Plan, uygulama, testler ve sonuçlar yerelde ayrı kaydedilir. GitHub’a gönderim yapılmaz.

## P01 bağımsız yeniden üretim

P-1.1–P-1.13 kodla birlikte gelişti. Ayrıntılı ölçüler ilk uygulamadan sonra yazıldı. Bu görev, mevcut promptların tek başına yeterli olup olmadığını önce prompt, sonra kod sırasıyla sınar. Mevcut uygulama kodu, eski kayıtlar ve Git geçmişi değişmez.

<a id="p-114"></a>

### P-1.14 — Yalnız belgelerden kör yeniden üretim

```text
Boş ve Türkçe karakter içermeyen bir dizine yalnız AGENTS.md, docs/01–06 ve prompts klasörünü kopyala. lib, test, android, docs/ekranlar, README.md, docs/calisma-kaydi.md, pubspec dosyaları ve Git geçmişi kopyalanmaz. Bu konuşmayı ve mevcut kodu görmemiş yeni bir yapay zekâ ajanı yalnız bu dizindeki belgeleri okuyarak P-1.1–P-1.13 kapsamındaki uygulama kodunu, Android kaynaklarını ve kendi testlerini yazsın. Ajan dizin dışındaki proje dosyalarını okumasın. Asıl kaynakla karşılaştırma ajan bitirdikten sonra yapılır: asıl test klasörü ve görsel referanslar kopyaya eklenir, referans güncellenmeden flutter analyze ve flutter test çalıştırılır. Başarısız testler, eksik veya belirsiz prompt maddeleri ve ajanın yorumladığı noktalar çalışma kaydına yazılır. Kopyadaki kod asıl projeye aktarılmaz. GitHub gönderimi yapılmaz.
```

**AC-1.14** — Ajanın gördüğü dosya listesi kayıtlıdır. Ajanın kendi analiz ve test sonucu ile asıl 18 testin kopyadaki sonucu ayrı raporlanır. Her başarısız test için ilgili prompt veya belge maddesi belirtilir. Sonuç başarılı olsa da olmasa da asıl uygulama kodu değişmez. Prompt düzeltmesi gerekirse yeni numarayla ayrıca planlanır.
