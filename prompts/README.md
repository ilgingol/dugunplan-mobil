# DüğünPlan · PDD Rehberi

Her modülün promptları, kabul kriterleri ve ilgili kaynak dosyaları aşağıdaki tabloda yer alır. Test sonuçları [uygulama günlüğünde](../docs/execution-log.md) kayıtlıdır.

## Ortak bağlam

Her değişiklik için önce gereksinimleri ve kabul kriterlerini yaz. Ardından kodu geliştir, testleri çalıştır ve sonuçları kaydet. Commit öncesinde [izlenebilirlik tablosunu](../docs/traceability.md) güncelle.

[Ana sözleşme](../docs/prompts/00-master-contract.md) · [Çalışma kuralları](../AGENTS.md)

## Modüller ve doğrulama

Aşağıdaki sayılar her aşamanın sonundaki toplam test sayılarıdır. Satırlar toplanmaz. [Ayrıntılı izlenebilirlik](../docs/traceability.md) her kabul kriterini ilgili dosya ve kontrolle eşleştirir.

| Modül | Başlıca kaynaklar | Firestore | Kabul kriterleri | Testler | Kaydedilen sonuç |
|---|---|---|---|---|---|
| [01 — Mimari ve Kurulum](01-project-setup.md) | [main.dart](../lib/main.dart) · [router.dart](../lib/app/router.dart) · [theme.dart](../lib/core/theme/theme.dart) | Doğrudan erişim yok | [AC-1.1–1.8](01-project-setup.md#kabul-kriterleri) | [widget_test.dart](../test/widget_test.dart) | 10 Flutter |
| [02 — Firebase ve Veri Modeli](02-database-implementation.md) | [record_codec.dart](../lib/core/data/record_codec.dart) · [firestore_records.dart](../lib/core/data/firestore_records.dart) | [15 koleksiyon](../docs/04-database-design.md) | [AC-2.1–2.5](02-database-implementation.md#kabul-kriterleri) | [records_test.dart](../test/records_test.dart) · [firestore_fields_test.dart](../test/firestore_fields_test.dart) · [deny.test.mjs](../rules-tests/deny.test.mjs) | 76 Flutter, 32 emülatör |
| [03 — Kimlik Doğrulama ve Profil](03-authentication.md) | [session.dart](../lib/app/session.dart) · [profile_page.dart](../lib/features/profile/presentation/profile_page.dart) | `users` | [AC-3.1–3.8](03-authentication.md#kabul-kriterleri) | [auth_test.dart](../test/auth_test.dart) · [session_streams_test.dart](../test/session_streams_test.dart) · [widget_test.dart](../test/widget_test.dart) · [deny.test.mjs](../rules-tests/deny.test.mjs) | 90 Flutter, 40 emülatör |
| [04 — Düğün Yönetimi](04-event-management.md) | [event_pages.dart](../lib/features/events/presentation/event_pages.dart) · [firebase_events.dart](../lib/features/events/data/firebase_events.dart) | `users`, `events` | [AC-4.1–4.6](04-event-management.md#kabul-kriterleri) | [events_test.dart](../test/events_test.dart) · [deny.test.mjs](../rules-tests/deny.test.mjs) | 101 Flutter, 45 emülatör |

## Kayıtların kapsamı

[Özgün aşama metinleri](../docs/prompts/) ile bu klasördeki çalışma belgeleri ayrı tutulur. P01–P04 için teknik açıklamalar, senaryolar ve bağlantılar sonradan gözden geçirildi. Hangi alt promptların uygulamadan önce yazıldığı [günlükte](../docs/execution-log.md) belirtilir.

## Yeni değişiklikler

1. İlgili modülde tek bir sorumluluk için sıradaki P-x.y numarasını ve ölçülebilir AC-x.y kriterini yaz. Gereksinim değiştiyse ilgili tasarım veya iş kuralı belgesini güncelle.
2. Promptu koddan önce ayrı bir Git kaydına al ve GitHub’a gönder. Geçmiş numaraları koru.
3. Kodu ve testini geliştir. `flutter analyze` ve `flutter test` çalıştır. Değişikliğe göre emülatör ve cihaz kontrollerini ekle.
4. Başarıları, hataları ve çalıştırılmayan kontrolleri ayrı ayrı kaydet. Kaynak ve test bağlantılarını güncelle. Uygulamayı ve sonuçları birlikte gönder.
