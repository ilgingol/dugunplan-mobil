# DüğünPlan

Çiftler düğünlerini planlar, organizatörler kendilerine atanan etkinlikleri takip eder, tedarikçiler teklif verir. Yönetici rol taleplerini ve yorumları denetler.

**Durum** — P01 · Android açılış ekranı. Samsung A32’de açıldı. 18 test geçti. Dart ağ istemcileri engelliyken açılış doğrulandı. Kullanıcı, Samsung A32’de internet kapalıyken açılış ekranını gördüğünü doğruladı. Hedef platform Android, geliştirme dili Dart, arayüz çatısı Flutter. Çevrimiçi işlemler için Firebase Authentication ve Cloud Firestore planlandı.

## Nereden başlamalı?

1. [Proje kapsamını](docs/01-project-overview.md) ve [ekran akışlarını](docs/02-functional-requirements.md) oku.
2. [Mimari](docs/03-technical-architecture.md), [veri modeli](docs/04-database-design.md), [arayüz](docs/05-ui-ux-guidelines.md) ve [yetki tablosunu](docs/06-authentication-authorization.md) kontrol et.
3. [Prompt rehberinden](prompts/README.md) ilgili görevi aç. [Kabul kriterlerini](prompts/01-kurulum.md) ve [gerçek sonuçları](docs/calisma-kaydi.md) karşılaştır.

[Çalışma kuralları](AGENTS.md)

## Yerel çalıştırma

Flutter 3.47.6 (Dart 3.13.5), JDK 21 ve Android SDK 36 ile proje kökünde çalıştırın. Önbellek boşsa ilk kurulum internet gerektirir.

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter build apk --debug
flutter devices
flutter run
```

[Flutter önizlemesi](docs/ekranlar/P01.png) · [Test ve derleme durumu](docs/calisma-kaydi.md)

Birden fazla cihaz varsa `flutter run -d CIHAZ_KIMLIGI` ile seç. P01 yalnız başlık, kıyı çizimi ve açıklamayı gösterir. Bu aşamada giriş ekranına geçiş yoktur.

## P01 doğrulaması

| Denetim | Sonuç |
|---|---|
| Kurulum ve cihaz | APK üretildi, Samsung A32’de açıldı |
| Flutter analizi | Sorun bulunmadı |
| [Boyut ve metin](test/widget_test.dart) | 4 test geçti |
| [Görsel, erişilebilirlik ve Android kaynakları](test/visual_test.dart) | 12 test geçti |
| [Android simgesi](test/launcher_test.dart) | 1 test geçti |
| [Ağ istemcileri engelli açılış](test/offline_test.dart) | 1 test geçti |
| [İkinci uygulama denemesi](docs/calisma-kaydi.md#yeniden-uretim) | Aynı 18 test geçti. Bağımsız geliştirici denemesi yapılmadı |

[Kurulum ve çizim promptları](prompts/01-kurulum.md) · [Görsel ölçüler](docs/05-ui-ux-guidelines.md#p01-cizim) · [Çizim referansı](test/goldens/coast.png)
