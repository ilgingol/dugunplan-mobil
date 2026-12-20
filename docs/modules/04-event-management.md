# P04 — Düğün Yönetimi

[FR02 ve FR14](../02-functional-requirements.md) · [P04 promptları](../../prompts/04-event-management.md) · [Sonuçlar](../execution-log.md)

## Amaç ve ekranlar

S16 profilinden çift için S03 düğün listesi ve S04 oluşturma veya düzenleme formu, organizatör için S14 atama listesi açılır. Bu aşamada S03 yalnızca listeyi gösterir. Erişim için doğrulanmış oturum ve etkin profil gerekir. Rol talebi yetki vermez.

## Veri ve işlemler

[WeddingEvent](../../lib/features/events/domain/events.dart) modeli events belgesini temsil eder. Başlık ve şehir 1–120 karakterdir. Tarih GG.AA.YYYY biçiminde alınır ve gerçek takvim günüyse YYYY-MM-DD olarak saklanır. Organizatör kimliği isteğe bağlıdır. Boş bırakıldığında atama kaldırılır.

| İşlem | Kim yapabilir? | Denetim |
|---|---|---|
| Oluşturma | Çift | ownerUid oturumdan gelir. Başlangıçta archived false olur. |
| Okuma | Sahip çift ve atanmış aktif organizatör | Sorgu UID ile sınırlandırılır. Diğer roller reddedilir. |
| Düzenleme | Sahip çift | Tarih ve sahip değişemez. Yeni atama users belgesindeki aktif organizatör rolüne bağlıdır. |
| Arşivleme | Sahip çift | Onaydan sonra yalnız arşiv durumu ve güncelleme zamanı değişir. |
| Kalıcı silme | Hiçbir rol | Firestore kuralları reddeder. |

## Bağımlılıklar ve veri akışı

P02 şeması ve P03 oturumuyla çalışır. [Ekran](../../lib/features/events/presentation/event_pages.dart) → [Riverpod modeli](../../lib/features/events/presentation/event_model.dart) → depo arayüzü → [FirebaseEvents](../../lib/features/events/data/firebase_events.dart) → Firestore. Yazma işlemi mevcut güncelleme zamanını transaction içinde kontrol eder. Sonuçlar sunucudan onaylı akışla yenilenir.

Sorgular ownerUid veya organizerUid filtresini, azalan createdAt ve belge kimliğini kullanır. Sayfa başına en fazla 20 kayıt alınır. İki [indeks](../../firestore.indexes.json) P02 yapılandırmasında mevcuttur.

## Doğrulama

[Flutter](../../test/events_test.dart) ve [yerel kural testleri](../../rules-tests/deny.test.mjs) yetki, takvim, arşiv, rol değişimi ve eşzamanlı işlem senaryolarını kapsar. Gerçek cihaz testi salt okunur. Canlı kurallar ve indeksler değiştirilmedi.

101 Flutter testi ve 45 emülatör testi geçti. A32 üzerinde liste ile form açıldı. Son simge ve hizalama düzenlemeleri Flutter önizlemesinde incelendi.
