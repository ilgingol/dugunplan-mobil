# DüğünPlan

Çiftler düğünlerini planlar, organizatörler kendilerine atanan etkinlikleri takip eder, tedarikçiler teklif verir. Yönetici rol taleplerini ve yorumları denetler.

**Durum** — P03 · Giriş, kayıt, e-posta doğrulama ve profil ekranları (S01–S04), oturuma göre yönlendirme ve etkin olmayan hesap görünümü. 559 Dart testi ve 53 kural testi geçti. Plan koddan önce bağımsız bir incelemeyle sınandı; ekranlar onaylanan taslağa göre yapıldı. Samsung A32'de bilgisayardaki Firebase emülatörlerine bağlı olarak sekiz senaryo denendi. Kullanıcı onayıyla güvenlik kuralları canlı projeye yüklendi; kullanıcı kendi e-postasıyla kayıt olup doğruladı ve profilini açtı. Düğün ekranları P04'te gelecek. Hedef platform Android, geliştirme dili Dart, arayüz çatısı Flutter, arka uç Firebase Authentication ve Cloud Firestore.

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

[Flutter önizlemesi](docs/ekranlar/P01.png) · [P03 ekranları](docs/ekranlar/P03-S01.png) · [P03 taslağı](docs/ekranlar/P03-taslak.png) · [Test ve derleme durumu](docs/calisma-kaydi.md)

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
