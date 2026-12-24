# Ortak kurallar (P06'dan itibaren)

**Amaç:** P03–P05 promptlarında her modülde tekrar yazılan kuralları tek yerde toplamak. P06 ve sonraki modül dosyaları bu dosyayı bağlam olarak okur ve yalnız kendine özgü kuralları yazar. Bir modül dosyası buradaki bir kuraldan ayrılırsa bunu açıkça yazar; o modülde modül dosyasındaki metin geçerlidir.

**Bağlam:**

- P01–P05 kaydedildikleri biçimde kalır; bu dosya onları değiştirmez. Buradaki kurallar o modüllerde uygulanmış olanlardır. Kaynakları her maddenin sonunda yazılıdır.
- Bu dosya değişirse önceki maddeler silinmez; yeni madde yeni numarayla eklenir ve [rehbere](README.md) yazılır.
- Maddelere modül dosyalarından O-1, O-2 … diye bağlantı verilir.

<a id="o-1"></a>

## O-1 — Okunacak belgeler

```text
- Her modülde önce şunları oku: AGENTS.md, docs/01–06, prompts/README.md, bu dosya, bir önceki modül dosyası ve modülün kendi dosyası.
- P02'deki modeller (lib/core/model, lib/features/*/domain) değişmeden kullanılır. Değişmesi gerekiyorsa modül dosyası bunu gerekçesiyle yazar.
- Mevcut kod, testler ve çalışma kaydı okunur; daha önce yapılmış bir parça yeniden yazılmaz, taşınmadan kullanılır.
```

<a id="o-2"></a>

## O-2 — Ekran taslağı

```text
- Ekranların görünümü kod yazılmadan önce kullanıcıyla belirlenir ve onaylanır. Onaylanan taslak plan kaydıyla birlikte docs/ekranlar/PNN-taslak.png ve PNN-taslak.html adıyla kaydedilir.
- Taslak ile prompt çelişirse promptlardaki metin ve ölçüler geçerlidir.
- Taslaktaki telefon çerçevesi yaklaşık 270–300 px genişliğindedir; ölçüler promptlardan alınır, taslaktan ölçülmez.
- Taslaktaki simgeler internetten yüklenir (Tabler Icons). Uygulama yalnız Flutter'ın yerleşik Material simgelerini kullanır.
- Taslaktaki örnek veriler ve "+3 gider daha" gibi kısaltmalar yalnız görseldir.
- Taslakla bilinen farklar modül dosyasında listelenir ve doğrulamadaki karşılaştırmada beklenen fark olarak yazılır.
(Kaynak: P04 ve P05 bağlamı.)
```

<a id="o-3"></a>

## O-3 — Katmanlar, paketler ve günlük

```text
- Özellik bazlı MVVM: lib/features/<modül>/domain (model, depo arayüzü, saf kurallar), data (Firestore), presentation (ekran, ViewModel, metinler, widgets/).
- Firebase türleri yalnız data katmanında ve lib/core/firebase içinde bulunur. presentation ve domain Firebase'i görmez; P03'teki source_rules_test yeni klasörleri de kapsar.
- Depo sağlayıcıları lib/app/session.dart içinde tanımlanır; testler bunları ikameyle değiştirir.
- Yeni paket eklenmez. Gerekiyorsa modül dosyası gerekçesini yazar ve sürüm geliştirme ortamında çözülür (AGENTS.md madde 3).
- Ekran metinleri modülün *_texts.dart dosyasında toplanır.
- Günlüğe uid, düğün kimliği, ad, e-posta veya telefon yazılmaz; yalnız koleksiyon ve alan adı yazılır.
(Kaynak: P-3.x, P-4.5, P-5.4.)
```

<a id="o-4"></a>

## O-4 — Okuma, önbellek ve hata

```text
- Okumalar P-5.1'deki Synced türleriyle ve lib/core/firebase/synced_snapshots.dart'taki ortak kodla yapılır: snapshots(includeMetadataChanges: true); hasPendingWrites belgeye, isFromCache listeye taşınır.
- Liste sorguları where('eventId', '==', X) ile yapılır, orderBy içermez; sıralama istemcide yapılır.
- Modelin reddettiği liste belgesi atlanır ve akış hata vermez; tek belgede reddedilen belge unknown hatasıdır (P-4.5).
- Sunucudan gelen görüntü veriyi gösterir. Önbellekten gelen dolu görüntü beklemeden gösterilir; önbellekten gelen boş görüntü "veri yok" sayılmaz, yer tutucu kalır.
- Sayfa açıldıktan 10 saniye sonra veri hâlâ gösterilemiyorsa network hatası görünür. Sonradan gelen görüntü hatanın yerini alır.
- FirebaseException kodu dataFailureOf ile çevrilir: unavailable ve deadline-exceeded → network, permission-denied → permissionDenied, diğerleri → unknown.
- Hata metinleri: network "{Ad} yüklenemedi. Bağlantını kontrol edip tekrar dene.", permissionDenied "{Ad} yüklenemedi. Bu bölümü görme yetkin yok.", unknown "{Ad} yüklenemedi. Bir sorun oluştu." Simgeler wifi_off (network) ve error_outline (diğerleri).
- Hatanın altında refresh simgeli "Tekrar dene" çerçeveli düğmesi aboneliği ve 10 saniyelik süreyi yeniden başlatır; görünüm yer tutucuya döner.
- Bir düğüne bağlı sayfa düğün belgesini P-4.6'daki kurallarla dinler:
  - önbellekten gelen belge hemen kullanılır;
  - permission-denied, sunucudan "belge yok" veya 10 saniyede belge gelmemesi sayfayı kapatır ve rolün başlangıç sayfasına dönülür; sayfanın diğer abonelikleri kapanır ve verileri bırakılır;
  - network ve unknown hatasında LoadErrorView ile "Düğün yüklenemedi." hata görünümü ve "Tekrar dene" gösterilir, sayfanın diğer abonelikleri kapanır; Tekrar dene belgeyi ve diğer abonelikleri 10 saniyelik süreleriyle birlikte yeniden başlatır (P-4.6, P-5.8).
- Rol veya etkinlik değişince açık veriler bırakılır, abonelikler kapanır.
- Bekleyen yazması olan (sunucu onayı gelmemiş) kayıt listede görünür ve altında P-3.11'deki bekleme etiketi "Sunucuya gönderilmeyi bekliyor" bulunur. Para ve katılım toplamlarına katılmaz (P-5.3; kullanıcının onayladığı kural).
- Mesajlar ekranın içindedir; SnackBar kullanılmaz.
(Kaynak: P-4.5, P-4.6, P-4.8, P-5.4, P-5.8.)
```

<a id="o-5"></a>

## O-5 — Yazma ve onay bekleme

```text
- Yazma işlemleri depo arayüzünde Future döner; Future Firestore sunucu onayıyla tamamlanır.
- Formda Kaydet'e basılınca düğme "Kaydediliyor" gösterir.
- Bir işlem sürerken ekrandaki bütün düğmeler devre dışıdır, alanlar düzenlenebilir kalır ve ikinci dokunuş işlem başlatmaz (P-3.6, P-4.9).
- Sunucu onayı gelince veya 10 saniye dolunca işlem tamam sayılır ve modül dosyasındaki sonraki adım yapılır (ör. sayfa kapanır). Onaylanmamış kayıt listede bekleme etiketiyle görünür; internet gelince Firestore kendiliğinden gönderir.
- Yazma hata verirse sayfa açık kalır, girilenler korunur ve hata formun hata kutusunda (ErrorBox; P-4.9'da form kartının içinde, en üstte) P-4.9'daki metinlerle görünür: network AccountTexts.network (P-3.8), permissionDenied "Bu işlem için yetkin yok.", unknown AccountTexts.unknown ("Bir sorun oluştu. Tekrar dene.").
- Metinler kırpılarak kaydedilir; boş isteğe bağlı alan yazılmaz (docs/04).
- Arşivli düğünde planlama yazmaları kapalıdır: ekranda yazma düğmeleri görünmez, kurallar da reddeder.
(Kaynak: P-4.9, P-4.10.)
```

<a id="o-6"></a>

## O-6 — Görünüm ve erişilebilirlik

```text
- Renkler lib/core/theme.dart'taki Palette'tendir. Yeni renk yalnız modül dosyasında adı, değeri ve kullanıldığı yerle yazılırsa eklenir.
- P03–P05 parçaları taşınmadan kullanılır: AccountScaffold, FormCard, AccountField, PrimaryButton, SecondaryButton, ErrorBox, InfoNote, bekleme etiketi, SkeletonBox, LoadErrorView, confirmDialog, PlanCard, PlanBar, StackedBar, BigNumber, FirstStepButton, PlanMotion, EntrySlot, Rise, EntranceFade ve afterFirstFrames. Bu parçalarda değişiklik gerekiyorsa modül dosyası tek tek yazar; diğer parçalar değişmez.
- Kart: beyaz, köşe 16 dp, 1 dp #ECE3E6 çizgi, gölgesiz, iç boşluk 12 dp. Kartlar arası 10 dp.
- Dokunulabilir her öğe ve düğme en az 48 dp'dir. Düğmelerin ve dokunulabilir kartların anlamsal etiketi vardır.
- Süs öğeleri (çubuk, halka grafik, çizim, düğme dışındaki simgeler, kapak) anlamsal ağaçtan çıkarılır; sayılar ayrıca metin olarak yazılır. Anlam yalnız renge bağlı değildir.
- Tutarlar formatMoney ile yazılır; diğer sayılar binlik ayraçsızdır.
- Ekranlar 360×800 ve 412×915 boyutunda, 1,0 ve 1,3 metin ölçeğinde taşmadan açılır.
- Opaklıkla soldurma, #6B6266 metnin karşıtlığını 4,5:1'in altına düşürüyorsa uygulanmaz.
- Çizimler kodla (CustomPainter) yapılır; resim dosyası, internetten görsel veya yeni paket kullanılmaz. Boş ekran çizimleri S05'teki kemer çiziminin dilindedir: ince altın (#B88B4C) çizgi, bordo (#652E42) ayrıntı, üç küçük yıldız.
(Kaynak: P-3.7, P-4.7, P-5.6.)
```

<a id="o-7"></a>

## O-7 — Hareket

```text
- Başlangıç anı ilk kareler çizildikten sonradır (afterFirstFrames). Süreler bu andan sayılır.
- Sayfanın tek bir 600 ms'lik giriş denetleyicisi vardır ve sayfa açılışında bir kez oynar.
- Her öğe 300 ms'de opaklık 0'dan 1'e çıkar ve 8 dp aşağıdan yerine gelir (easeOut). k. yerdeki öğe k × 60 ms'de başlar. Öğelerin yerleri modül dosyasında sabit numaralarla yazılır.
- Yükleniyor, veri, boş ve hata durumları arasındaki geçişlerde giriş tekrar oynamaz. Sonradan eklenen öğe denetleyicinin o anki değerine göre kendi aralığından devam eder.
- Çubuk ve halka gibi oran göstergeleri ilk göründüklerinde 0'dan değerlerine 400 ms'de easeOut ile dolar. Açılışta görünenler P-5.6'daki 650 ms'lik ortak saate bağlıdır (dolma 250 ms'de başlar); sonradan görünenler kendi 400 ms'lik denetleyicisiyle dolar. Sonraki değer değişiklikleri animasyonsuzdur.
- Döngü yoktur. MediaQuery.disableAnimationsOf true ise hiçbir animasyon başlamaz ve ilk kare son hâldir; sayfa geçişleri NoTransitionPage olur.
- Açılışta görünen her şey başlangıçtan en geç 650 ms sonra son hâline gelir.
(Kaynak: P-3.7, P-4.7, P-5.6.)
```

<a id="o-8"></a>

## O-8 — Testler

```text
- Dart testleri Firebase'e bağlanmaz. Test adlarında kabul kriterinin kodu yazılır (ör. "AC-6.3 …").
- Sahte depolar test/<modül>/fakes.dart içinde bulunur. Sunucu, önbellek, bekleyen yazma, hata ve geciken yanıt üretirler; aynı akışın birden çok abonesini destekler; dinleme, iptal ve yazma çağrılarını kaydederler. Yazmanın onayı testte elle verilir veya bekletilir.
- pumpApp'e gereken isteğe bağlı parametreler eklenir; verilmezse sunucudan gelmiş boş veriler kullanılır ve önceki testlerin davranışı değişmez.
- Her modülde şu test dosyaları bulunur:
  - kurallar (saf işlevler) için *_rules_test.dart;
  - ekran davranışı için *_screen_test.dart: yer tutucu, önbellek kuralı, 10 saniye, üç hata metni, Tekrar dene, bekleme etiketi, yazma onayı, süre aşımı, yazma hatası, rol ve arşiv farkları, SnackBar olmaması;
  - layout_test.dart: O-6'daki boyutlar ve ölçekler, 48 dp, anlamsal etiketler, süslerin anlamsal ağaçta olmaması, modül dosyasındaki ölçü ve renkler;
  - motion_test.dart: O-7'deki süreler, geçişte tekrar oynamama, disableAnimations;
  - çizimler için altın görüntü testleri (test/goldens/).
- Güvenlik kuralları firebase/tests/ altında, Firestore emülatöründe ve canlı projeye bağlanmayan demo-dugunplan kimliğiyle sınanır. Her yazma için: sahip ve atanmış organizatörün kabulü; başka çift, atanmamış organizatör, rolü couple'a dönmüş organizatör, etkin olmayan, doğrulanmamış ve oturumsuz kullanıcı, tedarikçi ve yönetici reddi; arşivli düğünde ret; eksik, fazla, yanlış türde ve sınır dışı alanların reddi; başka düğüne taşımanın reddi.
- Önceki modüllerin testleri değişmeden geçer. Değişmesi gereken her test modül dosyasında adıyla sayılır ve çalışma kaydında listelenir. P01'in testleri, altın görüntüleri ve test/offline_test.dart hiç değişmez.
(Kaynak: P-4.12, P-5.10.)
```

<a id="o-9"></a>

## O-9 — Doğrulama ve kayıt

```text
- dart format lib test, flutter analyze ve flutter test çalıştır. Proje yolu Türkçe karakter içerdiği için gerekirse Türkçe karakter içermeyen geçici kopyada çalıştır; kopyanın projeyle aynı olduğunu denetle.
- firebase klasöründe npm ci ve npm test çalıştır; analiz firebase/node_modules varken de temiz olmalı.
- google-services.json ve proje anahtarıyla flutter build apk --debug --dart-define=DUGUNPLAN_EMULATOR=true derle; apksigner ile imzanın projedeki anahtarla aynı olduğunu denetle.
- Telefon kullanıcının iznine bağlıdır. Telefon gerekmeden önce kullanıcıya haber verilir. Kurulum, kaldırma, veri temizleme ve ayar değişikliği onaysız yapılmaz.
- Telefondaki önceki kurulum canlı projeye bağlıysa, emülatör APK'sı kurulmadan önce (ve tersi) kullanıcının onayıyla uygulama verisi temizlenir (pm clear).
- Telefon denemesi emülatörlere bağlanan hata ayıklama derlemesiyle ve emülatördeki test hesaplarıyla yapılır; canlı projeye test verisi yazılmaz.
- Modül dosyasındaki senaryolar tek tek denenir. Kullanıcının kendisi denediğini bildirdiği senaryo "kullanıcı denediğini ve onayladığını bildirdi (asistan gözlemlemedi)" diye yazılır. Denenmeyen senaryo "yapılmadı" yazılır; yapılmış gösterilmez.
- Ekran görüntüleri docs/ekranlar/PNN-<ekran>.png adıyla, durum çubuğu kırpılmış (1080×2400'den üst 124 px) ve 540 px genişliğe küçültülmüş olarak kaydedilir. Görüntülerde gerçek kişisel bilgi bulunmaz.
- Görüntüler onaylanan taslakla karşılaştırılır; her fark nedeniyle listelenir.
- Komutlar (proje kimliği yerine <proje-kimliği>), sonuçlar, değişen önceki testler ve yapılmayan kontroller çalışma kaydına; durum rehbere yazılır. Kod ve sonuçlar ayrı Git kayıtlarındadır.
(Kaynak: P-4.13, P-5.11.)
```

<a id="o-10"></a>

## O-10 — Canlı kurallar ve güvenlik

```text
- Canlı kuralların yüklenmesi her modülde ayrı, onaya bağlı son adımdır. Kullanıcının açık onayı olmadan yapılmaz; onay yoksa çalışma kaydına "yapılmadı" yazılır.
- Onay verilirse yalnız Firestore kuralları npx firebase deploy --only firestore:rules --project <proje-kimliği> ile yüklenir; indeks, başka hizmet veya veri yüklenmez.
- Kullanıcı kendi hesabıyla dener. Asistan canlı veritabanına yazmaz; kullanıcının şifresini girmez veya görmez.
- Firebase proje kimliği hiçbir belgeye, komut örneğine veya kayda yazılmaz. google-services.json, firebase_options.dart, .firebaserc ve imza anahtarı Git dışındadır.
- GitHub'a gönderim yalnız kullanıcının açık isteğiyle, hedef ve kayıt listesi doğrulandıktan sonra yapılır.
(Kaynak: AGENTS.md, P-4.14, P-5.12.)
```
