# 05 — Arayüz ve erişilebilirlik

## İlk ekran

Sıcak kırık beyaz (#FCF9F6) zeminde koyu bordo (#652E42) DüğünPlan başlığı ve kömür (#282428) açıklama. İçerik güvenli alan içinde, yatay 24 dp boşlukla ve en fazla 480 dp genişlikte ortalanır. Başlık 32 sp, açıklama 16 sp. İkisi arasında 12 dp bırak. P01 sistem yazı tipi kullanır. İnternet gerektiren görsel yoktur.

## Hesap ekranları

P03'teki S01–S04 aynı renk ailesini kullanır: kırık beyaz zemin, beyaz form kartları, bordo düğmeler, altın ayrıntılar. S01'in üstünde P01 kıyı çizimi küçük boyutta yer alır ve açılışta bir kez canlanır; diğer ekranlar kısa bir belirmeyle açılır. Animasyon azaltma tercihi açıksa ekranlar hareketsiz açılır. Mesajlar ekranın içinde hata kutusu veya bilgi notu olarak gösterilir. Ölçüler ve renkler [P-3.7](../prompts/03-hesap.md#p-37) içinde, onaylanan görünüm [taslakta](ekranlar/P03-taslak.png).

## Düğün ekranları

P04'teki S05, S06 ve S21 aynı renk ailesini sürdürür. Düğün kartlarının üstünde mevsime göre değişen, kodla çizilmiş bir göl ve düğün kemeri manzarası bulunur: ilkbaharda çiçek açmış ağaç, yazda gün batımı ve selviler, sonbaharda turuncu ağaçlar, kışta karlı dağlar ve çamlar. En yakın düğün büyük kartta kalan gün sayısıyla gösterilir. Boş listelerde kemerli bir çizim ve yüzükler yer alır. Organizatör kodu tek bakışta okunacak biçimde iri ve aralıklı yazılır. Ölçüler ve renkler [P-4.7](../prompts/04-dugun.md#p-47) içinde, onaylanan görünüm [P04 taslağında](ekranlar/P04-taslak.png). Her kapak sabah, akşamüstü veya gece ışığında çizilir; ışık düğünün kimliğinden kendiliğinden ve hep aynı seçilir, böylece aynı mevsimdeki düğünler farklı görünür ([P-5.7](../prompts/05-plan-ozeti.md#p-57)).

## Plan özeti

P05'teki S07, düğün kartının altında dört bölüm kartı gösterir: sıradaki iş altın şeritle öne çıkar, geciken iş kırmızıyla belirtilir; bütçe ve katılım çubuklarındaki sayılar ayrıca yazıyla verilir; masa düzeni tek satırda özetlenir. Ekranı henüz yapılmamış bölüm "Yakında" etiketiyle durur ve dokunulamaz. Kartlar açılışta bir kez sırayla belirir, çubuklar bir kez dolar. Ölçüler ve renkler [P-5.6](../prompts/05-plan-ozeti.md#p-56) içinde, onaylanan görünüm [P05 taslağında](ekranlar/P05-taslak.png).

## Sonraki ekranlar

- Formlarda kalıcı etiket, alan altında düzeltme önerisi ve klavye açıldığında kaydırma sağla. Dokunma hedefi en az 48 dp olsun.
- Plan özetinde çiftin seçtiği düğün, gün sayısı ve bir sonraki iş öne çıkar. Bütçe ve katılım göstergelerinde sayıları metin olarak da göster.
- Davetli yanıtlarını renk ve yazıyla ayır. Masalarda dolu ve toplam koltuk sayısını göster. Erişilebilir liste seçeneği sun.
- Katalogda gerçek ilan fotoğrafı yoksa tarafsız bir kategori simgesi göster. Temsili görseli işletmenin fotoğrafı gibi sunma.
- Yükleme sırasında yinelenen işlemi önle. Boş listede yetkili kullanıcıya ilk adımı sun. Hata halinde tekrar deneme ver. Yetki reddinde gizli bilgiyi kaldır.

## Doğrulama

360×800 ve 412×915 mantıksal pikselde normal ve 1,3 metin ölçeğini dene. Türkçe karakterler, uzun adlar, geri tuşu ve klavye ile erişimi kontrol et. Animasyon azaltma tercihini koru. Ekran görüntüsü incelemesi ile otomatik test sonuçlarını ayrı kaydet.

<a id="p01-cizim"></a>

## P01 çizim tarifi

Bu ek, P-1.7 ve P-1.8 için denetim sonrasında ölçülendirilmiştir. Görseli bilmeyen geliştirici aşağıdaki sırayı izleyebilir.

### Yerleşim

Açık Material 3, tema çekirdeği ve ana renk #652E42. Hata ayıklama bandını gizle. SafeArea içinde ortalanmış dikey kaydırma alanına dört yönde 24 dp boşluk ver. En fazla 480 dp genişlikte, içeriği kadar yüksek sütun kullan. Sırasıyla çizim, 24 dp, başlık, 12 dp ve açıklama yerleştir. Metinleri ortala ve sistem ölçeğini koru.

| Öğe | Kural |
|---|---|
| Çizim | Genişlik ekran yüksekliğinin %32’si, alt sınır 160, üst sınır 252 dp. Kullanılabilir genişliği aşma. Yükseklik genişliğin 300/260 katıdır. Dekoratif, semantik dışı. |
| DüğünPlan | Android serif, 32 sp, satır çarpanı 1,15, harf aralığı −0,65, #652E42. Başlık olarak işaretle. |
| Düğün hazırlıklarını tek yerden planla. | En çok 228 dp kutuda sistem sans, 16 sp, satır çarpanı 1,45, #282428. Satır kesme serbest. |

### Kıyı katmanları

260×300 düzlemde koordinat başlangıcı sol üst. Her iki ekseni genişlik/260 ile ölçekle. M taşıma, L doğru, Q ikinci derece, C kübik Bézier, Z kapatma. Renkler RGB, sekiz basamaklıysa ARGB. Sayılardaki nokta ondalık ayracıdır. Çizgi uçları yuvarlak. Sabit çizici yeniden boyama istemez.

1. Kemer için içeri girme miktarı i olsun. (31+i,243−i) noktasından (31+i,122) noktasına çık. Üst yarım çemberle saat yönünde (229−i,122) noktasına geç, yarıçap 99−i. (229−i,243−i) noktasına in ve kapat. Tuvali kaydet, i=6 kemeri ile kırp.
2. Gökyüzü dikdörtgeni (sol,üst,genişlik,yükseklik)=(30,20,200,225). Düşey geçiş 0 #DFACAA, 0.53 #FFD6B2, 0.70 #FFE8BD. Güneş (158,132), yarıçap 32, #FFF4D4.
3. Uzak dağ #DC9685, M20 122 Q72 105 121 152 C157 159 190 126 235 121 L235 180 L20 180 Z. Yakın dağ #B97071, M35 150 C90 120 138 184 180 149 L225 127 L225 170 L35 170 Z.
4. Su (30,164,200,76), düşey #FFD4A4 → #D58B82. Tek Dart Random(11) akışında her U yeni nextDouble() değeridir. 65 yatay çizgi için sırayla y=165+64U, x=158+(U−0.5)(y−134)×0.58, uzunluk=12U, kalınlık 1.3, #BFFFF1C8. Ardından 25 çizgi için x=40+170U, y=168+58U, uzunluk=27U, kalınlık 0.8, #5AFFF4CE. Çizgiler sağa uzanır.
5. Servi (x,y,h,r) gövdesi (x,y) ile (x,y−0.45h) arasında 1.5 kalınlıkta. Tepe (x,y−h). İlk kübik kontrol ve bitişleri (x−0.4r,y−0.94h), (x−1.9r,y−0.1h), (x,y−0.12h). İkinci eğri (x+1.75r,y−0.14h), (x+0.32r,y−0.92h), tepe. Aynı renkle doldur.
6. Sağ serviler #884954 ve r=4. (x,y,h) sırasıyla (190,164,24), (199,164,36), (208,163,31), (216,160,48). Aynı renk sağ kıyı M160 175 Q194 155 231 151 L232 175 Z. Sol kıyı #854351 M30 129 Q75 142 117 185 L30 185 Z. Sol serviler (83,174,58,6) #793749, (66,173,85,8) ve (50,173,102,10) #652E42.
7. Ön kıyı #652E42 M20 155 C90 163 82 214 163 222 Q210 219 240 181 L240 248 L20 248 Z. Kırpmayı geri al. i=0 kemerini #B88B4C ile 1 kalınlıkta kontur çiz.
8. Yıldız (x,y,r) için üst, sağ, alt, sol ve tekrar üst uçları Q ile bağla. Her kontrol noktası merkez, yatay yarıçap 0.62r, düşey r, dolgu #B88B4C. Önce (130,24) yarıçap 11 fildişi disk, sonra (130,22,13), (240,94,8), (19,169,6) yıldızları.
9. Madalyon (130,242), fildişi #FCF9F6 yarıçap 42. Aynı merkezde yarıçap 37, kalınlık 0.85 altın #B88B4C kontur. Halkalar sırasıyla (122,244) bordo ve (138,244) altın, yarıçap 14, kontur 2.2. Son yıldız (138,224,5).

### Android simgesi

108×108 dp ve aynı viewport. Tam kare #652E42. Dolgusuz iki halka, çizgi kalınlığı 3. İlk yol M45,40 a16,16 0,1 0,0.1,0 Z ve #FCF9F6. İkinci yol M63,40 a16,16 0,1 0,0.1,0 Z ve #E5BF81. Altın yıldız #E5BF81 M63,25 L65,31 L70,33 L65,35 L63,39 L61,35 L56,33 L61,31 Z. Her iki launch_background.xml içinde tek katmanlı dikdörtgen dolgu #FCF9F6. Flutter karesinden önceki sistem görünümünü Android yönetir.

## Bütçe

P06'daki S08 en üstte harcanan, hedef ve kalan tutarı çubukla gösterir; aşım kırmızı çubuk ve yazıyla belirtilir. Kategori dağılımı halka grafik ve yanındaki renkli listeyle verilir; tutar ve yüzde ayrıca yazıyla durur. Kategoriye dokununca gider listesi o kategoriye süzülür. Hiç gider yokken boş ekranda kodla çizilmiş, ince altın çizgili bir kumbara bulunur ve açılışta bir kez kumbaraya para düşer. S09 gider formunda kategori sekiz simgeli kutuyla seçilir.
