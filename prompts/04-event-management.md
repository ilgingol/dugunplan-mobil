# 04 — Düğün Yönetimi

[Modül promptu](../docs/prompts/04-event-management.md) · [Uygulama kaydı](../docs/modules/04-event-management.md)

## Amaç

Çiftin düğününü yönetmesini ve organizatörün atamalarını görmesini sağla.

## Bağlam

FR02 FR14 S04 S14 · P02, P03. Firestore kapsamı — users, events. [Ortak kurallar](README.md#ortak-bağlam) geçerlidir.

## Promptlar

### P-4.1 — Form

```text
Başlık ve şehir iste. GG.AA.YYYY girişini gerçek takvim gününe doğrula ve dateKey üret.
```

### P-4.2 — Kayıt

```text
Sahibi oturumdan al. Düzenlemede tarihi sabitle. Arşivleme öncesi onay iste.
```

### P-4.3 — Atamalar

```text
Sadece aktif organizatör UID kabul et. Organizatör listesini atandığı düğünlerle sınırla.
```

### P-4.4 — Ekran ve oturum sınırları

```text
Profilde etkin role göre Düğünlerim veya Atanan düğünler bağlantısı göster. Mevcut kapak ve tipografiyi kullan. Listeyi 20 kayıtla sınırla, yeni kayıtta ilk sayfaya dön. Oturum kapandığında dinleyicileri bırak. Doğrudan açılan sayfada geri dönüş çalışsın. Klavye ve büyütülmüş yazıyla formu test et.
```

### P-4.5 — Eşzamanlı değişiklik

```text
Düzenleme başladığından beri kayıt değişmişse eski formun yeni veriyi ezmesini engelle. Çift dokunmada ikinci yazmayı başlatma. Yetki kaybında liste ve formu kapat.
```

### P-4.6 — A32 form incelemesi

```text
Başlık, şehir ve organizatör kimliğini farklı simgelerle ayırt et. Tarih biçimini odaklanmadan önce göster. Liste ve formun üst boşluğunu kısalt. Hesap ekranlarının varsayılan görünümünü koru.
```

## Kabul Kriterleri

- **AC-4.1** Geçersiz gün reddedilir, geçerli artık yıl günü kaydedilebilir.
  - Kontrol — [events_test.dart](../test/events_test.dart).
- **AC-4.2** Çift kendi kaydını oluşturup düzenleyebilir, arşivleme onay ister.
  - Kontrol — [events_test.dart](../test/events_test.dart), “P04 sahibi oluşturur, değiştirir, arşivler ve arşiv kilitlenir”.
- **AC-4.3** Atanmamış organizatör okuyamaz, atanmış kişi etkinliği düzenleyemez.
  - Kontrol — [events_test.dart](../test/events_test.dart), “P04 yabancı çift, anonim, yanlış rol, pasif ve doğrulanmamış kullanıcı”, “P04 yalnız aktif organizatör atanır, yalnız okur, atama kaldırılabilir”.

- **AC-4.4** Tanımsız rota kimliği reddedilir. 360×800 ve 412×915 ekranlarda form kaydırılır. 21 kayıtlık sorgu reddedilir.
- **AC-4.5** İşlem sürerken ikinci kayıt engellenir. Değişen kayıt için uyarı gösterilir. Rol kaybında özel içerik görünmez.

- **AC-4.6** Başlık, şehir, tarih ve kimlik simgeleri farklıdır. Tarih biçimi alan boşken görülebilir.

## Kapsam Dışı

Kalıcı silme ve organizatörün düğün düzenlemesi yok.

## Çıktılar

- [Yönlendirme](../lib/app/router.dart) · [Profil](../lib/features/profile/presentation/profile_page.dart)
- [`lib/features/events/data/events_dto.dart`](../lib/features/events/data/events_dto.dart)
- [`lib/features/events/data/firebase_events.dart`](../lib/features/events/data/firebase_events.dart)
- [`lib/features/events/domain/events.dart`](../lib/features/events/domain/events.dart)
- [`lib/features/events/presentation/event_model.dart`](../lib/features/events/presentation/event_model.dart)
- [`lib/features/events/presentation/event_pages.dart`](../lib/features/events/presentation/event_pages.dart)

Doğrulama araçları — [events_test.dart](../test/events_test.dart), [deny.test.mjs](../rules-tests/deny.test.mjs).
