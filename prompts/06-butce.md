# P06 — Bütçe: S08 ve S09

**Amaç:** S07'deki Bütçe bölümünü aç. [S08 Bütçe](../docs/02-functional-requirements.md) ekranı hedefi, harcananı, kalanı veya aşımı, kategori dağılımını ve giderleri gösterir. [S09 Gider formu](../docs/02-functional-requirements.md) gider ekler, düzenler ve siler. budgets ve expenses için yazma kurallarını ve yazma yöntemlerini ekle.

**Bağlam:**

- P05 tamamlandı ve gönderildi. S07, okuma kuralları, okuma depoları ve özet hesapları hazır. 963 Dart ve 147 kural testi geçiyor. Önce şunları oku:
  - [ortak kurallar](00-ortak-kurallar.md) (O-1–O-10); bu dosyadaki her prompt onlarla birlikte uygulanır;
  - [çalışma kuralları](../AGENTS.md), docs/01–06 ve [rehber](README.md);
  - [P05](05-plan-ozeti.md); özellikle P-5.3 (budgetSummaryOf, formatMoney), P-5.4 (bölüm haritası), P-5.6 (renkler, çubuk, hareket) ve P-5.9 (Bütçe kartı).

  P02'deki Budget ve Expense modelleri ile ServiceCategory değişmeden kullanılır.
- P06, ortak kurallar dosyasını kullanan ilk modüldür. P05'te her modülde tekrar yazılan kurallar (okuma, önbellek, hata, yazma onayı, görünüm, hareket, test ve doğrulama) artık O-1–O-10'dadır; bu dosya yalnız P06'ya özgü kuralları yazar.
- **Taslak:**
  - Görünüm kullanıcıyla iki sürümde belirlendi ve onaylandı: [P06 ekran taslağı](../docs/ekranlar/P06-taslak.png), tarayıcıda açılan hâli [P06-taslak.html](../docs/ekranlar/P06-taslak.html), açılış hareketi [P06-acilis.gif](../docs/ekranlar/P06-acilis.gif). O-2 geçerlidir.
  - Kumbara çiziminin geometrisi taslaktaki SVG'dir (260×200 görünüm alanı); bu planın parçasıdır.
  - Taslakla bilinen farklar; P-6.10 karşılaştırmasında beklenen farklar olarak yazılır:
    - kategori satırları 48 dp olduğu için (O-6) kategori kartı taslaktakinden uzundur;
    - taslaktaki "+ 3 gider daha" satırı yoktur; giderlerin hepsi listelenir ve sayfa kaydırılır;
    - simgeler Material karşılıklarıdır (P-6.5);
    - ara durum örneklerinin (aşım, hedefsiz, arşivli) bazılarında özet kartının "Harcanan" satırı yoktur; uygulamada her durumda vardır (P-6.6);
    - süzgeçli örnekteki "Aynı kategoriye ya da süzgeçteki ✕'e dokununca…" açıklaması uygulamada yoktur;
    - bekleyen gider örneğinde satır okları yoktur; uygulamada yazılabilir düğünde vardır;
    - Gider ekle yüzen düğmesi uygulamada Material 3'ün 56 dp yüksekliğindedir.
- **Organizatörün yetkisi:** [docs/06](../docs/06-authentication-authorization.md) işlem matrisine göre çift ve atanmış organizatör bütçeyi oluşturur, okur, günceller (CRU) ve gideri oluşturur, okur, günceller, siler (CRUD). Kullanıcı bunu taslak sırasında açıkça seçti: S08 ve S09 iki rolde aynıdır. Arşivli düğünde ikisi de yalnız görüntüler (docs/04).
- **S07'nin davranışı ve görünümü değişmez:** P-5.4'teki bölüm haritasına budget satırı eklenir. S07'deki Bütçe kartı bu satırla kendiliğinden okumaya, rakamları göstermeye ve S08'i açmaya başlar. Diğer üç bölüm "Yakında" kalır. S07'deki "Hedef belirle" düğmesi P-5.9'daki gibi S08'i açar; hedef S08'de girilir. S07 kodunda yalnız P-6.5'te sayılan iki parça ortak kullanıma açılır (Bütçe kartının gövdesi ve çubuk dolma mantığı); S07'nin çıktısı aynı kalır ve P05 testleri değişmeden geçer.
- Plan, kaydedilmeden önce konuşmayı görmeyen bağımsız bir ajana yalnız belgeler, taslak ve mevcut kodla incelettirildi. Ajan 17 bulgu bildirdi (1 engelleyici, 8 önemli, 8 küçük). Koda ilişkin iddiaları mevcut kodla doğrulandı ve hepsi bu metne ve ortak kurallara işlendi. Ayrıntı çalışma kaydındadır.
- Telefon denemesi emülatörlerle yapılır (O-9). Canlı kurallar yalnız P-6.11 ile ve onayla yüklenir (O-10). P05'in canlı kuralları (P-5.12) da yüklenmedi; P-6.11 güncel kural dosyasının tamamını yüklediği için onları da kapsar.

## Promptlar

<a id="p-61"></a>

### P-6.1 — Tutar girişi ve bütçe kuralları

```text
- Saf işlevler; Firebase ve Flutter içermez: lib/features/budget/domain/budget_rules.dart.
- parseMoney(String input) → MoneyInput (kurus: int?, error: MoneyError?):
  - baştaki ve sondaki boşluk kırpılır; aradaki boşluklar (U+00A0 dahil) silinir;
  - boşsa error empty;
  - kabul edilen biçim: ^(\d{1,3}(\.\d{3})+|\d+)(,\d{1,2})?$ (binlik ayraç nokta, ondalık ayraç virgül);
  - uymuyorsa error invalid;
  - tam kısmın noktasız hâli 9 rakamdan uzunsa sayıya çevrilmeden error tooLarge (taşmayı önler);
  - kurus = tam kısım × 100 + ondalık kısım ("5" → 50, "05" → 5);
  - kurus = 0 ise error zero; kurus > 10000000000 (100.000.000 ₺) ise error tooLarge (docs/04);
  - örnekler: "28.000" → 2800000, "1.234,50" → 123450, "1250" → 125000, "0,5" → 50, "100.000.000" → 10000000000, "100.000.000,01" → tooLarge, "1000000000" → tooLarge, "1.25" → invalid, "12,345" → invalid, "-5" → invalid.
- moneyInput(int kurus): düzenlemede alanın ilk değeri; formatMoney'in "₺" ve önündeki boşluk olmadan hâli ("28.000", "1.234,50").
- categoryLabel(ServiceCategory): venue Mekân, catering Yemek, photo Fotoğraf, music Müzik, attire Kıyafet, flowers Çiçek, invitation Davetiye, other Diğer. Ekrandaki sıra da budur.
- expenseTitle(Expense): note varsa note, yoksa categoryLabel(category).
- categoryBreakdownOf(List<Synced<Expense>>) → List<CategoryShare> (category, kurus, percent):
  - bekleyen yazması olan gider katılmaz (P-5.3 ile aynı kural);
  - toplamı 0 olan kategori listede yoktur;
  - sıra: kurus azalan; eşitlikte categoryLabel sırası;
  - percent = kurus × 100 ~/ toplam (aşağı yuvarlanır);
  - örnek: 60.000, 45.000, 32.000, 28.000, 12.000, 4.500, 4.500 ₺ → %32, %24, %17, %15, %6, %2, %2.
- sortedExpenses(List<Synced<Expense>>): bekleyenler dahil; amountKurus azalan, eşitlikte expenseTitle (String.compareTo), sonra id.
- Özet hesabı P-5.3'teki budgetSummaryOf'tur; değişmez.
```

<a id="p-62"></a>

### P-6.2 — Yazma yöntemleri

```text
- BudgetRepository'ye eklenir (okuma yöntemleri değişmez):
  - String newExpenseId(): yeni gider kimliği; Firestore'da collection.doc().id;
  - Future<void> setTarget(String eventId, int targetKurus): budgets/{eventId} belgesine {targetKurus} yazar (set, belgenin tamamı);
  - Future<void> saveExpense(Expense expense): expenses/{id} belgesine expense.toMap() yazar (set); oluşturma ve düzenleme aynı yöntemdir;
  - Future<void> deleteExpense(String expenseId).
- Future'lar sunucu onayıyla tamamlanır (O-5). FirebaseException dataFailureOf ile DataException'a çevrilir; diğer hatalar unknown olur.
- Yazmadan önce model kendi doğrulamasından geçer (toMap); geçersiz değer Firestore'a gönderilmez.
- FirestoreBudgetRepository bu yöntemleri uygular. Diğer depolar değişmez.
```

<a id="p-63"></a>

### P-6.3 — Yazma kuralları

```text
- firebase/firestore.rules dosyasına P06 bölümü eklenir; P02–P05 kuralları yalnız aşağıdaki iki satırda değişir.
- Dosya başındaki açıklamaya eklenecek metin: "P06: budgets ve expenses için sahibin ve atanmış organizatörün yazması; arşivli düğünde yazma kapalı (P-6.3)."
- canWriteEvent(eventId): canReadEvent(eventId) ve düğün belgesinde archived == false.
- validKurus(v): v int, 1 ≤ v ≤ 10000000000.
- budgets/{eventId}:
  - create ve update: canWriteEvent(eventId); alanlar yalnız ve tam olarak targetKurus; validKurus(targetKurus); docs/04'teki eventId belgede alan olarak bulunmaz, belge kimliğidir (P-5.2);
  - get P-5.2'deki gibi; list ve delete kapalı (docs/06: bütçede silme yok).
- expenses/{id}:
  - create: canWriteEvent(request.resource.data.eventId) ve validExpense();
  - update: canWriteEvent(resource.data.eventId), eventId değişmez ve validExpense();
  - delete: canWriteEvent(resource.data.eventId);
  - get ve list P-5.2'deki gibi.
- validExpense(): alanlar eventId, category, amountKurus ve isteğe bağlı note; eventId, category ve amountKurus zorunlu; category venue, catering, photo, music, attire, flowers, invitation veya other; validKurus(amountKurus); note varsa validText(note, 1, 200).
- Değişen iki satır: budgets ve expenses bloklarındaki "allow ... create, update, delete: if false" satırları yukarıdaki kurallarla değiştirilir. guests, rsvps, tables ve tasks değişmez.
```

<a id="p-64"></a>

### P-6.4 — Yönlendirme ve bölüm haritası

```text
- Paths'e eklenir:
  - budget(id) '/dugunler/$id/butce', newExpense(id) '/dugunler/$id/butce/yeni', expense(id, expenseId) '/dugunler/$id/butce/$expenseId';
  - organizerBudget(id), organizerNewExpense(id), organizerExpense(id, expenseId): aynı uzantılar '/organizator/$id' altında.
- Rotalar üst düzeydir (iç içe değil), push ile açılır. S08 MaterialPage, S09 fullscreenDialog: true olan MaterialPage'dir. 'yeni' rotası ':expenseId' rotasından önce tanımlanır. Animasyon azaltmada NoTransitionPage (O-7).
- redirectFor'daki izinli yollar:
  - couple: mevcutlar ve /dugunler/:id/butce, /dugunler/:id/butce/yeni, /dugunler/:id/butce/:expenseId;
  - organizer: mevcutlar ve /organizator/:id/butce, /organizator/:id/butce/yeni, /organizator/:id/butce/:expenseId;
  - :id ve :expenseId boş değildir ve / içermez; diğer her yol rolün başlangıç sayfasına yönlenir. Tablonun diğer satırları değişmez.
- Bölüm haritası (P-5.4): plan_links.dart'ta herkese açık defaultPlanLinks = {PlanSection.budget: openBudget} tanımlanır ve planLinksProvider'ın varsayılan değeri bu olur.
  - openBudget(context, id) rolü ProviderScope.containerOf(context, listen: false).read(sessionProvider).state.shown?.role ile okur (router.dart ve event_screen.dart'taki gibi);
  - couple → Paths.budget(id), organizer → Paths.organizerBudget(id) push edilir; rol null veya başka bir rolse hiçbir şey yapılmaz.
  - Testler bu haritayı pumpApp'e links: defaultPlanLinks olarak verir; pumpApp'in boş harita varsayılanı değişmez.
- S08 ve S09, rol değişince P-4.6'daki gibi kapanır; yalnız yeni başlangıç sayfası kalır.
```

<a id="p-65"></a>

### P-6.5 — Görsel tasarım, halka grafik, kumbara ve hareket

```text
- Onaylanan taslaktaki görünümü uygula; O-6 ve O-7 geçerlidir. Parçalar lib/features/budget/presentation/widgets/ altında olur.
- Önceki parçalarda yalnız şu değişiklikler yapılır (O-6); diğerleri değişmez:
  - AccountScaffold'a isteğe bağlı floatingActionButton (Widget?) eklenir; verilmezse görünüm aynıdır.
  - AccountField'a isteğe bağlı maxLines (varsayılan 1) ve showCounter (varsayılan false) eklenir. showCounter true iken maxLength sayacı "{n}/{max}" görünür; false iken P03'teki gibi gizlidir. maxLines 1'den büyükse klavye TextInputType.multiline ve eylem yeni satırdır.
  - plan_sections.dart: _budget'ın gövdesi (BigNumber, PlanBar, yüzde ve kalan veya aşım satırı, oran yok metni) herkese açık BudgetSummaryBody(summary, {zeroWhenNoTarget = false}) parçasına çıkarılır. S07 onu PlanCard içinde aynen kullanır; S07'nin çıktısı, anlamsal etiketleri ve testleri değişmez. zeroWhenNoTarget true iken hedef yok ve harcanan 0 durumu da "hedef yok ve gider var" dalıyla ("0 ₺ harcandı" ve "Hedef belirlenmediği için oran gösterilmez.") çizilir.
  - plan_widgets.dart: özel _Grow herkese açık GrowOnce olur; PlanBar onu kullanmaya devam eder, DonutChart da onu kullanır. Davranışı değişmez: PlanMotion yoksa veya animasyon azaltma açıksa hemen 1'dir.
- Palette'e eklenen renkler (P-6.5): catPhoto #5E7C8A, catMusic #8A6F9E, catFlowers #7A9A6A, catInvitation #D9B88F, catOther #9A8F94. Başka yeni renk yoktur.
- Kategori renkleri ve simgeleri (Material, dış görünümlü):
  - venue burgundy #652E42, castle_outlined;
  - catering gold #B88B4C, restaurant_outlined;
  - photo catPhoto, photo_camera_outlined;
  - music catMusic, music_note_outlined;
  - attire declined #C98A8A, checkroom_outlined;
  - flowers catFlowers, local_florist_outlined;
  - invitation catInvitation, mail_outline;
  - other catOther, more_horiz.
- Diğer simgeler: hedefi değiştir edit_outlined, kategoriler donut_large_outlined, gider ekle add, formu kapat close, tutar payments_outlined, not notes_outlined, hedef track_changes, sil delete_outline, süzgeci kaldır close, arşiv notu archive_outlined, satır oku chevron_right (softIcon).
- Halka grafik (DonutChart, CustomPainter):
  - 96×96 dp; halka kalınlığı 14 dp; zemin halkası skeleton #F1EBE9;
  - dilimler categoryBreakdownOf sırasıyla, saat 12'den başlayarak saat yönünde; açıları tutarlarla orantılı; birden çok dilim varsa dilimler arasında 1 dp boşluk; yay uzunluğu 3 dp'den kısa dilimde boşluk bırakılmaz ve dilim en az 1 dp yay olarak çizilir;
  - ortada iki satır, 56 dp genişliğe sığacak biçimde küçültülür (FittedBox, scaleDown): üstte "Toplam" (10 sp, #6B6266), altta formatMoney(toplam) (Android serif 12 sp, #282428); süzgeç varken üstte kategori adı, altta onun tutarı;
  - süzgeç varken seçili olmayan dilimler zemin halkasının rengine yakın soluk tonla (%25 karışım) çizilir;
  - süstür, anlamsal ağaçtan çıkarılır (O-6).
- Kategori satırı:
  - en az 48 dp; köşe 8 dp InkWell; yatay iç boşluk 4 dp; 10×10 dp köşesi 3 dp renk kutusu, 6 dp sonra ad (13 sp, tek satır, taşan "…", esnek), 6 dp sonra tutar (13 sp orta kalınlık), 6 dp sonra sağa yaslı yüzde (12 sp, #6B6266; genişliği metin ölçeğiyle büyüyen 36 dp: MediaQuery.textScalerOf(context).scale(36));
  - tutar ve yüzde tek satırdır ve sığmazsa FittedBox(scaleDown) ile küçülür; böylece 360 dp ve 1,3 ölçekte "100.000.000 ₺" taşmaz;
  - seçili satır: zemin noteBox #F7EFE3 ve 1 dp nextLine #E6D3B3 çizgi; süzgeç varken diğer satırların adı ve tutarı #6B6266;
  - anlamsal etiket "{Kategori}, {tutar}, yüzde {percent}", düğme olarak işaretli, seçiliyse seçili durumda.
- Kategori kartı: PlanCard biçiminde; başlık satırında donut_large_outlined ve "Kategoriler"; altında halka (solda) ve satırlar (sağda, 6 dp aralıkla), dikeyde ortalı. İki veya daha çok kategori varken ve süzgeç yokken altta 6 dp boşlukla "Kategoriye dokununca yalnız onun giderleri listelenir." (12 sp, #6B6266).
- Gider satırı:
  - en az 56 dp; solda 20 dp kategori simgesi (fieldIcon #8A6F78), 12 dp sonra iki satır: expenseTitle (14 sp, tek satır, taşan "…") ve categoryLabel (12 sp, #6B6266); sağda tutar (14 sp orta kalınlık); yazılabiliyorsa en sağda ok;
  - satırlar arası 1 dp divider #F0E8EA; satırlar tek bir beyaz kartın içindedir (köşe 16, iç boşluk yatay 12 dp);
  - bekleyen giderde satırın altında, simgenin hizasından başlayarak bekleme etiketi;
  - anlamsal etiket "{başlık}, {kategori}, {tutar}" (bekliyorsa ", sunucuya gönderilmeyi bekliyor" eklenir); yazılabiliyorsa düğme.
- Süzgeç etiketi: liste başlığının 6 dp sağında; zemin burgundy, metin beyaz 12 sp, köşe 12 dp, iç boşluk 2×8 dp; kategori simgesi (14 dp), ad ve close (14 dp). Dokunma alanı 48 dp; anlamsal etiket "Süzgeci kaldır: {Kategori}".
- Gider ekle düğmesi: AccountScaffold'un floatingActionButton'ında FloatingActionButton.extended, add simgesi ve "Gider ekle"; zemin burgundy, metin beyaz, köşe 16 dp, Material 3 varsayılan yüksekliği (56 dp). Liste sonunda düğmenin örtmemesi için 88 dp boşluk.
- Kumbara (PiggyBankPainter):
  - taslaktaki SVG'nin yollarını aynı koordinatlarla 260×200 alanda çizer; ekranda en çok 240 dp genişlik ve 160 dp yükseklikte, oran korunarak;
  - çizgiler gold #B88B4C (1,5–1,6 birim), göz ağzı ve para yuvası burgundy, gövde beyazdan #FBF4EA'ya dikey geçiş, yanaklar ve kulak içi #F6E3E3, gölge #F1E6DA, para #FFFBF4 zeminde altın çizgi ve burgundy "₺"; para yuvasının üstündeki örtü sayfa zemini ivory #FCF9F6'dır;
  - bu üç ton (#FBF4EA, #F6E3E3, #F1E6DA) yalnız çizimin içindedir ve Palette'e eklenmez;
  - süstür, anlamsal ağaçtan çıkarılır.
- Hareket (O-7):
  - S08 tek PlanMotion ile kurulur (600 ms giriş ve 650 ms çubuk saati, P-5.6); öğeler EntrySlot ile yerleştirilir.
  - Yerler: 0 arşiv notu (yoksa yer boş kalır, diğerleri kaymaz); 1 özet kartı, boş görünümde kumbara, yükleniyor veya hata kartı; 2 kategori kartı, boş görünümde başlık ve metin, hedef var gider yok kartı; 3 liste başlığı ile gider kartı, boş görünümde düğmeler. Gider ekle yüzen düğmesi 3. yerin aralığında Rise ile belirir. Son öğe 480 ms'de biter.
  - Halka grafik GrowOnce ile çubuklarla aynı kuralla dolar: dilimler oranlarını koruyarak saat yönünde birlikte açılır (400 ms, easeOut).
  - Kumbaranın kendi 650 ms'lik denetleyicisi vardır ve boş görünüm sayfada ilk kez göründüğü karede bir kez başlar (veri sayfa açıldıktan sonra gelse de para görülür): üç yıldız 150, 230 ve 310 ms'de başlayarak 300 ms'de ölçek 0,3'ten 1'e ve opaklık 0'dan 1'e geçer; para 300 ms'de başlayıp 350 ms'de (easeIn) 30 birim aşağı iner ve son %15'te kaybolur. Aynı sayfada boş görünüm yeniden gelirse oynamaz. Döngü yoktur; son hâlde para görünmez.
  - Süzgeç değişince liste ve halka animasyonsuz değişir.
```

<a id="p-66"></a>

### P-6.6 — S08 Bütçe

```text
- lib/features/budget/presentation/budget_screen.dart, budget_view_model.dart ve budget_texts.dart.
- Başlık "Bütçe" ve geri düğmesi. Tek AccountScaffold (animate: false; giriş P-6.5'teki sıralı belirmedir).
- Sayfa düğün belgesini EventRepository.watch(eventId) ile O-4'teki kurallarla (kapanma, "Düğün yüklenemedi." görünümü), bütçeyi watchBudget ve giderleri watchExpenses ile dinler. Abonelikler sayfa açılınca kurulur.
- Yazılabilir: düğün belgesi gelmiş ve arşivli değil. Okuyabilen herkes (sahip ve atanmış organizatör) yazabilir; rol farkı yoktur.
- Bütçe verisi P-5.8'deki Bütçe bölümünün kuralıyla hazır sayılır: iki akıştan sunucu görüntüsü gelince; ana akıştan (bütçe veya giderler) önbellekten belge içeren görüntü gelirse beklemeden. Henüz görüntü vermemiş akış boş sayılır. P-5.8'deki bölüm kuralları (PlanViewModel) bunun için kullanılabilir.
- İçerik, düğün belgesi (önbellekten de olabilir) ve bütçe verisi birlikte hazır olunca gösterilir; böylece düğmeler ve arşiv notu sonradan belirip içeriği kaydırmaz. O zamana kadar yükleniyor görünür: 110 dp ve 150 dp iki yer tutucu (köşe 16, 10 dp aralık); anlamsal etiket "Bütçe yükleniyor".
- Bütçe verisinin 10 saniyesi, hata metinleri ve Tekrar dene O-4'teki gibidir; {Ad} "Bütçe". Hata, P-5.8'deki bölüm hata kartı biçiminde (PlanSectionCard'ın hata görünümü) tek kartta görünür. Bu Tekrar dene yalnız bütçe ve gider aboneliklerini yeniden başlatır; düğün belgesinin hatası O-4'teki sayfa hatasıdır.
- Arşivliyse en üstte InfoNote (archive_outlined) "Bu düğün arşivlendi. Bütçe yalnız görüntülenebilir." ve 10 dp altında içerik. Arşivli düğünde süzgeç kullanılabilir (yalnız görüntülemedir).
- Durumlar (s = budgetSummaryOf, k = categoryBreakdownOf, g = sortedExpenses; boş = g boş):
  - Boş ve hedef yok:
    - ortada kumbara; 16 dp altında "Henüz gider yok" (Android serif 19 sp, burgundy); 6 dp altında "Hedefini belirle; harcamaları ekledikçe paranın nereye gittiğini burada gör." (13 sp, #6B6266, ortalı);
    - yazılabiliyorsa 16 dp altında tam genişlikte "Hedef belirle" birincil düğmesi (PrimaryButton, track_changes) ve 8 dp altında ortalı, içerik genişliğinde "Gider ekle" çerçeveli düğmesi (SecondaryButton, add); Gider ekle yüzen düğmesi bu durumda yoktur;
    - arşivliyse metin "Bu düğün için gider kaydedilmedi." ve düğme yok.
  - Diğer durumlarda (yalnız bekleyen giderler olsa da) sırasıyla özet kartı, kategori kartı (k boş değilse), liste başlığı ve gider kartı (g boş değilse); yazılabiliyorsa Gider ekle yüzen düğmesi.
- Özet kartı: O-6 biçiminde ayrı bir kart (PlanCard başlık satırı istediği için kullanılmaz; dokunulamaz); başlık satırı yerine solda "Harcanan" (13 sp, #6B6266), sağda yazılabiliyorsa ve hedef varsa "Hedefi değiştir" metin düğmesi (edit_outlined 16 dp, 12 sp orta kalınlık burgundy, dokunma alanı 48 dp). Gövde P-6.5'teki BudgetSummaryBody(s, zeroWhenNoTarget: true)'dir; böylece hedef yokken "{harcanan} harcandı" ve "Hedef belirlenmediği için oran gösterilmez." görünür. Hedef yok ve yazılabiliyorsa gövdenin 10 dp altında "Hedef belirle" çerçeveli düğmesi (FirstStepButton, track_changes). Bütçe belgesinde bekleyen yazma varsa (hedef kaydediliyor) gövdenin 8 dp altında bekleme etiketi. Kartın anlamsal etiketi P-5.9'daki Bütçe etiketinin "Bütçe, " öneki olmadan hâlidir.
- Hedef var, gider yok: özet "0 ₺ / {hedef}", çubuk boş, "%0 harcandı"; altında beyaz kartta "Henüz gider yok. İlk giderini ekleyerek başla." (13 sp, #6B6266; arşivde "Henüz gider yok.").
- Liste başlığı: "Giderler" (14 sp orta kalınlık) ve " · {g'nin sayısı}" (#6B6266); süzgeç varken sayı yerine süzgeç etiketi.
- Süzgeç: kategori satırına dokunmak o kategoriyi seçer; aynı satıra veya süzgeç etiketine dokunmak kaldırır. Süzgeç varken listede yalnız o kategorinin giderleri (bekleyenler dahil) görünür. Süzgeç sayfaya özeldir, kaydedilmez; seçili kategorinin onaylı gideri kalmazsa süzgeç kalkar.
- Gider satırına dokunmak (yazılabiliyorsa) S09'u düzenleme için açar; Gider ekle S09'u yeni gider için açar; Hedef belirle ve Hedefi değiştir P-6.7'deki kutuyu açar.
- S09'dan dönünce S08 yeniden yüklenmez; canlı akış değişikliği gösterir (docs/02 "S08 yenilenir").
```

<a id="p-67"></a>

### P-6.7 — Hedef kutusu

```text
- showDialog ile AlertDialog; başlık "Bütçe hedefi".
- İçerik: varsa ErrorBox; tutar alanı (AccountField, etiket "Hedef tutarı", track_changes simgesi, suffixText "₺", klavye TextInputType.numberWithOptions(decimal: true)); hedef varsa ilk değeri moneyInput(hedef); altında "Düğün için harcamayı planladığın toplam tutar. İstediğin zaman değiştirebilirsin." (12 sp, #6B6266).
- Kutu barrierDismissible: false ile açılır. İşlem sürerken geri tuşu da kutuyu kapatmaz (PopScope) ve iki düğme devre dışıdır (O-5); işlem yokken geri tuşu Vazgeç gibidir.
- Düğmeler: "Vazgeç" ve "Kaydet" (metin düğmeleri, burgundy).
- Kaydet'te parseMoney; hata alanın altında:
  - empty "Tutarı yaz.";
  - invalid "Tutarı 1.250 veya 1.250,50 biçiminde yaz.";
  - zero "Tutar 0'dan büyük olmalı.";
  - tooLarge "Tutar en fazla 100.000.000 ₺ olabilir."
- Hata ilk Kaydet'ten sonra yazdıkça güncellenir.
- Geçerliyse setTarget; Kaydet "Kaydediliyor" olur. Sunucu onayında veya 10 saniyede kutu kapanır (O-5). Hata olursa kutu açık kalır ve ErrorBox'ta O-5'teki metin görünür.
```

<a id="p-68"></a>

### P-6.8 — S09 Gider formu ve silme

```text
- lib/features/budget/presentation/expense_form_screen.dart (ve gerekiyorsa expense_form_view_model.dart).
- Başlık yeni giderde "Gider ekle", düzenlemede "Gideri düzenle"; solda close düğmesi (anlamsal etiket "Kapat") kaydetmeden kapatır. İşlem sürerken close düğmesi devre dışıdır ve geri tuşu sayfayı kapatmaz (PopScope).
- Sayfa düğün belgesini EventRepository.watch(eventId) ile O-4'teki kurallarla dinler. İlk belge veya sonraki bir belge arşivliyse sayfa kapanır ve S08'e dönülür.
- AccountScaffold'un olağan 24 dp kenar boşluğu kullanılır; form kartı (FormCard) yoktur, alanlar sayfanın üzerindedir (taslaktaki gibi). Gruplar arasında 14 dp dikey boşluk vardır. Sırasıyla:
  - varsa ErrorBox (O-5'teki hata kutusu bu formda en üsttedir);
  - "Kategori" etiketi (12 sp orta kalınlık, burgundy), 6 dp altında 4 sütunlu ızgara, aralar 6 dp: sekiz kategori kutusu (en az 56 dp, köşe 12 dp, 1 dp #ECE3E6 çizgi, beyaz; ortada 20 dp simge ve altında ad 11,5 sp); seçili kutu burgundy zemin, beyaz simge ve metin; anlamsal olarak tek seçimli grup, etiket "{Kategori}" ve seçili durumu;
  - kategori seçilmeden gönderilirse ızgaranın 4 dp altında "Kategori seç." (12 sp, error);
  - tutar alanı: AccountField, kendi etiketi "Tutar", payments_outlined, suffixText "₺", P-6.7'deki klavye ve hata metinleri;
  - not alanı: AccountField, kendi etiketi "Not (isteğe bağlı)", notes_outlined, maxLines 3, maxLength 200, showCounter true ("{n}/200");
  - 18 dp altında "Kaydet" birincil düğmesi;
  - 10 dp altında "Tutar 0'dan büyük olmalı; kuruş yazılabilir (1.234,50)." (12 sp, #6B6266, ortalı);
  - düzenlemede 6 dp altında ortalı "Gideri sil" metin düğmesi (delete_outline, error rengi, 48 dp).
- Alan hataları ilk gönderimde çıkar, sonra yazdıkça güncellenir (P-4.9).
- Yeni gider:
  - sayfa açılınca newExpenseId bir kez alınır; hata sonrası yeniden gönderimde aynı kimlik kullanılır;
  - Kaydet'te Expense(id, eventId, category, kurus, kırpılmış not; boşsa not yok) ile saveExpense.
- Düzenleme:
  - sayfa watchExpenses ile gideri kimliğinden bulur; bulunana kadar alanlar yerine 200 dp yer tutucu (köşe 16) görünür, anlamsal etiket "Gider yükleniyor";
  - gideri içeren önbellek görüntüsü beklemeden kullanılır (O-4);
  - sunucu görüntüsünde gider yoksa (silinmiş) veya 10 saniyede bulunamazsa sayfa kapanır ve S08'e dönülür;
  - gider bulunmadan akış hata verirse yer tutucunun yerinde O-4'teki hata metni ({Ad} "Gider") ve Tekrar dene görünür; gider bulunduktan sonraki akış hataları formu değiştirmez;
  - alanlar giderin değerleriyle bir kez dolar; sonraki görüntüler kullanıcının yazdıklarını değiştirmez;
  - Kaydet yalnız kategori, tutar (kuruş olarak) veya kırpılmış not giderin son değerinden farklıysa etkindir;
  - not silinirse alan Firestore'dan kaldırılır (set belgenin tamamını yazar).
- Kaydet'te O-5: "Kaydediliyor", bütün düğmeler devre dışı, alanlar düzenlenebilir; sunucu onayında veya 10 saniyede sayfa kapanır ve S08'e dönülür; hata olursa sayfa açık kalır.
- Silme (P06'da eklenen kural): confirmDialog başlık "Gideri sil?", metin "“{expenseTitle}” ({formatMoney(tutar)}) silinecek. Bu işlem geri alınamaz.", onay "Sil", confirmColor error #A32D2D. Onaylanınca deleteExpense; "Gideri sil" düğmesi "Siliniyor" olur ve bütün düğmeler devre dışıdır; sunucu onayında veya 10 saniyede sayfa kapanır; hata ErrorBox'ta.
- SnackBar kullanılmaz; S08'deki değişiklik onay ve bekleme etiketiyle anlaşılır.
```

<a id="p-69"></a>

### P-6.9 — Testler

```text
- O-8 geçerlidir. test/plan/fakes.dart'taki FakeBudgetRepository'ye yazma yöntemleri eklenir:
  - her yazma çağrısı kaydedilir ve testin elle bitirdiği bir Completer döner: ack() onaylar, fail(DataFailure) hatayla bitirir; bitirilmeyen yazma bekler;
  - okuma akışları P05'teki Feed'leri kullanmaya devam eder; yazmanın akışa yansıması testin emit ettiği görüntüyle sağlanır (ör. bekleyen gideri hasPendingWrites true ile, onaydan sonra false ile emit etmek). Depo kendi durumunu tutmaz; P05'teki initial davranışı değişmez.
- test/budget/budget_rules_test.dart:
  - parseMoney: P-6.1'deki örnekler, boşluklu giriş, U+00A0, "100.000.000" kabul (10000000000), "100.000.000,01" ve "1000000000" tooLarge, 40 rakamlı girişin hata vermeden tooLarge olması, "0" ve "0,00" zero, ",5" ve "1." invalid;
  - moneyInput; categoryLabel; expenseTitle;
  - categoryBreakdownOf: P-6.1'deki örnek, bekleyen giderin katılmaması, eşitlikte etiket sırası, sıfır kategorinin olmaması;
  - sortedExpenses: tutar, başlık ve kimlik sırası.
- test/budget/budget_screen_test.dart:
  - pumpApp'e links: defaultPlanLinks verilerek S07'deki Bütçe kartının gerçek rakamları göstermesi ve dokununca rolün yolunda S08'in açılması (çift ve organizatör); rol yokken açıcının bir şey yapmaması;
  - yer tutucu, önbellek kuralı, düğün belgesi gelmeden içeriğin gösterilmemesi, 10 saniye, üç hata metni, Tekrar dene'nin yalnız bütçe aboneliklerini yeniden kurması; düğün belgesinde network hatasında "Düğün yüklenemedi." görünümü (O-4);
  - boş ve hedefsiz görünüm, düğmeleri; arşivde düğmesiz metin;
  - hedef var gider yok; hedef yok gider var; hedef yok ve yalnız bekleyen gider ("0 ₺ harcandı"); %62; aşım; hedef kaydedilirken özet kartındaki bekleme etiketi;
  - kategori kartı sırası ve yüzdeleri; ipucu metninin koşulu;
  - süzgeç: seçme, aynı satırla ve etiketle kaldırma, seçili kategorinin onaylı gideri kalmayınca kalkması;
  - bekleyen gider: listede etiketle görünmesi, toplamlara ve halkaya katılmaması;
  - organizatörde düğmelerin ve düzenlemenin çiftle aynı olması;
  - arşivde not, yüzen düğme, Hedefi değiştir ve satır oku yok; satırlar dokunulamaz;
  - düğün belgesi permission-denied ve "belge yok" ile kapanma;
  - hedef kutusu: dört hata metni, ilk değer, onay ve 10 saniyede kapanma, hata kutusu, işlem sürerken dışına dokunmanın ve geri tuşunun kutuyu kapatmaması;
  - SnackBar bulunmaması.
- test/budget/expense_form_test.dart:
  - Kategori seç hatası, tutar hataları, not sayacı ve 200 sınırı;
  - yeni giderde tek kimlik ve yeniden gönderimde aynı kimlik;
  - kırpılmış not, boş notun yazılmaması;
  - onay ve 10 saniyede S08'e dönüş; yazma hatasında girilenlerin korunması;
  - düzenlemede ilk değerler, Kaydet'in yalnız değişiklikte etkin olması, notun kaldırılması;
  - gider silinince ve 10 saniyede bulunamayınca sayfanın kapanması;
  - silme onayı: Vazgeç'te silinmemesi, Sil'de deleteExpense ve dönüş, hata;
  - işlem sürerken bütün düğmelerin (close, Kaydet, Gideri sil) devre dışı olması, alanların düzenlenebilir kalması ve iki hızlı dokunuşta deponun bir kez çağrılması;
  - düzenlemede önbellekten gelen giderle hemen dolma ve gider bulunmadan gelen akış hatasında hata metni;
  - arşivli belgede sayfanın kapanması; düğün belgesinde network hatasında "Düğün yüklenemedi." görünümü.
- test/budget/layout_test.dart (O-6): S08 dolu, boş, hedefsiz, aşım, süzgeçli, bekleyen, hata, yükleniyor, arşivli; S09 yeni, düzenleme, hatalı; hedef kutusu; ölçü ve renkler (halka 96 dp ve 14 dp, kategori satırı 48 dp, kategori renkleri, gider satırı 56 dp, yüzen düğme 56 dp, süzgeç etiketi zemini #652E42); 360 dp ve 1,3 ölçekte "100.000.000 ₺" tutarlı kategori satırının taşmaması.
- test/budget/motion_test.dart (O-7): 650 ms; 60 ms aralık; halkanın 400 ms'de dolması; kumbarada paranın ve yıldızların zamanları, boş görünüm geç geldiğinde de baştan oynaması ve ikinci kez oynamaması; süzgeçte animasyon olmaması; disableAnimations.
- test/budget/piggy_test.dart: altın görüntüler test/goldens/piggy_bank.png (son kare, para yok) ve piggy_bank_coin.png (para düşmeye başlamadan önceki kare), 520×400; ilk üretimde taslaktaki çizimle gözle karşılaştırılır, farklar kayda yazılır. Halka grafiğin üç durumu (tek dilim, yedi dilim, süzgeçli) için altın görüntüler test/goldens/donut_{one,seven,filtered}.png (192×192).
- test/events/router_test.dart'a eklenir: P-6.4'teki izinli ve yönlenen yollar; S07 → S08 → S09 yığını ve geri tuşu; açıkken rol değişimi.
- Kural testleri: firebase/tests/budget.test.mjs (O-8'deki bütün olumlu ve olumsuz durumlar):
  - bütçe: create ve update kabul, delete ve list ret, targetKurus dışında alan, 0, 10000000001, ondalık ve metin tutar reddi;
  - gider: create, update ve delete kabul; eventId değiştirme, olmayan düğün, bilinmeyen kategori, 0 ve sınır dışı tutar, boş, 201 karakterlik ve kırpılmamış not, fazla alan reddi;
  - arşivli düğünde bütçe ve giderde bütün yazmaların reddi.
- Değişen önceki testler (yalnız bunlar):
  - firebase/tests/plan.test.mjs: koleksiyonlar üzerinde dönen ortak döngüdeki "sahip ve organizatör oluşturamaz, güncelleyemez, silemez" testi expenses için atlanır, guests, rsvps, tables ve tasks için kalır; AC-5.2 budgets bloğundaki yazma reddi testi kaldırılır. Bu beklentilerin yerini budget.test.mjs alır;
  - test/plan/fakes.dart: sahte BudgetRepository'ye yazma yöntemleri eklenir; P05 testlerinin davranışı değişmez.
- P05 testleri pumpApp'te boş bölüm haritasıyla (veya FakeLinks ile) çalışmaya devam eder ve değişmeden geçer. plan_sections.dart ve plan_widgets.dart'taki parça çıkarma P05'in layout, motion ve ekran testlerini değiştirmez; test/account/fakes.dart ve test/plan/plan_helpers.dart değişmez.
```

<a id="p-610"></a>

### P-6.10 — Doğrulama ve kayıt

```text
- O-9 geçerlidir.
- Emülatörde iki test hesabı (çift ve organizatör) ve atanmış bir düğün kullanılır. Senaryolar:
- 1. Çift: S07'de Bütçe kartı "Bütçe hedefi belirlenmedi." ve "Hedef belirle" gösterir (artık "Yakında" değil) → karta dokun → S08 boş görünüm; kumbaraya para bir kez düşer.
- 2. Hedef belirle → 300.000 → S08'de "0 ₺ / 300.000 ₺"; S07'ye dönünce aynı rakamlar.
- 3. Gider ekle → Fotoğraf, 28.000, not → S08'e dönülür; özet, halka ve liste güncellenir.
- 4. Farklı kategorilerde üç gider daha → halka sırası; bir kategoriye dokun → liste süzülür; etiketteki ✕ süzgeci kaldırır.
- 5. Bir gideri düzenle (tutar) → toplam değişir; bir gideri sil (onayla) → toplamdan düşer.
- 6. Hedefi harcananın altına indir → kırmızı aşım satırı.
- 7. Organizatör: S21 → S07 → S08 → bir gider ekler; çiftin S08'inde görünür.
- 8. Çift düğünü arşivler → S08'de arşiv notu; yüzen düğme ve düzenleme yok.
- 9. adb reverse --remove-all ile bağlantıyı kes → gider ekle → 10 saniye sonra S08'e dönülür, gider bekleme etiketiyle görünür, toplam artmaz → yönlendirme yeniden kurulunca etiket kalkar, toplam artar.
- 10. Kullanıcı "Animasyonları kaldır" ayarını açarsa S08 hareketsiz açılır; istemezse "yapılmadı" yazılır.
- Ekran görüntüleri: docs/ekranlar/P06-S08.png (dolu), P06-S08-bos.png (kumbara), P06-S09.png (form).
```

<a id="p-611"></a>

### P-6.11 — Canlı kurallar (onaya bağlı)

```text
- O-10 geçerlidir.
- Kurallar yüklenmezse canlı uygulamada S07'nin Bütçe kartı "Bütçe yüklenemedi. Bu bölümü görme yetkin yok." gösterir ve S08 çalışmaz, çünkü canlıdaki kurallar P04'tekilerdir. Bu durum kullanıcıya onay istenirken söylenir.
- Yüklenen dosya P05 okuma kurallarını ve P06 yazma kurallarını birlikte içerir; P-5.12 bununla karşılanmış olur ve kayıtta böyle yazılır.
- Kullanıcı kendi hesabıyla hedef ve bir gider ekleyip siler.
```

<a id="p-612"></a>

### P-6.12 — Görünüm iyileştirmesi: özet kartı, büyük halka, renkli simgeler

Kod kaydedilmeden önce kullanıcı ekran görüntülerine baktı ve görünümün daha güzel olmasını istedi. Onaylanan [görünüm taslağı](../docs/ekranlar/P06-gorunum-taslak.png). P-6.1–P-6.11 değişmez; bu prompt onlardan sonra uygulanır ve çeliştiği yerde geçerlidir. Davranış, metinler, yetki, veri ve hareket sırası değişmez.

```text
- O-6 ve O-7 geçerlidir. O-6'daki kart kuralının tek istisnası aşağıdaki S08 özet kartıdır.
- Palette'e eklenen renkler (P-6.12): heroTop #7A3A52 ve heroBottom #4F2234; yalnız S08 özet kartının zemininde kullanılır. Başka yeni renk yoktur.
- S08 özet kartı (SummaryHero, lib/features/budget/presentation/widgets/):
  - zemin sol üstten sağ alta doğrusal geçiş: heroTop (0), burgundy (0,55), heroBottom (1); köşe 20 dp; çizgisiz; gölge burgundy %28, bulanıklık 20 dp, 8 dp aşağı; iç boşluk 16 dp;
  - sağ üstte süs parıltısı: merkezi kartın sağ üst köşesinden 45 dp sola ve 35 dp aşağıda, yarıçapı 85 dp, gold %35'ten %0'a radyal geçiş; kartın içine kırpılır; anlamsal ağaçta yoktur;
  - metinler P-6.6'daki gibidir (PlanTexts ve budgetSummaryLabel); renkler: "Harcanan" beyaz %85, büyük rakam beyaz (Android serif 28 sp), "/ {hedef}" ve "harcandı" eki beyaz %75 (13 sp), yüzde satırı beyaz (12 sp);
  - kalan tutar etiketi: zemin beyaz %18, köşe 10 dp, iç boşluk 3×9 dp, beyaz 12 sp orta kalınlık;
  - çubuk: 8 dp, köşe 4 dp, zemin beyaz %18, dolgu catInvitation'dan gold'a yatay geçiş; GrowOnce ile P-6.5'teki gibi dolar;
  - aşımda büyük rakam, uyarı simgesi, aşım metni, yüzde ve çubuk dolgusu lateLine #EBC9C9 olur;
  - "Hedefi değiştir": hap biçiminde, zemin beyaz %16, köşe 20 dp, iç boşluk 6×11 dp, edit_outlined 15 dp ve 12 sp orta kalınlık beyaz metin; dokunma alanı 48 dp;
  - hedef yokken "Hedef belirle": beyaz zeminli, burgundy metinli ve simgeli (track_changes), çizgisiz, 48 dp hap düğme;
  - bekleme etiketi P-6.6'daki gibidir;
  - kartın anlamsal etiketi P-6.6'daki gibidir; S07'nin Bütçe kartı ve BudgetSummaryBody değişmez.
  - Karşıtlık: kart üzerindeki her metnin heroTop zemine karşıtlığı en az 4,5:1'dir.
- Kategori kartı:
  - kartın iç genişliği MediaQuery.textScalerOf(context).scale(300) dp'den genişse: halka ortada 140×140 dp, halka kalınlığı 18 dp; ortadaki metinler 92 dp genişliğe sığdırılır, "Toplam" 11 sp, tutar Android serif 18 sp; 12 dp altında kategori satırları iki sütunda, satır satır sırayla (1. sol, 2. sağ, 3. sol…), sütunlar arası 12 dp;
  - daha darsa P-6.5'teki yan yana düzen (96 dp halka, sağda tek sütun) aynen kalır;
  - DonutChart'a isteğe bağlı size (varsayılan 96) ve ring (varsayılan 14) eklenir; varsayılanlarla çizim ve altın görüntüler aynıdır.
  - Kategori satırının ölçüleri, seçimi ve anlamsal etiketi P-6.5'teki gibidir.
- Gider satırı: 20 dp fieldIcon simgesi yerine 36×36 dp, köşe 12 dp kutu; zemin kategori rengi %13, içinde 20 dp kategori renginde simge. Diğer ölçüler P-6.5'teki gibidir; bekleme etiketi kutunun hizasından başlar.
- Boş görünüm: kumbaranın arkasında, ortası kumbaranın ortasında 220 dp çaplı daire; noteBox'tan (%0–%55) ivory'nin saydamına (%72) radyal geçiş. Yerleşimi değiştirmez (taşar, kırpılmaz); kumbara çizimi ve altın görüntüleri değişmez; anlamsal ağaçta yoktur.
- S09 kategori kutuları: simge 32×32 dp, köşe 10 dp kutuda, zemin kategori rengi %13, simge 18 dp kategori renginde. Seçili kutu: zemin selectedBox #FBF4F6, 2 dp burgundy çerçeve, ad orta kalınlık ink. Seçili olmayan: beyaz zemin, 1 dp cardLine. Ölçüler ve anlamsal etiketler P-6.8'deki gibidir.
- S09 tutar alanı: girilen metin Android serif 24 sp ink. Bunun için AccountField'a isteğe bağlı style (TextStyle?) eklenir; verilmezse görünüm aynıdır.
- Taslakla bilinen farklar: kategori satırları 48 dp olduğu için (O-6) iki sütunlu bölüm taslaktakinden uzundur; tutar alanında payments_outlined simgesi kalır; yüzen düğme 56 dp'dir.
- Testler: layout_test'te yeni ölçüler ve renkler, iki düzen arasındaki geçiş (360 ve 412 dp, 1,0 ve 1,3), karşıtlık hesabı; piggy_test'e büyük halka için test/goldens/donut_large.png; P-6.5'e göre değişen P06 test beklentileri yenisiyle değiştirilir. P05 testleri değişmeden geçer.
```

<a id="p-613"></a>

### P-6.13 — Düzeltme: iki sütunlu kategori satırı

P-6.12 uygulanırken ölçüldü: sayfa kenar boşluğu 24 dp ve kart iç boşluğu 12 dp olduğundan 412 dp'de kartın iç genişliği 340 dp, bir sütun 164 dp'dir. P-6.5'teki tek satırlı kategori satırında ada ve tutara birlikte yalnız 92 dp kalır; "Fotoğraf" ve "32.000 ₺" sığmaz ve ad kısaltılır. P-6.12'nin yalnız iki sütunlu düzendeki satırı şöyle olur; diğer her şey P-6.12'deki gibidir.

```text
- İki sütunlu düzende kategori satırı iki satırlıdır:
  - en az 48 dp; köşe 8 dp InkWell; iç boşluk yatay 6 dp, dikey 6 dp;
  - 1. satır: 10×10 dp köşesi 3 dp renk kutusu, 6 dp sonra ad (13 sp, tek satır, taşan "…");
  - 2. satır: 16 dp girintiyle tutar (13 sp orta kalınlık, tek satır; sığmazsa FittedBox(scaleDown) ile küçülür), 6 dp sonra yüzde (12 sp, #6B6266);
  - seçili ve soluk görünüm, dokunma ve anlamsal etiket P-6.5'teki gibidir.
- Yan yana düzende (dar ekran veya büyük metin) satır P-6.5'teki gibi tek satırlıdır.
- layout_test: 412 dp ve 1,0 ölçekte iki sütunlu düzende yedi kategorinin adı kısaltılmadan görünür; 360 dp'de ve 412 dp 1,3 ölçekte yan yana düzen kullanılır.
```

## Teknik gereksinimler ve iş kuralları

- **Yetki:** Bütçe hedefini ve giderleri düğünün sahibi ve atanmış organizatörü yazar; başka kimse yazamaz. Bütçe belgesi silinmez. Arşivli düğünde bütün yazmalar kapalıdır.
- **Tutarlar:** Tutar tam sayı kuruştur, 1 ile 10.000.000.000 arasındadır (100.000.000 ₺). Girişte binlik ayraç nokta, ondalık ayraç virgüldür.
- **Hesap:** Toplam ve kategori dağılımı yalnız sunucuda onaylanmış giderleri toplar. Boş hedefte oran hesaplanmaz. İnternet yokken kaydedilen gider listede bekleme etiketiyle görünür ama toplamı artırmaz (docs/02).
- **Not:** Not isteğe bağlıdır; kırpılır, 1–200 karakterdir, boşsa yazılmaz.
- **S07:** Davranışı ve görünümü değişmez; bölüm haritasına budget satırı eklenir ve yalnız P-6.5'te sayılan iki parça ortak kullanıma açılır.
- Ortak kurallar O-1–O-10 bu modülün bütün promptlarında geçerlidir.

## Kabul Kriterleri

- **AC-6.1** (P-6.1 · budget_rules_test'i çalıştır): Tutar girişi, kategori adları, kategori dağılımı ve sıralama beklenen sonucu verir. Bekleyen gider dağılıma girmez.
- **AC-6.2** (P-6.2 · Kodu incele, budget_screen_test ve expense_form_test'i çalıştır): Dört yazma yöntemi BudgetRepository'dedir; Firestore yalnız data katmanındadır; hatalar DataException'a çevrilir.
- **AC-6.3** (P-6.3 · npm test): Sahip ve atanmış organizatör bütçe ve gider yazar; diğer herkes ve arşivli düğün reddedilir; geçersiz alanlar ve eventId değişikliği reddedilir; bütçe silinemez. P02–P05 kural testleri yalnız P-6.9'da sayılan değişiklikle geçer.
- **AC-6.4** (P-6.4 · router_test ve budget_screen_test'i çalıştır): S07'deki Bütçe kartı açılır ve S08'i rolün yolunda açar; yeni yollar yalnız ilgili role izinlidir; diğer üç bölüm "Yakında" kalır.
- **AC-6.5** (P-6.5 · layout_test, motion_test ve piggy_test'i çalıştır; P05 testlerini çalıştır): Önceki parçalarda yalnız P-6.5'te sayılan değişiklikler vardır ve S07'nin çıktısı aynıdır. Ölçüler ve renkler promptlardaki gibidir; altın görüntüler eşleşir; açılış 650 ms içinde biter; animasyon azaltmada ilk kare son hâldir; süs öğeleri anlamsal ağaçta yoktur.
- **AC-6.6** (P-6.6 · budget_screen_test'i çalıştır): Bütün S08 durumları, süzgeç, bekleme etiketi, arşiv ve hata kuralları doğrudur; organizatör çiftle aynı işlemleri görür.
- **AC-6.7** (P-6.7 · budget_screen_test'i çalıştır): Hedef kutusunun hata metinleri, ilk değeri, onay ve süre aşımı doğrudur.
- **AC-6.8** (P-6.8 · expense_form_test'i çalıştır): Ekleme, düzenleme ve silme onay, süre aşımı ve hata kurallarıyla çalışır; yeni gider tek kimlik kullanır; Kaydet yalnız değişiklikte etkindir.
- **AC-6.9** (P-6.9 · flutter test ve npm test): Bütün testler geçer. Önceki testlerde yalnız P-6.9'da sayılan değişiklikler vardır ve kayıtta listelenmiştir.
- **AC-6.10** (P-6.10 · Kaydı ve ekran görüntülerini incele): Analiz temiz; APK imzası projedeki anahtarla aynı; on senaryonun sonucu ayrı yazılmış; taslakla farklar listelenmiş; yapılmayanlar belirtilmiş; kayıtta proje kimliği yok.
- **AC-6.11** (P-6.11 · Kaydı incele): Onay varsa yalnız Firestore kuralları yüklenmiş ve kullanıcı denemesi yazılmış; onay yoksa "yapılmadı" yazılmış.
- **AC-6.12** (P-6.12 · layout_test, piggy_test ve budget_screen_test'i çalıştır; P05 testlerini çalıştır; ekran görüntülerini taslakla karşılaştır): Özet kartı, kategori kartının iki düzeni, gider simgeleri, boş görünüm halesi ve S09 kutuları promptta yazılan ölçü ve renklerdedir; özet kartındaki metinlerin karşıtlığı en az 4,5:1'dir; 360 ve 412 dp, 1,0 ve 1,3 ölçekte taşma yoktur; varsayılan halka ve kumbara altın görüntüleri değişmemiştir; S07'nin çıktısı ve P05 testleri aynıdır.
- **AC-6.13** (P-6.13 · layout_test'i çalıştır): 412 dp ve 1,0 ölçekte iki sütunlu düzende kategori adları kısaltılmadan görünür ve satırlar en az 48 dp'dir; 360 dp'de ve 1,3 ölçekte yan yana düzen kullanılır.

## Kapsam Dışı

- Gider tarihi, ödeme durumu ve fatura (veri modelinde yok; eklenmesi docs/04 değişikliği ister).
- Ödemelerin giderle ilişkisi (P13; docs/04 "ödeme kaydını ikinci kez gider sayma").
- Kategori ekleme veya adlandırma; kategori başına hedef; birden çok bütçe veya para birimi.
- Dışa aktarma, grafik geçmişi, bildirimler, Cloud Functions ve sunucu sayaçları.
- Davetliler (P07), masa düzeni (P08), görevler (P09) ve onların boş ekran çizimleri.
- Organizatörle iletişim bağlantısı (P10 notu).
- Karanlık tema, iOS ve web.

## Çıktılar

Planlanan yollar: `lib/core/theme.dart`, `lib/app/router.dart`, `lib/features/account/presentation/widgets/account_widgets.dart`, `lib/features/plan/presentation/widgets/plan_sections.dart`, `lib/features/plan/presentation/widgets/plan_widgets.dart`, `lib/features/budget/domain/budget_rules.dart`, `lib/features/budget/domain/budget_repository.dart`, `lib/features/budget/data/firestore_budget_repository.dart`, `lib/features/budget/presentation/`, `lib/features/plan/presentation/plan_links.dart`, `firebase/firestore.rules`, `firebase/tests/budget.test.mjs`, `firebase/tests/plan.test.mjs`, `test/budget/`, `test/plan/fakes.dart`, `test/events/router_test.dart`, `test/goldens/piggy_bank.png`, `test/goldens/piggy_bank_coin.png`, `test/goldens/donut_*.png`, `docs/ekranlar/P06-S08.png`, `docs/ekranlar/P06-S08-bos.png`, `docs/ekranlar/P06-S09.png`.

P-6.12 ile eklenenler: planla birlikte `docs/ekranlar/P06-gorunum-taslak.png`; uygulamayla `test/goldens/donut_large.png`.

Planla birlikte kaydedilenler: `prompts/00-ortak-kurallar.md`, `prompts/README.md`, `docs/ekranlar/P06-taslak.png`, `docs/ekranlar/P06-taslak.html`, `docs/ekranlar/P06-acilis.gif`.

Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.
