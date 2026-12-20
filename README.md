# DüğünPlan

Flutter ve Firebase ile geliştirilen düğün planlama uygulaması. Çiftlerin bütçe, davetli ve görevlerini takip etmesi, organizatör ve tedarikçilerle çalışması hedefleniyor.

## P01 · Yeniden geliştirme

Bu depo, daha önce yerel olarak geliştirilen P15 sürümünün aşamalı yeniden değerlendirmesidir. P01 arşivindeki Android başlangıç yapısı ve 17 rota, P15’in hesap bileşenleri, Firebase bağlantısı ve görsel tasarımıyla birleştirildi. Önceki aşamaların GitHub'a anlık gönderildiği varsayılmamalıdır.

Bu aşamada oturum hatasından sonra yeniden bağlanma ve rota sınırları ele alındı. Oturumu kapalı kullanıcı giriş veya kayda, doğrulanmamış kullanıcı doğrulamaya, doğrulanmış kullanıcı profil başlangıcına yönlendirilir. Diğer modüller bu kopyada henüz açılmadı.

| Hedef rol | Planlanan kapsam |
|---|---|
| Çift | Düğün planı, bütçe, davetliler ve rezervasyonlar |
| Organizatör | Atandığı düğünlerin koordinasyonu |
| Tedarikçi | Hizmetler ve teklifler |
| Yönetici | Hesaplar ve yorumların görünürlüğü |

## PDD belgeleri

- [Ders gereksinimleri](docs/00-hoca-duyurusu.md) · [İster kontrol listesi](docs/07-requirements-checklist.md)
- [Mimari](docs/03-technical-architecture.md) · [Tasarım](docs/05-ui-ux-guidelines.md) · [Rol kuralları](docs/06-authentication-authorization.md)
- [Promptlar](prompts/README.md) · [P01 modülü](docs/modules/01-project-setup.md) · [Kabul kriterleri](docs/traceability.md) · [Test kayıtları](docs/execution-log.md)

## Android geliştirme ortamı

Flutter 3.47.6, Dart 3.13.5 ve Android SDK kullanıldı. Yetkili geliştirici, Firebase Android istemci dosyasını `android/app/google-services.json` yoluna koymalıdır. Bu dosya Git dışında tutulur. Varsayılan bağlantı canlı projeyedir. Testler gerçek kullanıcı oluşturmaz.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

## Kaynak düzeni

[Uygulama ve yönlendirme](lib/app/) · [Tasarım ve ortak bileşenler](lib/core/) · [Hesap işlemleri](lib/features/auth/) · [Testler](test/)

Başlıklarda kullanılan Libre Baskerville yazı tipinin [lisansı](assets/OFL.txt) uygulamayla birlikte gelir.
