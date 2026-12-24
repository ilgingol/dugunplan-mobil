# 06 — Kimlik ve yetkilendirme

Firebase Authentication e-posta ve şifre oturumunu yönetir. Firestore’a şifre kaydedilmez. Başlangıçta kimlik okunana kadar özel içerik gösterilmez. Profil yoksa kişi yalnız kendi uid değeriyle varsayılan çift profili oluşturabilir. Talep edilen rol yetki sağlamaz. Yönetici yetkisi uygulama içinden verilemez.

## Profil erişimi

S04 profil okuma ve ad güncelleme için doğrulanmış ve etkin hesap gerekir. İlk kayıt sırasında yalnız kendi profilini varsayılan çift rolüyle oluşturma ayrı bir işlemdir ve profil okuma izni vermez. Doğrulanmamış hesap S03 veya çıkışa, etkin olmadığı bilinen hesap yalnız durum ve çıkışa erişir. E-postası doğrulanmış kişi, etkin olmasa da yalnız kendi profil belgesini okuyabilir. Bu okuma profilin yokluğunu veya hesabın etkin olmadığını göstermek içindir, S04 ekranını açmaz.

## Oturum kuralları

- Yeni şifre 8–128 karakterdir, en az bir harf ve bir rakam içerir. Girişte uzunluk denetlenmez.
- Giriş ve şifre yenileme metinleri e-postanın kayıtlı olup olmadığını belli etmez. Kayıt sırasında adres kullanılıyorsa bu söylenir.
- E-posta doğrulandıktan sonra kimlik jetonu tazelenir; güvenlik kuralları email_verified değerini bu jetondan okur.
- Profil canlı dinlenir. Hesap pasif yapılırsa veya rol değişirse uygulama durumu hemen değişir; önceki özel veri bırakılır.
- Kayıt sırasında profil yazılamazsa hesap doğrulandıktan sonra profil tamamlama formu açılır.

## Organizatör ataması

Çift organizatörü e-postayla veya listeden seçemez. Organizatör kendi panelindeki 8 karakterlik kodu çifte kendisi gönderir. Kod başkasına iletilirse organizatör yeni kod alarak sonraki atamaları durdurabilir; var olan bir atamadan kendini çıkarması P04 kapsamı dışındadır. Çift kodu yazınca organizatörün adını görür ve onu düğününe ekler. Kurallar kodun o organizatöre ait ve güncel olduğunu, organizatörün rolünü, etkinliğini ve adını denetler. Bir kodu yalnız onu bilen okuyabilir; organizatör yalnız kendi kodlarını listeleyebilir. Organizatör yeni kod alırsa eski kod çalışmaz.

## İşlem matrisi

Oluşturma (C), okuma (R), güncelleme (U), silme (D). Çizgi erişimin kapalı olduğunu gösterir. Yetkiler doğrulanmış, etkin hesap gerektirir. Çift için kendi düğünü, organizatör için atanmış düğün, tedarikçi için kendi işi esas alınır.

| Veri | Çift | Organizatör | Tedarikçi | Yönetici |
|---|---|---|---|---|
| Profil | Kendi R, ad U | Kendi R, ad U | Kendi R, ad U | R, yönetici olmayanlarda rol ve etkinlik U, rol talebini silme |
| Düğün | CRU, arşivle, organizatör ekle veya kaldır | R | — | — |
| Organizatör kodu | Kodla tek belge R | Kodla tek belge R, kendi kodlarını listeleme, kendi kodunda C, ad U, D | Kodla tek belge R | Kodla tek belge R |
| Bütçe | CRU | CRU | — | — |
| Gider, davetli, yanıt, masa, görev | CRUD | CRUD | — | — |
| Aktif katalog | R | R | R ve kendi işletme/ilanında CRU | R |
| Teklif | CR, kabul veya ret U | R | R, fiyat veya ret U | — |
| Rezervasyon | CR, iptal U | R | R, tamamlama U | — |
| Ödeme | CR | R | — | — |
| Yorum | CR | — | Yalnız kendi görünür yorumları R | R, görünürlük U |

Matris son hâli gösterir. P05'te bütçe, gider, davetli, yanıt, masa ve görev için yalnız sahibin ve atanmış organizatörün okuması açılır; arşivli düğünün planı da okunur. Yazma izinleri P06–P09'da kendi modülleriyle eklenir.

## Olumsuz senaryolar

1. Oturumsuz veya doğrulanmamış kullanıcı doğrudan düğün bağlantısını açar. Ekran yönlendirilir ve Firestore okuması reddedilir.
2. Kayıt isteği role alanına admin yazar. Profil oluşturulamaz. Kullanıcı kendi belgesinden active alanını değiştiremez.
3. Organizatörün ataması kaldırılır. Yeni okuma ve güncelleme reddedilir. Ekranda önceki düğün kalmaz.
4. Tedarikçi kendi teklifinden eventId öğrenir. Konuk telefonlarını ve ödeme kayıtlarını yine okuyamaz.
5. Başka bir çiftin düğünü için görev ekleme, güncelleme ve silme ayrı ayrı reddedilir. Sahibi aynı işlemleri etkin düğünde yapabilir.
6. Organizatör yeni kod alır. Çift eski kodla organizatör ekleyemez. Kod sahibi olmayan biri, etkin olmayan veya rolü organizatör olmayan biri düğüne eklenemez.

Her modülde olumlu ve olumsuz kurallar Firestore emülatöründe sınanır. Liste sorguları da tek belge okumaları kadar sıkı olmalıdır. Açıkça izin verilmeyen her işlem kapalı kalır.

P06'da bütçe hedefi ve giderler için sahibin ve atanmış organizatörün yazması açılır (bütçe CRU, gider CRUD); arşivli düğünde yazmalar kapalıdır.

P07'de davetli ve yanıt için sahibin ve atanmış organizatörün yazması açılır (CRUD); davetli ve yanıtı birlikte oluşur ve silinir, arşivli düğünde yazmalar kapalıdır.

P08'de masa için sahibin ve atanmış organizatörün yazması açılır (CRUD); davetlinin masası ile masanın kişi listesi aynı işlemde değişir, arşivli düğünde yazmalar kapalıdır.
