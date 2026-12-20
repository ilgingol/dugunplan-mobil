# DüğünPlan · PDD Rehberi

Her modülün promptları, kabul kriterleri ve ilgili kaynak dosyaları aşağıdaki tabloda yer alır. Test sonuçları [uygulama günlüğünde](../docs/execution-log.md) kayıtlıdır.

## Ortak bağlam

Her değişiklik için önce gereksinimleri ve kabul kriterlerini yaz. Ardından kodu geliştir, testleri çalıştır ve sonuçları kaydet. Commit öncesinde [izlenebilirlik tablosunu](../docs/traceability.md) güncelle.

[Ana sözleşme](../docs/prompts/00-master-contract.md) · [Çalışma kuralları](../AGENTS.md)

| Aşama | Kaynak | Doğrulama |
|---|---|---|
| [P01 — Mimari ve Kurulum](01-project-setup.md) | [Başlangıç](../lib/main.dart) · [Gezinme](../lib/app/router.dart) | [Sonuçlar](../docs/execution-log.md) |
| [P02 — Firebase ve Veri Modeli](02-database-implementation.md) | [15 koleksiyon](../lib/core/data/collections.dart) · [Dönüşüm](../lib/core/data/record_codec.dart) | [Kabul kriterleri ve testler](../docs/traceability.md) |
| [P03 — Kimlik Doğrulama ve Profil](03-authentication.md) | [Hesap](../lib/features/auth/presentation/account_page.dart) · [Profil](../lib/features/profile/presentation/profile_page.dart) · [users](../firestore.rules) | [Kabul kriterleri ve testler](../docs/traceability.md) |
| [P04 — Düğün Yönetimi](04-event-management.md) | [Liste ve form](../lib/features/events/presentation/event_pages.dart) · [users ve events](../firestore.rules) | [Kabul kriterleri ve testler](../docs/traceability.md) |
