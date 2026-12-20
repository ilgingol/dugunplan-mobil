# DüğünPlan · Uygulama ve test günlüğü

20.12.2026 tarihinde P01 ve P02 için sonradan düzenlenen eşleştirmeler özgün promptlardan ayrı tutuldu. P01’de P-1.7 ve P-1.8, P02’de P-2.4 ve P-2.5 uygulamadan önce yazıldı.

## P01 • 20.12.2026

Yerel P15 yedeği 266 dosya ile karşılaştırıldı. P-1.7 ve P-1.8 uygulamadan önce kaydedildi. Mevcut bağımlılık çözümü, önceki sürümün aynı pubspec.yaml ve pubspec.lock dosyalarına dayanır.

| Durum | Kontrol | Sonuç |
|---|---|---|
| PASS | dart format --output=none --set-exit-if-changed lib test | 19 dosya, değişiklik yok |
| PASS | flutter analyze --no-pub | İlk uyarı testte süslü parantez eklenerek giderildi. Son analiz temiz. |
| PASS | flutter test --no-pub -r expanded | 10/10. İki yeni test, giriş ve kayıt ekranları, oturum akışları. |
| PASS | flutter build bundle --debug --no-pub --target-platform android-arm64 | Flutter varlıkları ve kernel üretildi. |
| FAIL | flutter build apk --debug --no-pub | Gradle dağıtımı için ağ erişimi reddedildi. Yerel Gradle ile çevrimdışı denemede Flutter eklenti klasörüne yazma kontrolü geçmedi. |
| NOT RUN | Fiziksel cihaz | ADB listesi boş. |
| NOT RUN | Firestore emülatörü | Bu aşamada kurallar değiştirilmedi. Canlı işlem veya dağıtım yapılmadı. |

Sonraki kontrol tam APK derlemesi ve cihaz açılışıdır. P02 ve P16 başlatılmadı.

## P02 • 20.12.2026

P02 arşivinden model, depo arayüzü, dönüşüm ve test dosyaları alındı. P01 hesap modeli korundu. P-2.4 ve P-2.5 koddan önce kaydedildi. Kimlik doğrulamasına yalnız boşluktan oluşan değerler, erişim testlerine liste sorguları eklendi.

| Durum | Kontrol | Sonuç |
|---|---|---|
| PASS | `flutter analyze --no-pub` | Sorun bulunmadı. |
| PASS | `flutter test --no-pub -r expanded` | 76/76 geçti. P01 testleri dahil. |
| PASS | `firebase emulators:exec --config firebase.test.json --project demo-dugunplan --only firestore "node --experimental-loader ../work/p08-resolve.mjs --test rules-tests/deny.test.mjs"` | 32/32 geçti. 16 yol × 2 oturum × 5 işlem. |
| NOT RUN | APK, fiziksel cihaz ve canlı Firebase | Cihaz doğrulaması açık. Dağıtım yapılmadı. |

Flutter araçları yerel SDK üzerinden aynı bağımlılık çözümüyle çalıştırıldı. Node testleri için mevcut kurulu bağımlılıkları bulan yerel yükleyici kullanıldı. Temiz npm kurulumu ayrıca sınanmadı.

### P02 · Samsung A32 hazırlığı

- PASS — 20.12.2026 tarihinde USB bağlantısı doğrulandı. Kurulu APK yedeği ile cihazdaki dosyanın SHA-256 değerleri eşleşti.
- PASS — `flutter build bundle --debug --no-pub --target-platform android-arm64` çıktısındaki 15 dosya test APK’sında doğrulandı. Android ikili dosyaları ve imza sertifikası mevcut sürümle aynı. Bu paket tam Gradle derlemesiyle üretilmedi.
- NOT RUN — Telefon görüşmesi sırasında kurulum ve ekran testi beklemeye alındı.

### P02 · Samsung A32 cihaz testi · 20.12.2026

- PASS — Flutter testleri 76/76 ve yerel Firestore testleri 32/32 aynı komutlarla tekrar geçti.
- PASS — `adb install -r -t` sonrası kurulu APK ile P02 paketinin SHA-256 değerleri eşleşti.
- FAIL — `adb shell am start -W -n com.ilgingol.dugunplan/.MainActivity` zaman aşımı bildirdi. Android olay günlüğünde açılış 11.257 ms sürdü. Tek ölçüm debug paketine aittir.
- PASS — Ekran görüntüsünde mevcut oturumla Profil başlığı, geliştirme aşaması açıklaması ve Çıkış yap düğmesi görünür. Taşma görülmedi. İncelenen işlem günlüklerinde çökme veya Flutter hata kaydı bulunmadı.
- PASS — Uygulama kaldırılmadan yedek APK geri yüklendi. Kurulu paketin SHA-256 değeri test öncesiyle aynı.
- NOT RUN — Cihazda yeni hesap açma, oturum kapatma ve canlı Firestore kayıt işlemleri denenmedi.

## P03 • 20.12.2026

FR01 kapsamında S01, S02, S16 ve S17 değerlendirildi. P-3.1–7 mevcut eşleştirmelerden alındı. P-3.8 uygulamadan önce kaydedildi. P03 arşivindeki profil kuralları ve testleri uyarlandı. Profil ekranı mevcut hesap akışına bağlandı. Pasif veya farklı UID’ye ait kayıtların baş harfleri dahil tüm profil alanları gizlendi.

| Durum | Kontrol | Sonuç |
|---|---|---|
| PASS | `dart format` | Yönlendirme, profil ve test dosyaları biçimlendirildi. |
| PASS | `flutter analyze --no-pub` | Sorun yok. |
| PASS | `flutter test --no-pub -r expanded` | 90/90. Dört rol, yetki kaybı, eksik profil, ad değişikliği, çıkış, 360×800 ve 412×915 boyutlarında 1,6 metin ölçeği ve klavye dahil. |
| PASS | `firebase emulators:exec --config firebase.test.json --project demo-dugunplan --only firestore "node --experimental-loader ../work/p08-resolve.mjs --test rules-tests/deny.test.mjs"` | 40/40. P02 ile aynı yerel bağımlılık yükleyicisi kullanıldı. |
| PASS | `flutter build bundle --debug --no-pub --target-platform android-arm64` | Flutter dosyaları mevcut Android paketine eklendi. Test APK’sının imza sertifikası ve kurulum sonrası dosya özeti doğrulandı. |
| PASS | `adb shell am start -W` | Samsung A32 soğuk açılış süresi 10,327 saniye. |
| FAIL | İlk oturum okuması | Oturum bilgilerine ulaşılamadı. Nedeni kesinleşmedi. |
| PASS | Tekrar dene | Aynı oturumda profil, baş harf, Çift rolü, ad alanı, kaydet ve çıkış eylemleri görüntülendi. Ekran görüntüsünde taşma yok. Kişisel veri içeren görsel depoya eklenmedi. |
| NOT RUN | Gerçek cihazda yazma, çıkış, hesap değiştirme, tam Gradle derlemesi | Mevcut hesap değiştirilmedi. Organizatör, tedarikçi ve yönetici gösterimi widget testleriyle kontrol edildi. Canlı kurallar yayımlanmadı. |
| PASS | Geri yükleme | A32’deki önceki APK uygulama kaldırılmadan geri yüklendi ve SHA-256 değeri ilk yedekle eşleşti. |

## P04 • 20.12.2026

FR02 ve FR14 kapsamında P04 arşivinden liste, düzenleyici, model ve erişim kuralları uyarlandı. P-4.1–3 sonradan yapılan eşleştirmelerdir. P-4.4 ve P-4.5 uygulamadan önce kaydedildi. Mevcut oturum dinleyicisi ve P02 indeksleri kullanıldı. Yeni paket ve canlı dağıtım yok.

| Durum | Kontrol | Sonuç |
|---|---|---|
| PASS | `dart format --output=none --set-exit-if-changed lib test` | 55 dosya, değişiklik gerekmedi. |
| PASS | `flutter analyze --no-pub` | Sorun bulunmadı. |
| PASS | `flutter test --no-pub -r expanded` | 101/101. Geçersiz tarih ve UID, arşiv onayı, rol kaybı, çakışma, çift gönderim ve iki ekran boyutunda 1,5 yazı ölçeğiyle klavye kontrolü dahil. |
| PASS | `firebase emulators:exec --config firebase.test.json --project demo-dugunplan --only firestore "node --experimental-loader ../work/p08-resolve.mjs --test rules-tests/deny.test.mjs"` | Mevcut yerel bağımlılıkları kullanan 45/45 test geçti. Beş P04 senaryosu sahiplik, atama, yasak işlemler, sorgu sınırları ve takvim doğrulamasını kapsıyor. |
| PASS | `flutter build bundle --debug --no-pub --target-platform android-arm64` | P04 Flutter çıktısı kurulu Android paketinin yedeği kullanılarak paketlendi. İmzalar eşleşti. |
| NOT RUN | Tam Gradle derlemesi, canlı yazma ve gerçek organizatör oturumu | Canlı veriler korunur. Atama ve değiştirme emülatörde, organizatör ekranı widget testinde sınandı. |
| PASS | Samsung A32, Android 13 | Soğuk açılış 6,806 saniye. Profil → Düğünlerim → Yeni düğün ekranları açıldı. Mevcut liste ve form görselleri incelendi. Kayıt gönderilmedi. Test öncesi APK geri yüklendi ve SHA-256 eşleşti. |
| PASS | P-4.6 görsel kontrolü | Cihaz incelemesinden sonra üst hizalama, tarih etiketi ve simgeler düzeltildi. Son hâli Flutter widget önizlemelerinde test verisi ve Roboto ile incelendi. Geçici önizleme aracı ve cihaz görselleri depoya eklenmedi. Bu son görünüm telefona tekrar kurulmadı. |

## P01–P04 · Belge denetimi

Hocanın örneğindeki amaç, bağlam, promptlar, kabul kriterleri, kapsam dışı işlemler ve çıktılar korundu. Teknik gereksinimler, iş kuralları ve senaryo tabloları uygulama sonrasında eklendi. P01’in ilk renk şartı ve arşiv karşılaştırması tarihsel kapsamlarıyla işaretlendi.

- PASS — 27 alt prompt metni 0b480e5 sürümüyle karşılaştırıldı. Kod blokları aynı kaldı. Her numaranın bir kabul kriteri, senaryo satırı ve izlenebilirlik kaydı var.
- PASS — Yerel Markdown bağlantılarının dosya ve başlık hedefleri denetlendi. Özgün aşama arşivi, kaynak kod ve test dosyalarında değişiklik yok.
- NOT RUN — Bu değişiklik yalnızca belgelere ait. Flutter, cihaz ve emülatör sonuçları ilgili aşamaların kayıtlarıdır.
