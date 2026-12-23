# 01 — Proje kapsamı

Düğün tarihi, tahmini harcama ve katılımcı sayısı farklı yerlerde tutulduğunda çiftin planı güncel tutması zorlaşır. DüğünPlan bu bilgileri düğün bazında birleştirir. Her düğünün tek bir sahibi ve en fazla bir atanmış organizatörü vardır.

## Örnek kullanıcı yolculuğu

Çift bir düğün oluşturur. Davetlileri ekler, katılacak kişileri kapasiteyi aşmadan masalara yerleştirir. Bir fotoğrafçıdan teklif ister. Kabul edilen teklif rezervasyona dönüşür. Çift ödemeyi kaydeder ve hizmet tamamlandığında yorum yapabilir. Tedarikçi davetlilerin telefonlarını göremez.

## Teslim kontrolü

| Ders beklentisi | Plan | Tamamlanma kanıtı |
|---|---|---|
| Flutter ve Android | P01, P15 | Analiz, test, APK ve cihazda açılış |
| En az 15 farklı ekran | [22 hedef ekran](02-functional-requirements.md) | Her ekran için erişim yolu ve kullanıcı işlemi |
| En az 15 ilişkili koleksiyon | [16 koleksiyon](04-database-design.md) | Model testleri, ilişkiler ve gerçek sorgular |
| Çevrimiçi CRUD | Görev oluştur, listele, düzenle ve sil | İkinci oturumda güncel liste ve yetkisiz ret |
| Kimlik ve çoklu rol | [Dört rol](06-authentication-authorization.md) | Oturum testleri ve Firestore izin/ret testleri |
| PDD | [Prompt dizini](../prompts/README.md) | Her görev için plan kaydı, kod değişikliği ve test sonucu |

Bu tablo teslim hedefidir. [Çalışma kaydı](calisma-kaydi.md) gerçekleşen kontrolleri gösterir. Dersin konu ve depo bağlantısı bildirimini ayrıca doğrulamak gerekir.

## Sınırlar

Gerçek para tahsilatı, kart verisi, SMS gönderimi ve sohbet kapsam dışındadır. Önceki uygulamanın kullanıcı verileri aktarılmaz.
