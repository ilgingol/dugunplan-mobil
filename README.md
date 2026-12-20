# DüğünPlan

DüğünPlan, çiftlerin düğün hazırlıklarını tek bir yerden yönetebilmesi için geliştirilen bir Android uygulamasıdır. Çiftlerin bütçeyi, davetlileri ve görevleri takip etmesi, organizatörlerle plan yapması ve tedarikçilerden teklif alması hedefleniyor.

[DüğünPlan · PDD Rehberi](prompts/README.md)

## [P01 — Mimari ve Kurulum](prompts/01-project-setup.md)

P01, Flutter projesinin Android kurulumunu, Firebase bağlantısını ve ekranlar arasındaki geçişleri kapsar. Uygulama açıldığında oturum durumunu kontrol eder. Bağlantı kurulamazsa kullanıcı **Tekrar dene** düğmesiyle kontrolü yenileyebilir.

| Oturum durumu | Erişilebilen ekranlar |
|---|---|
| Giriş yapılmamış | Giriş ve kayıt |
| E-posta doğrulanmamış | E-posta doğrulama |
| E-posta doğrulanmış | Profilim veya eksik profili tamamlama |

Kullanıcılar şifrelerini sıfırlayabilir ve doğrulama e-postasını yeniden isteyebilir. P01’de tanımlanan 17 rotanın erişim kuralları [yönlendirme testleriyle](test/widget_test.dart) kontrol edilir.

## [P02 — Firebase ve Veri Modeli](prompts/02-database-implementation.md)

DüğünPlan, [15 Firestore koleksiyonundaki](docs/04-database-design.md) kayıtları Dart modellerine dönüştürür. Belge kimliği kayıt yolundan alınır. Eksik veya fazladan alanlar, hatalı veri türleri ve geçersiz belge kimlikleri reddedilir. Para tutarları tam sayı kuruş olarak saklanır.

Örneğin bir ödeme düzenlendiğinde oluşturma zamanı korunur. Uygulama yalnızca değişen alanları gönderir ve güncelleme zamanını Firestore belirler.

**Yerel kural testi** için Java ve Node.js kurulu bir ortamda proje kökünden aşağıdaki komutları çalıştırın.

```sh
cd rules-tests
npm ci
npm test
```

Testler `demo-dugunplan` emülatöründe çalışır. P04 yerel kuralları profil ve düğün işlemlerini oturuma ve role göre sınırlar. Diğer koleksiyonlar kapalıdır. **Bu kuralları canlı projeye yayımlamayın.**

[P02 kabul kriterleri](prompts/02-database-implementation.md) · [Test sonuçları](docs/execution-log.md)

## [P03 — Kimlik Doğrulama ve Profil](prompts/03-authentication.md)

Kullanıcı e-posta adresini doğruladığında **Profilim** ekranında adını, e-posta adresini ve etkin rolünü görür. Profil kaydı eksikse aynı ekranda tamamlayabilir. Ad değişiklikleri sunucu onayından sonra ekrana yansır.

Yeni hesaplar **Çift** rolüyle açılır. Organizatör ve tedarikçi seçimleri yönetici onayı gerektiren taleplerdir. Kayıt ekranından yönetici rolü seçilemez.

[Profil akışı ve yetkiler](docs/modules/03-authentication.md) · [Doğrulama kayıtları](docs/execution-log.md)

## [P04 — Düğün Yönetimi](prompts/04-event-management.md)

**Çift** hesabıyla Profilim → Düğünlerim → Düğün oluştur yolunu izleyin. Başlığı, tarihi ve şehri girin. Organizatör atamak isterseniz organizatörün paylaştığı kimliği kullanın.

**Organizatör** hesabıyla Profilim → Atanan düğünler ekranında kimliğinizi seçip kopyalayabilirsiniz. Yalnızca size atanan düğünleri görüntüleyebilirsiniz.

Düğün tarihi ilk kayıttan sonra sabit kalır. Çift başlığı, şehri ve organizatör atamasını güncelleyebilir. Arşivlenen düğün listede kalır. Arşivleme geri alınamaz.

[Veri akışı ve erişim sınırları](docs/modules/04-event-management.md) · [Test kayıtları](docs/execution-log.md)

## Planlanan özellikler

| Kullanıcı | Yapabilecekleri |
|---|---|
| Çift | Bütçe ve giderleri takip etme, davetlileri ve masa düzenini yönetme, teklif alma ve rezervasyon yapma |
| Organizatör | Kendisine atanan düğünlerde görevleri ve hazırlıkları koordine etme |
| Tedarikçi | Mekân ve hizmetlerini listeleme, fiyat teklifi verme ve rezervasyon takibi |
| Yönetici | Kullanıcı rollerini, hesap durumlarını ve yorumların görünürlüğünü yönetme |

## Teknolojiler

Uygulama Flutter ve Dart ile geliştiriliyor. Riverpod uygulama durumunu, GoRouter ekran geçişlerini yönetiyor. Kimlik doğrulama için Firebase Authentication, veri saklama için Cloud Firestore kullanılıyor.

## Android'de çalıştırma

Geliştirme ortamında Flutter 3.47.6, Dart 3.13.5 ve Android SDK kullanılıyor.

1. Firebase projesine erişiminiz varsa Android istemci yapılandırmasını indirip `android/app/google-services.json` konumuna yerleştirin. Bu dosya Git dışında tutulur.
2. Bir Android emülatörü başlatın veya USB hata ayıklaması açık bir Android cihaz bağlayın.
3. Proje kökünde aşağıdaki komutları çalıştırın.

```powershell
flutter pub get
flutter run
```

Uygulama varsayılan olarak canlı Firebase projesine bağlanır.

## Testler

```powershell
flutter analyze
flutter test
```

[Testler](test/) oturum değişikliklerini, yönlendirme kurallarını ve giriş ile kayıt formlarının farklı ekran boyutlarındaki davranışını kapsar.

## Proje belgeleri

Mobil Yazılım Geliştirme dersi kapsamında Prompt Driven Development (PDD) yaklaşımı kullanılıyor.

- [Gereksinimler](docs/02-functional-requirements.md) ve [kontrol listesi](docs/07-requirements-checklist.md)
- [Teknik mimari](docs/03-technical-architecture.md) ve [veri modeli](docs/04-database-design.md)
- [Arayüz tasarımı](docs/05-ui-ux-guidelines.md) ve [yetkilendirme](docs/06-authentication-authorization.md)
- [Promptlar](docs/prompts/), [modül belgeleri](docs/modules/) ve [test kayıtları](docs/execution-log.md)

Başlıklarda kullanılan Libre Baskerville yazı tipinin [lisansı](assets/OFL.txt) uygulamayla birlikte gelir.
