# P02 — Firebase altyapısı ve veri modeli

## Amaç

Uygulamayı yeni bir Firebase projesine bağla. [Veri modelindeki](../docs/04-database-design.md) 15 koleksiyonu değişmez Dart modelleri olarak tanımla. Varsayılanı kapalı güvenlik kurallarını ve kural testlerini Firebase emülatöründe kur. Bu aşamada kullanıcıya yeni bir ekran gösterilmez.

## Bağlam ve bağımlılıklar

P01 tamamlandı. Açılış ekranı ağsız açılır ve 18 test geçer. Önce [çalışma kurallarını](../AGENTS.md), [mimariyi](../docs/03-technical-architecture.md), [veri modelini](../docs/04-database-design.md) ve [yetki tablosunu](../docs/06-authentication-authorization.md) oku. Hedef yalnız Android. Eski Firebase projesi, ayarları ve verileri kullanılmaz.

Firebase projesini kullanıcı Firebase konsolunda açar (ücretsiz Spark planı). Firestore, Avrupa bölgesinde üretim modunda oluşturulur. Authentication'da e-posta/şifre sağlayıcısı etkinleştirilir. Android uygulaması `com.ilgingol.yeni.dugunplan` paketiyle kaydedilir. Kullanıcı `google-services.json` dosyasını indirip `android/app/` altına koyar. Asistan Firebase projesi açmaz, oturum açmaz ve canlı projeye yazmaz.

## Promptlar

<a id="p-21"></a>

### P-2.1 — Ortam denetimi

```text
Node, npm, Java, Flutter ve Dart sürümlerini kontrol et. Firestore emülatörü için Java 11 veya üstü gerekir. Firebase CLI genel olarak kurulmayacak, firebase/ klasöründeki geliştirme bağımlılığından npx ile çalıştırılacak. Kullanıcının yaptığı konsol adımlarını sor: proje açıldı mı, Firestore bölgesi ne, e-posta/şifre etkin mi, google-services.json android/app altında mı. Dosyanın içeriğini, proje kimliğini veya anahtarları günlüğe ve çalışma kaydına yazma. Eksik adımı tamamlandı sayma.
```

<a id="p-22"></a>

### P-2.2 — Paketler

```text
pubspec.yaml dosyasına yalnız firebase_core ve cloud_firestore ekle. firebase_auth, flutter_riverpod ve go_router P03'te kendi promptuyla eklenecek. Sürümleri flutter pub add ile bu ortamda çöz, pubspec.lock dosyasını kaydet. Android tarafında Google Services Gradle eklentisini android/settings.gradle.kts ve android/app/build.gradle.kts dosyalarına ekle. Firebase'in gerektirdiği en düşük Android sürümünü kontrol et ve gerekiyorsa minSdk değerini gerekçesiyle yükselt. Her paketin gerekçesini çalışma kaydına yaz.
```

<a id="p-23"></a>

### P-2.3 — Firebase başlatma

```text
FlutterFire CLI ve firebase_options.dart kullanma. Android, google-services.json dosyasını Gradle eklentisiyle okur. Dart tarafında Firebase.initializeApp() seçeneksiz çağrılır. Böylece Git'teki Dart kodu gizli ayar olmadan derlenir ve test edilir. Yalnız Android APK derlemesi google-services.json ister.
lib/app/bootstrap.dart içinde FirebaseStatus (starting, ready, failed) ve başlatma işlevini tanımla. main() WidgetsFlutterBinding.ensureInitialized() çağırsın, açılış ekranını hemen göstersin ve Firebase başlatmasını arka planda yapsın. Açılış ekranı Firebase sonucunu beklemesin. Hata durumu FirebaseStatus.failed olarak tutulsun, hata türü dışında ayrıntı günlüğe yazılmasın. Test ortamında başlatma işlevi dışarıdan verilebilsin. Firestore'a okuma veya yazma yapma.
```

<a id="p-24"></a>

### P-2.4 — Klasör yapısı

```text
docs/03-technical-architecture.md belgesindeki ağaca göre lib/core ve lib/features klasörlerini oluştur. Bu aşamada yalnız modellerin ve ortak yardımcıların bulunduğu klasörleri aç. Boş presentation veya data klasörü ekleme. Kökte firebase/ klasörü oluştur: firebase.json (yalnız Firestore emülatörü, sabit port 8080, kullanıcı arayüzü kapalı), firestore.rules, firestore.indexes.json (boş indeks listesi), package.json, package-lock.json ve tests/. .firebaserc ve emülatör günlüklerini .gitignore ile dışarıda tut.
```

<a id="p-25"></a>

### P-2.5 — Ortak değer kuralları

```text
lib/core/model/ altında saf Dart yardımcıları yaz. Flutter veya Firebase içe aktarma.
- ModelException(collection, field, reason): mesajı koleksiyon ve alan adını içeren hata. Arayüz metni değildir, kullanıcıya doğrudan gösterilmez.
- DateKey: YYYY-MM-DD biçiminde ve takvimde gerçek bir gün. 2027-02-29 reddedilir, 2028-02-29 kabul edilir.
- Kurus: tam sayı ve pozitif. 0, negatif ve ondalıklı değer reddedilir.
- Metin: baştaki ve sondaki boşluk kırpılır, sonra uzunluk sınırı uygulanır.
- Telefon: isteğe bağlı. Boşluklar silinir. İsteğe bağlı + ile başlayan 10–15 rakam.
- Map okuyucu: zorunlu alan yoksa, tür yanlışsa veya beklenmeyen alan varsa ModelException fırlat.
lib/core/firebase/collections.dart içinde 15 koleksiyon adını sabit olarak tanımla.
```

<a id="p-26"></a>

### P-2.6 — 15 model

```text
Aşağıdaki tablodaki her koleksiyon için değişmez bir Dart sınıfı yaz: final alanlar, const kurucu, fromMap(String id, Map<String, Object?> data), toMap(), ==, hashCode ve copyWith. Belge kimliği toMap çıktısına yazılmaz, fromMap'e ayrı verilir. fromMap P-2.5 kurallarını uygular. Modeller Firebase türü içe aktarmaz. Durumlar ve kategoriler Dart enum olarak tutulur, Firestore'a aşağıdaki küçük harfli değerlerle yazılır. Bilinmeyen değer ModelException fırlatır.
```

| Koleksiyon | Sınıf ve klasör | Belge kimliği | Alan kuralları |
|---|---|---|---|
| users | AppUser · features/account/domain | Auth uid | displayName 2–60, role: couple, organizer, vendor, admin. requestedRole?: organizer, vendor. active bool |
| events | WeddingEvent · features/events/domain | Otomatik | ownerUid, organizerUid?, title 2–80, dateKey, city 2–40, archived bool. organizerUid ownerUid ile aynı olamaz |
| budgets | Budget · features/budget/domain | eventId | targetKurus kuruş |
| expenses | Expense · features/budget/domain | Otomatik | eventId, category, amountKurus kuruş, note? en çok 200 |
| guests | Guest · features/guests/domain | Otomatik | eventId, name 1–80, phone?, tableId? |
| rsvps | Rsvp · features/guests/domain | guestId | eventId, status: pending, attending, declined |
| tables | SeatingTable · features/seating/domain | Otomatik | eventId, label 1–30, capacity 1–30, guestIds: tekrarsız, uzunluğu capacity değerini aşmaz |
| tasks | PlanTask · features/tasks/domain | Otomatik | eventId, title 2–80, dueDate? dateKey, done bool |
| vendors | Vendor · features/catalog/domain | Tedarikçi uid | businessName 2–80, city 2–40, active bool |
| venues | Venue · features/catalog/domain | Otomatik | vendorUid, name 2–80, city 2–40, capacity 1–5000, priceKurus? kuruş, active bool |
| vendor_services | VendorService · features/catalog/domain | Otomatik | vendorUid, name 2–80, category, city 2–40, priceKurus? kuruş, active bool |
| quotes | Quote · features/quotes/domain | Otomatik | eventId, vendorUid, itemType: venue, service. itemId, status: requested, priced, accepted, rejected, declined. priceKurus? kuruş, priced ve accepted durumunda zorunlu |
| bookings | Booking · features/bookings/domain | slotId | quoteId, eventId, vendorUid, dateKey, status: confirmed, cancelled, completed. priceKurus kuruş. slotId = itemType_itemId_dateKey ve kendi alanlarıyla uyumlu |
| payments | Payment · features/payments/domain | Otomatik | bookingId, eventId, amountKurus kuruş, paidOn dateKey |
| reviews | Review · features/payments/domain | bookingId | vendorUid, eventId, rating 1–5 tam sayı, text 1–1000, visible bool |

Gider ve hizmet kategorileri: venue, catering, photo, music, attire, flowers, invitation, other. Arayüzdeki Türkçe karşılıkları ilgili modülde tanımlanır.

<a id="p-27"></a>

### P-2.7 — Temel güvenlik kuralları

```text
firebase/firestore.rules içinde rules_version = '2' kullan. Açıkça izin verilmeyen her yol kapalı kalsın. Bu aşamada yalnız users koleksiyonuna izin yaz. Diğer 14 koleksiyonun kuralları kendi modülünde eklenecek.
- Oluşturma: oturumlu kişi yalnız kendi uid belgesini oluşturur. Alanlar tam olarak displayName, role, active ve isteğe bağlı requestedRole. role == 'couple', active == true, displayName 2–60 karakter metin, requestedRole yalnız organizer veya vendor.
- Okuma: kendi belgesi, e-postası doğrulanmış ve belgesi etkinse. Etkin ve doğrulanmış yönetici her profili okur.
- Güncelleme: sahibi doğrulanmış ve etkinse yalnız displayName değiştirir. Etkin ve doğrulanmış yönetici, yönetici olmayan bir profilde yalnız role (couple, organizer, vendor) ve active alanlarını değiştirir. Uygulama içinden kimse admin rolü veremez.
- Silme: herkese kapalı.
Yönetici, users/{auth.uid} belgesindeki role == 'admin' ve active == true ile tanınır. İlk yönetici yalnız Firebase konsolundan elle atanır. Kuralları canlı projeye yükleme.
```

<a id="p-28"></a>

### P-2.8 — Testler

```text
Dart birim testleri (test/models/): her model için geçerli örnekte fromMap → toMap gidiş-dönüşü aynı Map'i verir. Her zorunlu alanın eksikliği, yanlış tür, beklenmeyen alan, bilinmeyen enum değeri ve tablodaki her sınır için en az bir ret testi yaz. DateKey, Kurus ve telefon sınır değerlerini test et. Test adlarına AC kodunu yaz.
Kural testleri (firebase/tests/): Node yerleşik test çalıştırıcısı (node:test) ile @firebase/rules-unit-testing ve firebase paketlerini kullan. Proje kimliği demo-dugunplan olsun. demo- önekli kimlik canlı projeye bağlanmaz. firebase-tools geliştirme bağımlılığı olsun. Komut: firebase klasöründe npm test, bu da npx firebase emulators:exec --only firestore --project demo-dugunplan "node --test tests/" çalıştırır. P-2.7 maddelerinin her biri için bir izin ve bir ret testi yaz. Diğer 14 koleksiyonda oturumlu ve oturumsuz okuma ile yazmanın reddedildiğini doğrula. Testler arasında emülatör verisini temizle.
```

<a id="p-29"></a>

### P-2.9 — Doğrulama ve kayıt

```text
dart format lib test, flutter analyze ve flutter test çalıştır. Proje yolu Türkçe karakter içerdiği için analiz aracı çökerse Git kopyasını Türkçe karakter içermeyen geçici bir dizine al ve komutları orada çalıştır, bunu kayda yaz. firebase klasöründe npm ci ve npm test çalıştır. google-services.json varken flutter build apk --debug çalıştır, yoksa derlemenin yapılmadığını yaz. Kullanıcı izin verirse APK'yı telefona kur. İnternet açıkken ve kapalıyken açılış ekranının göründüğünü kontrol et. Sonuçları, sürümleri, paket gerekçelerini ve açık kalanları çalışma kaydına, durumu rehbere işle.
```

## Teknik gereksinimler ve iş kuralları

- Modeller saf Dart'tır. Firestore'a özgü dönüşüm, depo ve sorgular ilgili modülün data katmanında yazılır. P02 yalnız Map dönüşümünü sağlar.
- Kuruş tutarları int, günler YYYY-MM-DD metnidir. İşlem zamanı alanı bu aşamada eklenmez. İlk ihtiyaç duyan modül alanı önce [veri modeline](../docs/04-database-design.md) ekler.
- Kurallarda doğrulanmış e-posta request.auth.token.email_verified ile kontrol edilir. Kural testleri bu alanı sahte kimlikle verir.
- P01'deki 18 test korunur. Firebase başlatması gerçek main akışını değiştirdiği için test/offline_test.dart değişirse nedeni çalışma kaydına yazılır. Açılış ekranı ve sıfır Dart ağ girişimi kriteri gevşetilmez.
- Test verisi yalnız emülatöre yazılır. Canlı Firestore'a kural yüklemek, veri yazmak veya veri silmek bu görevde yoktur.

## Kabul kriterleri ve test senaryoları

| Kriter | İşlem | Beklenen sonuç |
|---|---|---|
| AC-2.1 | Ortamı ve konsol adımlarını kontrol et | Sürümler kayıtlıdır. Eksik konsol adımı varsa açıkça yazılır. Gizli değer kayıtta yoktur. |
| AC-2.2 | pubspec ve Gradle dosyalarını incele | Yalnız firebase_core ve cloud_firestore eklenmiştir. Kilit dosyası günceldir. Gerekçeler kayıtlıdır. |
| AC-2.3 | Temiz Git kopyasında analiz ve test çalıştır | google-services.json ve firebase_options.dart olmadan analiz temizdir, testler geçer. Git'te gizli Firebase dosyası yoktur. |
| AC-2.4 | Açılışı test et | Açılış ekranı Firebase sonucunu beklemeden görünür. Başlatma hatası uygulamayı kapatmaz ve failed durumu olarak okunur. |
| AC-2.5 | Ortak değer testlerini çalıştır | DateKey, Kurus, metin ve telefon sınırları beklendiği gibi kabul veya ret verir. |
| AC-2.6 | 15 model testini çalıştır | Her model gidiş-dönüşte aynı Map'i verir. Eksik alan, yanlış tür, beklenmeyen alan, bilinmeyen enum ve sınır dışı değer ModelException verir. |
| AC-2.7 | Kural testlerini emülatörde çalıştır | users için her izin ve ret senaryosu beklendiği gibidir. Kendine admin rolü yazma, active değiştirme ve başkasının profilini okuma reddedilir. Diğer 14 koleksiyonda her işlem reddedilir. |
| AC-2.8 | Telefon ve ağsız açılış | APK derlenir ve açılır. İnternet kapalıyken açılış ekranı görünür. Yapılmayan her adım ayrıca belirtilir. |
| AC-2.9 | Belgeleri karşılaştır | Rehber, çalışma kaydı ve mimari belgesi gerçek durumla uyumludur. P01 kayıtları değişmemiştir. |

## Kapsam dışı

Giriş, kayıt ve profil ekranları ile firebase_auth (P03). Düğün ve diğer modüllerin ekranları, depoları ve kuralları (P04 ve sonrası). Kuralları veya indeksleri canlı projeye yükleme, canlı veriye yazma. iOS ve web yapılandırması. Ücretli Firebase planı.

## Çıktılar

Planlanan yollar: pubspec.yaml, pubspec.lock, android/settings.gradle.kts, android/app/build.gradle.kts, lib/main.dart, lib/app/bootstrap.dart, lib/core/model/, lib/core/firebase/collections.dart, lib/features/*/domain/, firebase/firebase.json, firebase/firestore.rules, firebase/firestore.indexes.json, firebase/package.json, firebase/package-lock.json, firebase/tests/, test/models/ ve gerekirse test/offline_test.dart. Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.

## P02 plan düzeltmesi

Plan dcce69f kaydından sonra, kod yazılmadan önce incelendi. Aşağıdaki maddeler yukarıdaki promptlarla birlikte uygulanır. Çelişki olursa bu bölüm geçerlidir. Önceki metin değiştirilmedi.

<a id="p-210"></a>

### P-2.10 — Kendi profilini okuma ve rol talebi

```text
P-2.7 okuma kuralını şöyle uygula: e-postası doğrulanmış kişi, active değeri ne olursa olsun yalnız kendi users belgesini okur. Belge yoksa okuma izinli olur ve belge yok sonucu döner. Böylece uygulama profilin olmadığını veya hesabın etkin olmadığını ayırt eder. Bu okuma yalnız durum açıklaması içindir. Ad güncelleme ve S04 ekranı yine doğrulanmış ve etkin hesap ister. E-postası doğrulanmamış kişi kendi profilini oluşturabilir ama okuyamaz.
Yönetici, yönetici olmayan bir profilde role ve active alanlarına ek olarak requestedRole alanını silebilir. requestedRole alanına yeni değer yazamaz. Kullanıcı kendi requestedRole alanını oluşturma sonrasında değiştiremez.
```

<a id="p-211"></a>

### P-2.11 — Tutar sınırı ve bekleyen yazmalar

```text
Kurus için üst sınır 10.000.000.000 kuruştur (100 milyon TL). Bu değer kabul edilir, bir fazlası reddedilir. Aynı sınırı ilgili koleksiyonların kurallarında da uygula.
Firestore çevrimdışı önbelleği Android varsayılanında açık kalır. Önbellekte bekleyen yazma sunucu onayı sayılmaz. Sonraki modüllerde ekranlar, bir kaydı ancak yazma işlemi sunucu tarafından onaylandığında kaydedildi diye gösterir. Bekleyen veya başarısız yazma toplamlara ve sayaçlara eklenmez. P02'de bu karar lib/app/bootstrap.dart içinde açıklama satırıyla ve docs/03 belgesinde yazılıdır, ekran davranışı ilgili modülde test edilir.
```

<a id="p-212"></a>

### P-2.12 — Ek ortam ve kural testleri

```text
P-2.1'de Firestore emülatörünün ilk çalıştırmada internetten indirildiğini belirt. İndirme yapılmadıysa kural testlerinin çalıştırılmadığını kaydet. P-2.8 kural testlerine şunları ekle: doğrulanmamış kişinin kendi profilini oluşturabilmesi ve okuyamaması, etkin olmayan doğrulanmış kişinin kendi belgesini okuyabilmesi ama adını güncelleyememesi, belge yokken kendi uid okumasının izinli olması, başkasının uid okumasının reddi, yöneticinin requestedRole silebilmesi ama yeni değer yazamaması, kullanıcının kendi requestedRole alanını değiştirememesi. Dart testlerine Kurus üst sınırının kabul ve ret durumlarını ekle.
```

| Kriter | İşlem | Beklenen sonuç |
|---|---|---|
| AC-2.10 | Profil kural testlerini emülatörde çalıştır | P-2.10 ve P-2.12'deki her izin ve ret senaryosu beklendiği gibidir. |
| AC-2.11 | Kurus testlerini çalıştır, belgeleri incele | 10.000.000.000 kabul, 10.000.000.001 ret edilir. Bekleyen yazma kararı docs/03 ve bootstrap açıklamasında yazılıdır. |
| AC-2.12 | Emülatör indirme durumunu kayda bak | İndirme ve kural testi sonucu ayrı yazılır. Çalışmayan test geçti sayılmaz. |

## P02 imza düzeltmesi

P-2.9 telefon kurulumunda Samsung A32'deki P01 uygulamasının farklı bir hata ayıklama anahtarıyla imzalandığı görüldü. Android, imzası farklı APK'yı mevcut uygulamanın üzerine kurmadı (INSTALL_FAILED_UPDATE_INCOMPATIBLE). Derleme ortamı değiştikçe aynı sorun tekrar eder.

<a id="p-213"></a>

### P-2.13 — Projeye özel hata ayıklama imzası

```text
android/keystore/ altında bu projeye özel PKCS12 hata ayıklama anahtarı (dugunplan-debug.jks) ve aynı klasörde debug.properties dosyası oluştur. debug.properties storeFile, storePassword, keyAlias ve keyPassword değerlerini içerir. Parolayı rastgele üret, sohbete, günlüğe veya çalışma kaydına yazma. android/keystore/ klasörünü .gitignore ile Git dışında tut.
android/app/build.gradle.kts, debug.properties varsa debug imza ayarını bu anahtara yönlendirsin. Dosya yoksa Android'in varsayılan hata ayıklama anahtarı kullanılsın; böylece temiz kopya ve başka geliştirici yine derleyebilir. Release imzası bu görevin kapsamı dışındadır.
Telefondaki eski com.ilgingol.yeni.dugunplan uygulamasını kullanıcı onayıyla bir kez kaldır, yeni APK'yı kur. Uygulamada kullanıcı verisi yoktur. Başka uygulamaya dokunma.
```

**AC-2.13** — Debug APK'nın imza sertifikası parmak izi projedeki anahtarla aynıdır. android/keystore/ içeriği Git'te yoktur. Anahtar dosyası olmayan temiz kopyada analiz ve testler geçer. Aynı anahtarla derlenen sonraki APK, kaldırma gerekmeden önceki sürümün üzerine kurulur. Parola hiçbir kayıtta yer almaz.

## P02 kayıt ve komut düzeltmesi

P02 sonuçları kabul kriterleriyle karşılaştırıldığında P-2.1 ve P-2.8'deki iki maddenin gerçek uygulamanın gerisinde kaldığı görüldü. Bu metin sıfırdan çalıştıran birinin aynı sorunlara takılmaması için yazıldı. Önceki metinle çelişirse bu bölüm geçerlidir.

<a id="p-214"></a>

### P-2.14 — Araç sürümü, test komutu ve kayıt düzeltmesi

```text
firebase/package.json içinde firebase-tools geliştirme bağımlılığını ^15 sürümüne sabitle. firebase-tools 16 ve üstü Java 25 ister; proje Java 21 kullanır. Firestore emülatörü ve firebase-tools 15 için Java 21 veya üstü gerekir (P-2.1'deki "Java 11" ifadesinin yerine).
npm test betiği npx firebase emulators:exec --only firestore --project demo-dugunplan "node --test --test-concurrency=1 tests/*.test.mjs" çalıştırsın. Node 22, tests/ klasör adını tek dosya sanar ve hiç test çalıştırmaz. --test-concurrency=1 test dosyalarının aynı emülatör verisini aynı anda değiştirmesini önler.
Emülatör portu firebase/firebase.json ve firebase/tests/helpers.mjs içinde aynı değerdir. Varsayılan 8080 doluysa ikisi birlikte değiştirilir; bu projede 8085 kullanılır.
Prompt rehberinde P-2.3, P-2.4, P-2.8 ve P-2.9 satırlarının AC sütununu kriter tablosuna göre düzelt: P-2.3 → AC-2.4, P-2.4 → AC-2.3, P-2.8 → AC-2.5, AC-2.6, AC-2.7, P-2.9 → AC-2.8, AC-2.9.
Çalışma kaydına yeni bir bölüm ekle: kapalı koleksiyon testinin 14 koleksiyon ve bir sayım testinden oluştuğunu, anahtarsız temiz kopyada analiz ve test sonucunu ve ayrı derlenen sonraki APK'nın kaldırmadan üzerine kurulup kurulmadığını yaz. Önceki kayıt bölümlerini değiştirme.
```

**AC-2.14** — firebase/package.json firebase-tools ^15 ve tests/*.test.mjs içerir. npm test 53 kural testini çalıştırır; sıfır test geçti sayılmaz. Rehberdeki AC sütunu kriter tablosuyla aynıdır. docs/calisma-kaydi.md değişikliği yalnız ekleme içerir. Telefon bağlı değilse sonraki APK kurulumu yapılmadı olarak yazılır.

## P02 kör yeniden üretim

<a id="p-215"></a>

### P-2.15 — Yalnız belgelerden P02 kör yeniden üretimi

```text
Boş ve Türkçe karakter içermeyen bir dizine P01'in bitmiş hâlini (464132e kaydındaki lib, test, android, pubspec dosyaları) ve güncel AGENTS.md, docs/01–06, prompts klasörü ile .gitignore dosyasını kopyala. P02 kodu (lib/app/bootstrap.dart, lib/core, lib/features, firebase/, test/models, test/bootstrap_test.dart, test/android_signing_test.dart), README.md, docs/calisma-kaydi.md, docs/ekranlar, paket kilitleri dışındaki P02 değişiklikleri, google-services.json, android/keystore ve Git geçmişi kopyalanmaz.
Bu konuşmayı ve P02 kodunu görmemiş yeni bir yapay zekâ ajanı yalnız bu dizini okuyarak P-2.2–P-2.14 kapsamını uygulasın. Firebase konsol adımları, google-services.json, APK derlemesi ve telefon adımları bu denemede yoktur; ajan bunları yapılmadı olarak yazar. Ajan dizin dışındaki proje dosyalarını okumaz, canlı Firebase projesine bağlanmaz ve yalnız demo-dugunplan emülatörünü kullanır. Kendi dart format, flutter analyze, flutter test ve npm test sonuçlarını raporlar.
Ajan bitirdikten sonra karşılaştırma yapılır: asıl 53 kural testi ajanın firestore.rules dosyasına karşı çalıştırılır; asıl Dart testleri kopyaya eklenip referans değiştirilmeden flutter analyze ve flutter test çalıştırılır. Derlenmeyen veya başarısız testler, eksik ya da belirsiz prompt maddeleri ve ajanın yorumladığı noktalar çalışma kaydına yazılır. Kopyadaki kod asıl projeye aktarılmaz. GitHub gönderimi yapılmaz.
```

**AC-2.15** — Ajanın gördüğü dosya listesi kayıtlıdır. Ajanın kendi sonuçları, asıl kural testlerinin ajanın kurallarına karşı sonucu ve asıl Dart testlerinin kopyadaki sonucu ayrı raporlanır. Her başarısız veya derlenmeyen test için ilgili prompt maddesi belirtilir. Asıl uygulama kodu değişmez. Prompt düzeltmesi gerekirse yeni numarayla ayrıca planlanır.

## P02 kör deneme düzeltmesi

<a id="p-216"></a>

### P-2.16 — Kör denemenin gösterdiği belirsizlikleri netleştirme

Madde 1–4'teki kurallar P02 uygulamasında belirlenmişti; [P-2.15](#p-215) kör denemesi bunların belgelerde yazılı olmadığını gösterdi. Madde 5–8 yeni değişikliktir. Önceki metinle çelişirse bu bölüm geçerlidir.

```text
docs/04-database-design.md "Bütünlük kontrolleri" bölümüne şu kuralları ekle:
1. Kimlik: belge kimlikleri ve dış anahtarlar 1–128 karakterdir, / içermez, . veya .. olamaz, __ ile başlayıp __ ile bitemez. venues ve vendor_services belge kimlikleri yalnız harf ve rakamdan oluşur ([A-Za-z0-9]+). "Sabit biçimli ilan kimliği" budur; slotId = itemType_itemId_dateKey bu sayede tek biçimde ayrılır ve tarih kısmı dateKey alanına eşittir.
2. Metin: baştaki ve sondaki boşluk kırpılır, uzunluk kırpılmış metinde ölçülür ve metin kırpılmış hâliyle kaydedilir. users kuralı displayName alanının kırpılmış olmasını ister (displayName == displayName.trim()). Dart tarafında uzunluk String.length ile ölçülür.
3. İsteğe bağlı alan: Map'te yoksa veya değeri null ise alan yok sayılır; toMap boş isteğe bağlı alanı yazmaz. expenses.note varsa 1–200 karakterdir; not yoksa alan yazılmaz. Telefonda boşluk, sekme ve satır sonu dahil bütün boşluk karakterleri silinir.
4. Teklif fiyatı: priceKurus priced ve accepted durumunda zorunlu, requested, rejected ve declined durumunda isteğe bağlıdır.
Uygulama ve test değişiklikleri:
5. analysis_options.yaml içinde analyzer.exclude listesine firebase/** ekle. firebase/ içinde npm ci yapıldığında node_modules altındaki firebase-tools Dart şablonu flutter analyze sonucuna girmemeli.
6. Emülatör portu için P-2.4'teki 8080 ifadesi yerine firebase/firebase.json içindeki değer geçerlidir; bu projede 8085.
7. AC-2.14'teki 53 sayısı bu uygulamanın sonucudur. Ölçüt: npm test sıfırdan fazla test çalıştırır, hepsi geçer ve P-2.7, P-2.10 ve P-2.12 maddelerinin her biri en az bir testle kapsanır.
8. test/android_signing_test.dart Gradle kodunu birebir aramasın; keystore/debug.properties yolunu, signingConfigs içindeki debug ayarını ve .gitignore kuralını denetlesin. İmzanın asıl kanıtı apksigner parmak izidir.
Adlandırma kararı: model sınıf adları ve klasörleri P-2.6 tablosunda verilmiştir. Yardımcı sınıf, işlev ve enum adları (örneğin Values, FirebaseBootstrap, ItemType) bilerek zorunlu tutulmaz; kabul davranışla ölçülür. Asıl Dart testleri bu adlara bağlı uygulama testleridir ve başka bir uygulamada derlenmemeleri beklenir.
```

**AC-2.16** — firebase/node_modules bulunan kopyada flutter analyze sorun bulmaz. docs/04 madde 1–4'teki kuralları içerir ve değerler koddaki Values, MapReader ve firestore.rules ile aynıdır. android_signing_test geçer; Gradle dosyasından keystore yolu kaldırılırsa başarısız olur. flutter test ve npm test tümüyle geçer. docs/calisma-kaydi.md değişikliği yalnız ekleme içerir.

<a id="p-217"></a>

### P-2.17 — İlan kimliği biçiminin modellerde denetlenmesi

P-2.16 uygulanmadan önce, madde 1'deki ilan kimliği biçiminin P02 kodunda yalnız Booking slotId'sinde denetlendiği görüldü. Venue, VendorService ve Quote alt çizgili kimliği kabul ediyordu; böyle bir ilan için rezervasyon kimliği üretilemezdi.

```text
lib/core/model/values.dart içine ilan kimliği denetimi ekle: Values.id kurallarına ek olarak yalnız harf ve rakam ([A-Za-z0-9]+). Venue ve VendorService belge kimliğini, Quote.itemId alanını ve Booking.slotId yardımcısının itemId girdisini bu denetimden geçir. Booking.fromMap'teki slotId deseni aynı kalır. Model testlerine alt çizgili, tireli ve Türkçe harfli ilan kimliğinin reddini, harf ve rakamlı kimliğin kabulünü ekle.
```

**AC-2.17** — venues ve vendor_services için "Mekan_01", "Mekan-01" ve "Mekân01" kimlikleri ModelException verir, "Mekan01" kabul edilir. Quote.itemId için aynı sonuçlar alınır. Önceki model testleri geçmeye devam eder.
