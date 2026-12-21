# DüğünPlan · PDD rehberi

Önce [çalışma kurallarını](../AGENTS.md) oku. Aşağıdaki bağlantılardan görevi aç. Kabul kriterlerini kontrol etmeden bir sonraki modüle geçme.

| Prompt | Amaç | Dosya | Koleksiyon | Kriter | Test | Durum |
|---|---|---|---|---|---|---|
| [P-1.1](01-kurulum.md#p-11) | Ortam kontrolü | [docs/calisma-kaydi.md](../docs/calisma-kaydi.md) | Yok | AC-1.1 | Araç denetimi | Kontrol edildi |
| [P-1.2](01-kurulum.md#p-12) | Android iskeleti | [android/app/build.gradle.kts](../android/app/build.gradle.kts), [pubspec.yaml](../pubspec.yaml) | Yok | AC-1.2 | Paket ve bağımlılık kontrolü | Doğrulandı |
| [P-1.3](01-kurulum.md#p-13) | Türkçe açılış ekranı | [lib/main.dart](../lib/main.dart), [lib/app/app.dart](../lib/app/app.dart) | Yok | AC-1.3 | [test/widget_test.dart](../test/widget_test.dart) | Önizlendi |
| [P-1.4](01-kurulum.md#p-14) | Widget testi | [test/widget_test.dart](../test/widget_test.dart) | Yok | AC-1.4 | Dört ekran ayarı | 4/4 geçti |
| [P-1.5](01-kurulum.md#p-15) | Derleme ve doğrulama | [docs/calisma-kaydi.md](../docs/calisma-kaydi.md) | Yok | AC-1.5 | Analiz, widget ve cihaz | APK doğrulandı. A32 çevrimdışı açılış testi geçti (manuel) |
| [P-1.6](01-kurulum.md#p-16) | Kıyı çizimi ve tipografi | [lib/app/coast.dart](../lib/app/coast.dart) | Yok | AC-1.6 | [Önizleme](../docs/ekranlar/P01.png) | Dört görünüm incelendi |
| [P-1.7](01-kurulum.md#p-17) | Çizim geometrisi | [Çizici](../lib/app/coast.dart) ve [yerleşim](../lib/app/app.dart) | Yok | AC-1.7 | [Referans](../test/goldens/coast.png) | İki projede eşleşti |
| [P-1.8](01-kurulum.md#p-18) | Android simgesi ve ilk kare | [Simge](../android/app/src/main/res/drawable/dugunplan.xml) ve [zemin](../android/app/src/main/res/drawable/launch_background.xml) | Yok | AC-1.8 | [Kaynak testi](../test/visual_test.dart) | Geçti |
| [P-1.9](01-kurulum.md#p-19) | Erişilebilirlik ve görünüm | [Ekran](../lib/app/app.dart) | Yok | AC-1.9 | [Görsel testler](../test/visual_test.dart) | Geçti |
| [P-1.10](01-kurulum.md#p-110) | Cihaz ve ikinci uygulama | [Giriş noktası](../lib/main.dart) | Yok | AC-1.10 | [Kayıt](../docs/calisma-kaydi.md#yeniden-uretim) | A32 manuel çevrimdışı açılış testi geçti. İkinci projede ilk 12 test geçti |
| [P-1.10.1](01-kurulum.md#ag-kontrolu) | Yerel bağlantı denetimi | [Giriş noktası](../lib/main.dart) | Yok | AC-1.10.1 | [Ağ testi](../test/offline_test.dart) | Geçti |
| [P-1.11](01-kurulum.md#p-111) | Ekran sınırları | [Açılış](../lib/app/app.dart) | Yok | AC-1.11 | [Yerleşim](../test/visual_test.dart) | 5/5 geçti |
| [P-1.12](01-kurulum.md#p-112) | Simge karşılaştırması | [Simge](../android/app/src/main/res/drawable/dugunplan.xml) | Yok | AC-1.12 | [Simge](../test/launcher_test.dart) | Referans eşleşti, renk farkı yakalandı |
| [P-1.13](01-kurulum.md#p-113) | Temiz kurulum | [Akış](../docs/02-functional-requirements.md), [veri](../docs/04-database-design.md) | Yok | AC-1.13 | [Kayıt](../docs/calisma-kaydi.md) | Analiz temiz, 18/18, APK başarılı |
| [P-1.14](01-kurulum.md#p-114) | Kör yeniden üretim | Geçici kopya | Yok | AC-1.14 | [Sonuç](../docs/calisma-kaydi.md#p-114-sonuc) | Asıl 18/18 geçti, referanslar birebir |

## Yöntem

Önce [gereksinimleri](../docs/02-functional-requirements.md) ve [veri ilişkilerini](../docs/04-database-design.md) incele. Modülün amacı ve bağlamıyla birlikte bir seferde tek numaralı promptu uygula. Kapsamı değiştirirken önce kriteri ve promptu güncelle. Planı yerelde ayrı kaydet. GitHub gönderimi inceleme ve açık kullanıcı onayından sonra yapılır. Ardından uygulama, kod incelemesi, analiz ve testleri tamamla. [Çalışma kaydına](../docs/calisma-kaydi.md) kullanılan promptu, gerçek çıktıyı, açık sorunları ve dayanak commit’i işle.

## Sonraki modüller

P02 yeni Firebase ve veri modeli, P03 hesap, P04 düğün ve organizatör, P05 özet, P06 bütçe, P07 davetliler, P08 masa, P09 görevler, P10 katalog, P11 teklif, P12 rezervasyon, P13 ödeme ve yorum, P14 yönetim, P15 bütünleşik test ve teslim. Her modülün ayrıntılı promptu o modül başlamadan yazılır.

[Android bildirimi](../android/app/src/main/AndroidManifest.xml) · [Bağımlılık kilidi](../pubspec.lock)
