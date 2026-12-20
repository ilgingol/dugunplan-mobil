# 02 — Firebase ve Veri Modeli

Bu modül 15 Firestore koleksiyonunun veri modellerini, kayıt doğrulamasını ve yerel erişim testlerini kapsar.

[Modül promptu](../docs/prompts/02-database-implementation.md) · [Uygulama kaydı](../docs/modules/02-database-implementation.md)

> Teknik gereksinimler, iş kuralları ve senaryo tablosu mevcut uygulama incelenerek sonradan belgelendi. [Kaynak ve aşama kayıtları](../docs/execution-log.md)

## Amaç

15 koleksiyonun veri bütünlüğünü koru.

## Bağlam

Firebase ve 15 model · P01 ve veri sözlüğü. Firestore kapsamı — 15 koleksiyonun tamamı. [Ortak kurallar](README.md#ortak-bağlam) geçerlidir.

## Teknik Gereksinimler

Belge kimliğini yoldan al. 15 koleksiyonda alan listesini, türleri ve değer aralıklarını doğrula. Zaman damgalarını UTC, parasal değerleri tam sayı kuruş olarak işle.

## İş Kuralları

Oluşturma zamanını güncellemede koru. Bekleyen yerel yazmayı başarı sayma. P02 yerel kuralları tüm istemci işlemlerini reddeder. P03 ve P04 yalnızca tanımlı izinleri ekler.

## Promptlar

<a id="p-2-1"></a>

### P-2.1 — Dönüşüm

```text
Her koleksiyon için değişmez modeli ve DTO alan listesini eşleştir. Kimliği belge yolundan oku.
```

<a id="p-2-2"></a>

### P-2.2 — Doğrulama

```text
Eksik, fazla veya yanlış türdeki alanları reddet. Tarihleri UTC, para tutarlarını tam sayı kuruş olarak işle.
```

<a id="p-2-3"></a>

### P-2.3 — Firestore

```text
Ortak dönüşüm katmanında sunucu zamanlarını ve yalnız değişen alanları yaz. Emülatör bağlantısını yapılandırma ile seç.
```

<a id="p-2-4"></a>

### P-2.4 — Belge kimlikleri

```text
15 dönüştürücüde boş, yalnız boşluk içeren veya / barındıran belge kimliklerini reddet. Geçerli kimliği değiştirme.
```

<a id="p-2-5"></a>

### P-2.5 — Yerel erişim sınırları

```text
Yalnız demo-dugunplan emülatöründe anonim ve doğrulanmış kullanıcıyla 15 koleksiyonda ve bilinmeyen bir yolda tekil okuma, listeleme, oluşturma, güncelleme ve silmenin reddedildiğini denetle.
```

## Kabul Kriterleri

- **AC-2.1** 15 modelin geçerli örnekleri kodlama ve çözme turunda aynı değerleri verir.
  - Kontrol — [records_test.dart](../test/records_test.dart).
- **AC-2.2** Hatalı şema ve geçersiz takvim günleri kabul edilmez.
  - Kontrol — [firestore_fields_test.dart](../test/firestore_fields_test.dart), [records_test.dart](../test/records_test.dart).
- **AC-2.3** Güncellemede createdAt korunur, updatedAt sunucu zamanı olur.
  - Kontrol — [firestore_fields_test.dart](../test/firestore_fields_test.dart).

- **AC-2.4** Her model üç geçersiz kimlik türünde FormatException verir. [Test](../test/records_test.dart)
- **AC-2.5** 32 erişim senaryosunda beş işlem de reddedilir. [Test](../rules-tests/deny.test.mjs)

P02’nin erişim testi o aşamadaki kapalı kurallara aittir. P03 ve P04 kendi profil ve düğün işlemleri için sınırlı izinler ekler.

## Kapsam Dışı

Üretim projesini değiştirme, yönetici anahtarı kullanma.

## Çıktılar

- [`lib/app/bootstrap.dart`](../lib/app/bootstrap.dart)
- [`lib/core/data/collections.dart`](../lib/core/data/collections.dart)
- [`lib/core/data/firestore_records.dart`](../lib/core/data/firestore_records.dart)
- [`lib/core/data/record_codec.dart`](../lib/core/data/record_codec.dart)
- [`lib/features/auth/data/users_dto.dart`](../lib/features/auth/data/users_dto.dart)
- [`lib/features/bookings/data/bookings_dto.dart`](../lib/features/bookings/data/bookings_dto.dart)
- [`lib/features/budget/data/budgets_dto.dart`](../lib/features/budget/data/budgets_dto.dart)
- [`lib/features/budget/data/expenses_dto.dart`](../lib/features/budget/data/expenses_dto.dart)
- [`lib/features/events/data/events_dto.dart`](../lib/features/events/data/events_dto.dart)
- [`lib/features/guests/data/guests_dto.dart`](../lib/features/guests/data/guests_dto.dart)
- [`lib/features/guests/data/rsvps_dto.dart`](../lib/features/guests/data/rsvps_dto.dart)
- [`lib/features/payments/data/payments_dto.dart`](../lib/features/payments/data/payments_dto.dart)
- [`lib/features/quotes/data/quotes_dto.dart`](../lib/features/quotes/data/quotes_dto.dart)
- [`lib/features/reviews/data/reviews_dto.dart`](../lib/features/reviews/data/reviews_dto.dart)
- [`lib/features/tables/data/tables_dto.dart`](../lib/features/tables/data/tables_dto.dart)
- [`lib/features/tasks/data/tasks_dto.dart`](../lib/features/tasks/data/tasks_dto.dart)
- [`lib/features/vendors/data/vendor_services_dto.dart`](../lib/features/vendors/data/vendor_services_dto.dart)
- [`lib/features/vendors/data/vendors_dto.dart`](../lib/features/vendors/data/vendors_dto.dart)
- [`lib/features/vendors/data/venues_dto.dart`](../lib/features/vendors/data/venues_dto.dart)

Doğrulama araçları — [records_test.dart](../test/records_test.dart), [firestore_fields_test.dart](../test/firestore_fields_test.dart), [deny.test.mjs](../rules-tests/deny.test.mjs).

[Kurallar](../firestore.rules) · [İndeksler](../firestore.indexes.json) · [15 koleksiyon](../docs/04-database-design.md)

## Test Senaryoları ve Sonuçları

P02’de 76 Flutter ve 32 emülatör testi geçti. A32 açılış komutu zaman aşımına uğradı, profil başlangıcı sonrasında görüntülendi. [Uygulama günlüğü](../docs/execution-log.md)

| Kriter | Senaryo ve beklenen davranış | Sonuç |
|---|---|---|
| AC-2.1 | Her koleksiyonun geçerli örneğini çöz ve kodla. Alanlar korunmalı. | Geçti |
| AC-2.2 | Eksik, fazla veya yanlış türde alan ve geçersiz tarih gönder. Reddedilmeli. | Geçti |
| AC-2.3 | Güncelleme alanlarını incele. createdAt yazılmamalı, updatedAt sunucudan gelmeli. | Geçti |
| AC-2.4 | Boş, yalnız boşluk veya eğik çizgi içeren kimlikle çözümleme hata vermeli. | Geçti |
| AC-2.5 | Anonim ve doğrulanmış istemciyle yetkisiz yollarda beş işlemin de reddini denetle. | Geçti |
