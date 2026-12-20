# 01 — Mimari ve Kurulum

Bu modül Android uygulamasının açılışını, ortak temayı ve oturum durumuna göre ekran yönlendirmelerini kapsar.

[Modül promptu](../docs/prompts/01-project-setup.md) · [Uygulama kaydı](../docs/modules/01-project-setup.md)

> Teknik gereksinimler, iş kuralları ve senaryo tablosu mevcut uygulama incelenerek sonradan belgelendi. [Kaynak ve aşama kayıtları](../docs/execution-log.md)

## Amaç

Android uygulamasını ortak tema ve korumalı gezinme ile başlat.

## Bağlam

Temel proje · P00, mimari ve UI sözleşmesi. Firestore kapsamı — Doğrudan kayıt yok. [Ortak kurallar](README.md#ortak-bağlam) geçerlidir.

## Teknik Gereksinimler

Oturumu Riverpod ile izle. GoRouter’daki 17 yolun erişimini oturum durumu ve etkin role göre sınırla. Tema ve marka bileşenlerini tek kaynaktan kullan.

## İş Kuralları

Oturum okunurken özel içerik gösterme. Hata durumunda kullanıcıya teknik ayrıntı vermeden yeniden deneme sun. Rol bilgisi yoksa doğrulanmış oturumu profile yönlendir.

## Promptlar

<a id="p-1-1"></a>

### P-1.1 — Tema

```text
Material 3 temasını ve ortak form, düğme ve durum bileşenlerini UI belgesindeki ölçülerle kur.
```

<a id="p-1-2"></a>

### P-1.2 — Gezinme

```text
GoRouter tablosunu oturum durumuna göre yönlendir. Girişsiz ziyaretçiye özel ekran açma.
```

<a id="p-1-3"></a>

### P-1.3 — Başlangıç

```text
Başlangıçta bağımlılıkları ProviderScope üzerinden sağla. Bağlantı kurulamazsa tekrar deneme sun.
```

<a id="p-1-4"></a>

### P-1.4 — Görsel kimlik (uygulama öncesi)

```text
Bordo ve fildişi tema, yerel Libre Baskerville, ortak kapak, form ve açılış işaretini uygula. Firebase, erişim ve veri modelini koru.
```

<a id="p-1-5"></a>

### P-1.5 — Marka

```text
DP işaretini ve ayrı kapakları yerel olarak kullan. Onaylı üç ekranı esas al. Veri modelini, rotaları ve yetkileri koru.
```

<a id="p-1-6"></a>

### P-1.6 — Proje klasörü ve doküman düzeni

```text
Onaylanan P15 sürümünü VS Code'da doğrudan açılacak bir kökte hazırla. README'de roller, kurulum, testler ve PDD belgelerini ilişkilendir. İster kontrol listesi oluştur. Özgün prompt arşivini, kaynak kodu ve GitHub'daki ilk bölümün sınırını koru.
```

<a id="p-1-7"></a>

### P-1.7 — Yeniden geliştirme • Oturum kurtarma

```text
P01 Android iskeletini P15'in bordo teması, DP işareti ve hesap bileşenleriyle yeniden kur. Firebase kimliğini koru. Oturum kaynağı hata verirse özel ekran gösterme. Türkçe hata ekranından tekrar denendiğinde kimlik akışını yeniden başlat. Başlangıçta, beklerken ve hatada sahte veri gösterme.
```

<a id="p-1-8"></a>

### P-1.8 — Gezinme sınırları

```text
Kayıtlı yolların tamamını oturum kapalı, doğrulama bekliyor ve doğrulanmış durumlarında kontrol et. Sonraki modüller açılana kadar doğrulanmış kullanıcıyı yalnız profil başlangıcına yönlendir.
```

## Kabul Kriterleri

- **AC-1.1** Giriş formu iki test boyutunda taşmaz. İlk renk şartı (#7C4658) AC-1.4 ile değişti.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).
- **AC-1.2** 17 yol kayıtlıdır ve korumalı bağlantı giriş ekranına döner.
  - Kontrol — [events_test.dart](../test/events_test.dart), [widget_test.dart](../test/widget_test.dart).
- **AC-1.3** Android uygulaması başlatıldığında giriş veya mevcut oturuma uygun ekran açılır.
  - Kontrol — [Aşama bazında Android kontrolleri](../docs/execution-log.md).

- **AC-1.4** Birincil renk #652E42 olur. Eski AC-1.1 renk şartı bu seçimle geçersizdir. 17 rota korunur.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).

- **AC-1.5** Girişte ve ana sayfada DüğünPlan okunur.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).

- **AC-1.6** Proje kökünde pubspec.yaml bulunur. Kılavuz bağlantıları açılır. P15 İmza ile birebir eşitlik yalnızca arşiv teslimi için tanımlanmıştı. İstemci yapılandırması paylaşım paketine girmez.
  - Kontrol — Dosya listesi, göreli bağlantılar ve içerik karşılaştırması.

- **AC-1.7** İlk kimlik okuması hata verdiğinde özel içerik ve ham hata görünmez. Tekrar dene ile ikinci abonelik başlar ve oturum yoksa giriş açılır.
- **AC-1.8** 17 yol × 3 durum için izin ve yönlendirme doğrulanır. Giriş ve kayıt 360×800 ve 412×915 boyutlarında büyük metinle sınanır.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).

## Kapsam Dışı

Yeni rota veya paket ekleme.

## Çıktılar

- [`lib/app/bootstrap.dart`](../lib/app/bootstrap.dart)
- [`lib/app/router.dart`](../lib/app/router.dart)
- [`lib/core/theme/theme.dart`](../lib/core/theme/theme.dart)
- [`lib/core/widgets/shared.dart`](../lib/core/widgets/shared.dart)
- [`lib/main.dart`](../lib/main.dart)

Doğrulama araçları — [widget_test.dart](../test/widget_test.dart).

[Marka bileşenleri](../lib/core/widgets/atelier.dart) · [İsterler](../docs/07-requirements-checklist.md)

## Test Senaryoları ve Sonuçları

P01’de 10 Flutter testi geçti. Tam APK derlemesi başarısız oldu. A32 açılışı sonraki aşamalarda sınandı. [Uygulama günlüğü](../docs/execution-log.md)

| Kriter | Senaryo ve beklenen davranış | Sonuç |
|---|---|---|
| AC-1.1 | 360 ve 412 piksel genişlikte giriş formunu aç. Taşma olmamalı. | Form geçti, renk için AC-1.4 |
| AC-1.2 | Oturum açmadan özel bir yola git. Giriş ekranı açılmalı. | Geçti |
| AC-1.3 | Android uygulamasını başlat. Oturuma uygun ilk ekranı gözle. | P01 cihaz testi yapılmadı |
| AC-1.4 | Birincil rengi ve rota sayısını denetle. #652E42 ve 17 yol beklenir. | Geçti |
| AC-1.5 | Girişte marka yazısını ara. Ana sayfa kontrolünü P05’te yap. | Giriş geçti, ana sayfa açık |
| AC-1.6 | Proje kökünden kurulum ve PDD bağlantılarını izle. Arşiv eşitliği ayrı kontroldür. | Kısmi, arşiv eşitliği sınanmadı |
| AC-1.7 | İlk kimlik okumasını hataya düşür. Tekrar denendiğinde ikinci abonelik başlamalı. | Geçti |
| AC-1.8 | 17 yolu üç oturum durumunda rol bilgisi olmadan denetle. Özel ekran açılmamalı. | Geçti |
