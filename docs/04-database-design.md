# 04 — Firestore veri modeli

Planlanan 16 üst düzey koleksiyon aşağıdadır. Belge kimlikleri ve dış anahtarlar metin, tutarlar tam sayı kuruş (1 ile 10.000.000.000 arası), tarihler yerel takvim günü (YYYY-MM-DD, Türkiye), işlem zamanları sunucu Timestamp değeridir. Soru işareti isteğe bağlı alanı gösterir. Kimlikler ve durumlar istemciden geldiğinde kurallar tarafından doğrulanır.

| Koleksiyon | Kimlik ve temel alanlar | İlişki ve kullanım |
|---|---|---|
| users | uid, displayName, role, requestedRole?, active (bool) | Auth uid ile bire bir. S04, S22 |
| events | id, ownerUid, organizerUid?, organizerName?, organizerCode?, title, dateKey, city, archived (bool) | İki kullanıcı ilişkisi. Organizatör alanları üçü birlikte bulunur veya bulunmaz. S05, S06, S07, S21 |
| organizer_codes | code (belge kimliği), uid, displayName | Organizatörün çifte paylaştığı 8 karakterlik kod. Kimlik 23456789ABCDEFGHJKMNPQRSTUVWXYZ alfabesindendir; ekranda 7K3Q-9XMP biçiminde gösterilir. S06, S21 |
| budgets | eventId, targetKurus | Her düğüne en fazla bir hedef. S07, S08 |
| expenses | id, eventId, category, amountKurus, note? | Düğünün birden çok gideri. S07, S08, S09 |
| guests | id, eventId, name, phone?, side?, tableId? | Kişi bir düğüne ve en fazla bir masaya bağlıdır. S07, S10–S12 |
| rsvps | guestId, eventId, status | Kişi başına tek yanıt. Yanıt yoksa bekliyor. S07, S10 |
| tables | id, eventId, label, capacity (int), guestIds (metin listesi) | Düğün içindeki benzersiz koltuk atamaları. S07, S12 |
| tasks | id, eventId, title, dueDate?, done (bool) | Düğün başına görev listesi. S07, S13 |
| vendors | uid, businessName, city, active (bool) | Tedarikçi hesabına bağlı işletme. S15, S16 |
| venues | id, vendorUid, name, city, capacity (int), priceKurus?, active (bool) | İşletmenin mekânları. S14–S16 |
| vendor_services | id, vendorUid, name, category, city, priceKurus?, active (bool) | İşletmenin verdiği hizmetler. S14–S16 |
| quotes | id, eventId, vendorUid, itemType, itemId, status, priceKurus? | Bir mekân veya hizmet için istek. S17 |
| bookings | slotId, quoteId, eventId, vendorUid, dateKey, status, priceKurus | Tekliften alınan sabit bedel ve gün. S18 |
| payments | id, bookingId, eventId, amountKurus, paidOn | Rezervasyona bağlı manuel ödeme. S19 |
| reviews | bookingId, vendorUid, eventId, rating (int), text, visible (bool) | Rezervasyon başına tek yorum. S20, S22 |

## Bütünlük kontrolleri

- S15 için venues ve vendor_services belgelerinde priceKurus isteğe bağlıdır. Varsa pozitif tam sayı kuruştur. Yoksa fiyat teklif yoluyla belirlenir. Rezervasyonda kabul edilen teklif bedeli esas alınır.

- Kullanıcılar kendi rollerini belirleyemez. Bir organizatör yalnız etkinse ve rolü uygunsa, kendi güncel koduyla atanır. Yeni kod alınınca eski kod silinir; önceki atamalar kalır. [P-4.3](../prompts/04-dugun.md#p-43) Düğün sahibi ve gün değişmez. Arşivde planlama yazmaları kapanır.
- Gider pozitif olmalı. Bütçe özeti yalnız giderleri toplar. Ödeme kaydını ikinci kez gider sayma.
- Misafir, yanıt ve masa aynı etkinliğe ait olmalı. Masa değişirken iki masa ve misafir bağlantısını tek işlemde değiştir. Yanıt olumsuza dönerse koltuğu aynı işlemde boşalt. Kapasiteyi ve karşılıklı bağlantıları kurallarda da kontrol et.
- Teklifin hedefi yalnız venues veya vendor_services olabilir. İlanın sahibi vendorUid ile eşleşir. Talep → fiyat verildi → kabul veya ret. Kabul ile rezervasyon birlikte kaydedilir. slotId, ilan türü, sabit biçimli ilan kimliği ve günden oluşur. Aynı gün için ikinci kayıt reddedilir. İptal edilen gün kilitli kalır.
- Rezervasyon tamamlanmadan yorum alınmaz. Yıldız 1–5 aralığındadır. Geçersiz ilişkileri ve beklenmeyen alanları reddet.
- Kimlik: belge kimlikleri ve dış anahtarlar 1–128 karakterdir, / içermez, . veya .. olamaz, __ ile başlayıp __ ile bitemez. venues ve vendor_services kimlikleri ile quotes.itemId yalnız harf ve rakamdır ([A-Za-z0-9]+). Sabit biçimli ilan kimliği budur; slotId = itemType_itemId_dateKey tek biçimde ayrılır ve tarih kısmı dateKey alanına eşittir. [P-2.16, P-2.17](../prompts/02-firebase-veri.md#p-216)
- Metin: baştaki ve sondaki boşluk kırpılır, uzunluk kırpılmış metinde ölçülür ve metin kırpılmış kaydedilir. users kuralı displayName alanının kırpılmış olmasını ister. Dart tarafında uzunluk String.length ile ölçülür.
- İsteğe bağlı alan Map'te yoksa veya null ise yok sayılır, boşsa yazılmaz. expenses.note varsa 1–200 karakterdir. Telefonda boşluk, sekme ve satır sonu dahil bütün boşluk karakterleri silinir, ardından isteğe bağlı + ile 10–15 rakam kalır.
- guests.side varsa bride (gelin tarafı), groom (damat tarafı) veya both (ortak) değeridir. [P-7.1](../prompts/07-davetliler.md#p-71)
- Koltuk yalnız "Geliyor" (attending) yanıtlı davetliye aittir; yanıt başka bir değere dönerse veya davetli silinirse koltuk aynı işlemde boşalır. Masaya ekleme ve çıkarma guestIds üzerinde arrayUnion ve arrayRemove ile yazılır; bir yazmada en çok 5 kişi eklenir veya 1 kişi çıkarılır. Masa silinirken oturanların tableId alanı aynı işlemde kaldırılır; silinmiş masaya işaret eden tableId masasız sayılır. tables.label düğünde tekrar etmez (istemci denetimi). [P-8.3](../prompts/08-masa-duzeni.md#p-83)
- Bekleyen yazma varken S12 özet kartı ve S07 Masa düzeni kartı son onaylı hesabı gösterir; bekleyen yazma toplamlara katılmaz. Değer yalnız masa, davetli ve yanıt akışları birer görüntü verdikten sonra ve bekleyen öğe yokken saklanır. Sayfa bekleyen yazma sürerken açıldıysa saklanan değer yoktur ve bekleyen kayıtlar dışarıda bırakılarak hesaplanır; bekleyen yazma sürerken gelen başka kullanıcının değişikliği onaydan sonra görünür; oturansız masanın bağlantısız silinmesi özeti hemen değiştirir. [P-8.12](../prompts/08-masa-duzeni.md#p-812)
- Teklifte priceKurus priced ve accepted durumunda zorunlu, requested, rejected ve declined durumunda isteğe bağlıdır.

## Sorgu ve test planı

Sahip ve organizatör listelerini ayrı sorgula. Görevleri eventId ile sınırla. İlanlarda aktiflik, şehir ve kategori filtrelerini kullan. Gereken indeksleri gerçek sorgulara göre sürümle. İki paralel istekle son koltuk ve aynı gün rezervasyonu dene. İşlemlerden biri reddedildiğinde yarım kayıt kalmadığını kontrol et.
