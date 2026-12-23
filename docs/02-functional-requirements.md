# 02 — İşlevler ve ekran akışları

Her satır bir tam sayfayı tanımlar. Açılış görseli, açılır pencereler ve aynı formun düzenleme hali ayrıca sayılmaz.

| Kimlik | Modül ve ekran | Giriş ve beklenen davranış |
|---|---|---|
| S01 | P03 Giriş | E-posta ve şifreyle oturum aç. Şifre yenileme isteğini buradan başlat. |
| S02 | P03 Kayıt | Girişten aç. Adı ve rol talebini al. Doğrulama ekranına geç. |
| S03 | P03 E-posta doğrulama | Bağlantıyı tekrar gönder veya kimliği yenile. Doğrulanmadan korumalı sayfaya geçme. |
| S04 | P03 Profil | Adı güncelle, rol durumunu gör veya çıkış yap. |
| S05 | P04 Düğünlerim | Çift kendi düğününü seçer. En yakın düğün büyük kartta kalan günle görünür, arşivlenenler kapalı bölümde durur. İlk kayıtta oluşturma eylemi görünür. |
| S06 | P04 Düğün formu | Başlık, gün ve şehir zorunlu. Oluşturma sonrası tarihi sabitle. Düzenleme hâlinde organizatörü kısa kodla ekle veya kaldır, düğünü arşivle. |
| S07 | P05 Plan özeti | Seçili düğünün gün sayısını, sıradaki işini, bütçesini, katılımını ve masa düzenini göster. Her bölüm kendi ekranını açar; ekranı henüz yapılmamış bölüm "Yakında" etiketiyle durur. Çift düğün ayarlarını buradaki dişli simgesinden açar. |
| S08 | P06 Bütçe | Hedef ve kategori dağılımını göster. Aşımı açıkça belirt. |
| S09 | P06 Gider formu | Kategori ve pozitif tutar al. Kaydetme sonrası S08 yenilenir. |
| S10 | P07 Davetliler | Ad ara, katılıma göre filtrele, yanıtı güncelle. |
| S11 | P07 Davetli formu | Ad zorunlu. Telefon isteğe bağlı. Bir kişi bir kayıt. |
| S12 | P08 Masa düzeni | Katılacak kişiyi boş bir yere ata. Dolu masayı seçtirme. |
| S13 | P09 Görevler | Tarihe göre listele, tamamla, düzenle veya onayla sil. |
| S14 | P10 Keşfet | Şehir ve kategoriyle aktif mekân ve hizmetleri filtrele. |
| S15 | P10 İlan detayı | Tedarikçiyi ve varsa ilan fiyatını göster. Fiyat yoksa “Fiyat için teklif iste” yaz, sıfır gösterme. Çift seçili düğün için her iki durumda da teklif isteyebilir. |
| S16 | P10 Tedarikçi paneli | Kendi ilanlarını ve gelen talepleri yönet. |
| S17 | P11 Teklifler | Tedarikçi fiyat verir veya reddeder. Çift yanıtı değerlendirir. |
| S18 | P12 Rezervasyonlar | Kabulden oluşan kaydı aç. Çift iptal eder, tedarikçi tamamlar. |
| S19 | P13 Ödemeler | Rezervasyona ödenen tutarı kaydet ve kalanı göster. |
| S20 | P13 Yorum | Tamamlanan rezervasyona bir kez 1–5 yıldız ve metin gir. |
| S21 | P04 Organizatör paneli | Yalnız atanan düğünleri aç. Organizatör kodunu kopyala, paylaş veya yenile. Yetkili planlama işlemlerine geç. |
| S22 | P14 Yönetim | Kullanıcı rol taleplerini incele, hesap etkinliğini ve yorum görünürlüğünü yönet. |

## Geçişler

Oturumsuz kullanıcı S01 veya S02’ye gider. Doğrulanmamış hesap S03’e yönlenir. Etkin hesap için çift S05, organizatör S21, tedarikçi S16 ve yönetici S22 ile başlar. S16 ve S22 yapılana kadar tedarikçi ve yönetici S04 ile başlar. S04 yalnız e-posta adresi doğrulanmış, etkin hesaplara açıktır. Doğrulanmamış kullanıcı yalnız S03 ve çıkış işlemlerine erişir. Hesabın etkin olmadığı biliniyorsa bu kısıt önceliklidir ve yalnız durum açıklaması ile çıkış görünür.

S05 veya S21 → S07 → S08, S10, S12, S13. Çift S07'den S06 düğün ayarlarına geçer; organizatör ve arşivli düğün S07'yi yalnız görüntüler. Çift için S14 → S15 → S17 → S18 → S19 veya S20. Organizatör teklif, rezervasyon ve ödeme durumlarını yalnız okuyabilir. Erişim değişirse seçili düğünü ve görünür özel verileri temizle.

## Kabul örnekleri

- İki farklı düğün sahibi aynı oturumda birbirinin görevlerini göremez. Başka bir düğünün kimliğiyle açılan bağlantı da reddedilir.
- 10 kişilik masada 9 kişi varsa iki eşzamanlı atamadan en fazla biri başarılı olur.
- Boş bütçe hedefinde oran hesaplanmaz. İnternet yokken başarısız kayıt toplamı artırmaz.
