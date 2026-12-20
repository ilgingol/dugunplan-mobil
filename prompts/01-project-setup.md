# 01 — Mimari ve kurulum

> 20.12.2026 • Sonradan düzenlenen eşleştirme. [Özgün P01](../docs/prompts/01-project-setup.md) · [Uygulama kaydı](../docs/modules/01-project-setup.md)

> Yeniden geliştirme P-1.7 ve P-1.8 ile başlar. Önceki kayıtlar P15 arşivinden taşındı.

## Amaç

Android uygulamasını ortak tema ve korumalı gezinme ile başlat.

## Bağlam

Temel proje · P00, mimari ve UI sözleşmesi. Firestore kapsamı — Doğrudan kayıt yok. [Ortak kurallar](README.md#ortak-bağlam) geçerlidir.

## Promptlar

### P-1.1 — Tema

```text
Material 3 temasını ve ortak form, düğme ve durum bileşenlerini UI belgesindeki ölçülerle kur.
```

### P-1.2 — Gezinme

```text
GoRouter tablosunu oturum durumuna göre yönlendir. Girişsiz ziyaretçiye özel ekran açma.
```

### P-1.3 — Başlangıç

```text
Başlangıçta bağımlılıkları ProviderScope üzerinden sağla. Bağlantı kurulamazsa tekrar deneme sun.
```

### P-1.4 — Görsel kimlik (uygulama öncesi)

```text
Bordo ve fildişi tema, yerel Libre Baskerville, ortak kapak, form ve açılış işaretini uygula. Firebase, erişim ve veri modelini koru.
```

### P-1.5 — Marka

```text
DP işaretini ve ayrı kapakları yerel olarak kullan. Onaylı üç ekranı esas al. Veri modelini, rotaları ve yetkileri koru.
```

### P-1.6 — Proje klasörü ve doküman düzeni

```text
Onaylanan P15 sürümünü VS Code'da doğrudan açılacak bir kökte hazırla. README'de roller, kurulum, testler ve PDD belgelerini ilişkilendir. İster kontrol listesi oluştur. Özgün prompt arşivini, kaynak kodu ve GitHub'daki ilk bölümün sınırını koru.
```

### P-1.7 — Yeniden geliştirme • Oturum kurtarma

```text
P01 Android iskeletini P15'in bordo teması, DP işareti ve hesap bileşenleriyle yeniden kur. Firebase kimliğini koru. Oturum kaynağı hata verirse özel ekran gösterme. Türkçe hata ekranından tekrar denendiğinde kimlik akışını yeniden başlat. Başlangıçta, beklerken ve hatada sahte veri gösterme.
```

### P-1.8 — Gezinme sınırları

```text
Kayıtlı yolların tamamını oturum kapalı, doğrulama bekliyor ve doğrulanmış durumlarında kontrol et. Sonraki modüller açılana kadar doğrulanmış kullanıcıyı yalnız profil başlangıcına yönlendir.
```

## Kabul Kriterleri

- **AC-1.1** Ana renk #7C4658 olur ve giriş formu iki test boyutunda taşmaz.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).
- **AC-1.2** 17 yol kayıtlıdır ve korumalı bağlantı giriş ekranına döner.
  - Kontrol — events_test.dart (P15 arşivi, P04 sırasında incelenecek), [widget_test.dart](../test/widget_test.dart).
- **AC-1.3** Android uygulaması başlatıldığında giriş veya mevcut oturuma uygun ekran açılır.
  - Kontrol — P15 Android açılış kaydı.

- **AC-1.4** Birincil renk #652E42 olur. Eski AC-1.1 renk şartı bu seçimle geçersizdir. 17 rota korunur.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).

- **AC-1.5** Girişte ve ana sayfada DüğünPlan okunur.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).

- **AC-1.6** Proje kökünde pubspec.yaml bulunur. Kılavuz bağlantıları açılır. Dart dosyaları P15 İmza ile aynıdır. İstemci yapılandırması paylaşım paketine girmez.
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

P-1.4 uygulama kaydı — core/theme/theme.dart, core/widgets/atelier.dart, core/widgets/shared.dart • widget_test.dart • Widget PASS • A32 görsel kontrol bekliyor.

P-1.5 Marka • AC-1.5 • lib/core/widgets/atelier.dart • test/widget_test.dart • Widget PASS • A32 NOT RUN.

P-1.6 • [İsterler](../docs/07-requirements-checklist.md) ve [çalışma günlüğü](../docs/execution-log.md).

P-1.7 ve P-1.8 • [Yeni test sonuçları](../docs/execution-log.md) ve [kaynak eşleştirmeleri](../docs/traceability.md).
