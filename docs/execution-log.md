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
