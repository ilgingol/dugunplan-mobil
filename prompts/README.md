# DüğünPlan · PDD rehberi

Önce [çalışma kurallarını](../AGENTS.md) oku. Aşağıdaki bağlantılardan görevi aç. Kabul kriterlerini kontrol etmeden bir sonraki modüle geçme.

| Prompt | Amaç | Planlanan dosya | Koleksiyon | Kriter | Test | Durum |
|---|---|---|---|---|---|---|
| [P-1.1](01-kurulum.md#p-11) | Ortam kontrolü | docs/calisma-kaydi.md | Yok | AC-1.1 | Araç denetimi | Planlandı |
| [P-1.2](01-kurulum.md#p-12) | Android iskeleti | android/app/build.gradle.kts, pubspec.yaml | Yok | AC-1.2 | Paket ve bağımlılık kontrolü | Planlandı |
| [P-1.3](01-kurulum.md#p-13) | Türkçe açılış ekranı | lib/main.dart, lib/app/app.dart | Yok | AC-1.3 | test/widget_test.dart | Planlandı |
| [P-1.4](01-kurulum.md#p-14) | Widget testi | test/widget_test.dart | Yok | AC-1.4 | Dört ekran ayarı | Planlandı |
| [P-1.5](01-kurulum.md#p-15) | Derleme ve doğrulama | docs/calisma-kaydi.md | Yok | AC-1.5 | Analiz, widget ve cihaz | Planlandı |

## Yöntem

Önce [gereksinimleri](../docs/02-functional-requirements.md) ve [veri ilişkilerini](../docs/04-database-design.md) incele. Modülün amacı ve bağlamıyla birlikte bir seferde tek numaralı promptu uygula. Kapsamı değiştirirken önce kriteri ve promptu güncelle. Plan commit’ini GitHub’da doğrula. Ardından uygulama, kod incelemesi, analiz ve testleri tamamla. [Çalışma kaydına](../docs/calisma-kaydi.md) kullanılan promptu, gerçek çıktıyı, açık sorunları ve dayanak commit’i işle.

## Sonraki modüller

P02 yeni Firebase ve veri modeli, P03 hesap, P04 düğün ve organizatör, P05 özet, P06 bütçe, P07 davetliler, P08 masa, P09 görevler, P10 katalog, P11 teklif, P12 rezervasyon, P13 ödeme ve yorum, P14 yönetim, P15 bütünleşik test ve teslim. Her modülün ayrıntılı promptu o modül başlamadan yazılır.
