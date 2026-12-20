# Yeniden geliştirme • PDD

P15 yerel sürümü ve önceki arşivler kaynak olarak kullanılır. Eski sürümden taşınan yorumlar önceki kimlikleri gösterebilir. Buradaki çalışmaların Git geçmişi yeniden geliştirmeyle başlar.

## Ortak bağlam

Önce gereksinim ve kabul kriteri, ardından uygulama, test, sonuç kaydı ve commit. [Ana sözleşme](../docs/prompts/00-master-contract.md) ve [çalışma kuralları](../AGENTS.md) geçerlidir. Sonraki modüle geçirilmeden önce ilgili özgün prompt ve önceki eşleştirmeler yedekten alınır.

| Aşama | Kaynak | Doğrulama |
|---|---|---|
| [P01](01-project-setup.md) | [Başlangıç](../lib/main.dart) · [Gezinme](../lib/app/router.dart) | [Sonuçlar](../docs/execution-log.md) |
| [P02](02-database-implementation.md) | [15 koleksiyon](../lib/core/data/collections.dart) · [Dönüşüm](../lib/core/data/record_codec.dart) | [Kabul kriterleri ve testler](../docs/traceability.md) |
