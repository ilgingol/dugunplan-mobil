# P07 — Davetliler: S10 ve S11

**Amaç:** S07'deki Katılım bölümünü aç. [S10 Davetliler](../docs/02-functional-requirements.md) ekranı davetlileri, yanıt dağılımını, ada göre aramayı ve yanıta göre süzmeyi gösterir; yanıt listeden tek dokunuşla güncellenir. [S11 Davetli formu](../docs/02-functional-requirements.md) davetli ekler, düzenler ve siler. guests ve rsvps için yazma kurallarını ve yazma yöntemlerini ekle. Davetliye isteğe bağlı taraf (Gelin tarafı, Damat tarafı, Ortak) bilgisi ekle.

**Bağlam:**

- P06 tamamlandı; kod, telefon denemesi ve canlı kurallar bitti, uzak depoya henüz gönderilmedi. 1126 Dart ve 161 kural testi (1 bilerek atlanan) geçiyor. Önce şunları oku:
  - [ortak kurallar](00-ortak-kurallar.md) (O-1–O-10); bu dosyadaki her prompt onlarla birlikte uygulanır;
  - [çalışma kuralları](../AGENTS.md), docs/01–06 ve [rehber](README.md);
  - [P05](05-plan-ozeti.md): P-5.3 (attendanceOf), P-5.4 (bölüm haritası), P-5.6 (renkler, StackedBar, hareket) ve P-5.9 (Katılım kartı);
  - [P06](06-butce.md): yazma yöntemlerinin, kuralların, yönlendirmenin, S08 ve S09'un kuruluşu bu modülde aynı biçimde tekrarlanır; P-6.12'deki SummaryHero ve hale.
- **Taslak:**
  - Görünüm kullanıcıyla iki sürümde belirlendi ve onaylandı: [P07 ekran taslağı](../docs/ekranlar/P07-taslak.png) ve boş ekrandaki zarfın hareketi [P07-zarf.gif](../docs/ekranlar/P07-zarf.gif). O-2 geçerlidir. Taslağın tarayıcı dosyası yerel yazı tipi ve dosya yolları içerdiği için kaydedilmez (P-6.12'deki gibi).
  - İkinci sürümde kullanıcının onayıyla eklenenler: taraf seçimi, listede harf başlıkları, aynı ad uyarısı ve "Kaydet ve yenisini ekle".
  - Zarf çiziminin geometrisi P-7.5'te koordinatlarıyla yazılıdır; bu planın parçasıdır.
  - Taslakla bilinen farklar; P-7.10 karşılaştırmasında beklenen farklar olarak yazılır:
    - kartların köşesi O-6'daki 16 dp'dir (taslakta 22);
    - telefon ipucu docs/04'teki kurala göredir: "başta + olabilir, 10–15 rakam" (taslakta "05 ile başlayan 11 rakam" yazıyordu);
    - harf başlıkları dueText #8A5A1E rengindedir (taslaktaki altın renk beyaz zeminde 4,5:1 karşıtlığı vermez);
    - arama sonucu sayısı ayrı satırda değil, liste başlığının sağındadır (P-7.6);
    - yanıt penceresinde tutma çizgisi yoktur, çünkü pencere sürüklenerek kapatılmaz (P-7.7);
    - silme onayı ekranın ortasında açılan olağan AlertDialog'dur (confirmDialog);
    - boş ekrandaki zarfın son hâlinde açık kapak kartın arkasında görünür (GIF'in son karesi; taslaktaki durağan resimde kapak çizilmemişti);
    - taslağın arama örneğindeki kısaltılmış özet kartı yoktur; özet kartı her durumda tam hâliyle görünür;
    - ad alanının sayacı ("{n}/80") her zaman görünür; "Her kişiyi ayrı ekle…" ipucu yalnız yeni davetlide vardır;
    - simgeler Material karşılıklarıdır; yüzen düğme Material 3'ün 56 dp yüksekliğindedir.
- **Taraf bilgisi (veri modeli değişikliği):** Kullanıcı taslak sırasında davetliye isteğe bağlı taraf bilgisinin eklenmesini seçti; Türk düğünlerinde yaygındır ve P08'de masa yerleştirirken kullanılabilir. docs/04'teki guests satırına side? alanı eklenir. O-1 gereği P02'deki Guest modeli bu gerekçeyle değişir (P-7.1). Başka model değişmez.
- **Bir kişi bir kayıt (docs/02, S11):** Her davetli tek kişidir; aile için her kişi ayrı eklenir. Kişi sayısı alanı yoktur; P08'de her kayıt bir sandalyedir.
- **Organizatörün yetkisi:** [docs/06](../docs/06-authentication-authorization.md) işlem matrisine göre çift ve atanmış organizatör davetliyi ve yanıtı oluşturur, okur, günceller, siler (CRUD). S10 ve S11 iki rolde aynıdır. Arşivli düğünde ikisi de yalnız görüntüler.
- **S07'nin davranışı ve görünümü değişmez:** P-5.4'teki bölüm haritasına guests satırı eklenir; S07'deki Katılım kartı bu satırla kendiliğinden okumaya ve S10'u açmaya başlar. Karttaki "Davetli ekle" düğmesi P-5.9'daki gibi bölümün açıcısını çağırır ve S10'u açar. Taraf S07'de gösterilmez. Masa düzeni ve Sıradaki iş "Yakında" kalır.
- **Masa bağlantısı:** guests.tableId alanı P08'de yazılır. P07'de davetli masasız oluşturulur ve P07'nin yazmaları tableId'yi değiştirmez. docs/04'teki "Yanıt olumsuza dönerse koltuğu aynı işlemde boşalt" kuralı P07'nin kurallarında da korunur (P-7.3); masa yazmaları P08'dedir.
- P06'daki parçalar taşınmadan kullanılır: SummaryHero, BudgetCard ve PendingTag (budget_widgets.dart), PiggyHalo (piggy_bank.dart). P06 kodunda yalnız P-7.4'te yazılan yönlendirme yardımcısı genelleşir.
- **Liste boyutu:** Liste P06'daki gibi AccountScaffold'un kaydırılan sütununda kurulur; bütün satırlar birlikte çizilir. Düğün başına birkaç yüz davetli için yeterlidir; tembel liste bu modülün kapsamında değildir.
- Plan, kaydedilmeden önce konuşmayı görmeyen bağımsız bir ajana yalnız belgeler, taslak ve mevcut kodla incelettirildi. Ajan 20 bulgu bildirdi (2 engelleyici, 6 önemli, 12 küçük). Koda ilişkin iddiaları mevcut kodla doğrulandı ve hepsi bu metne işlendi. Ayrıntı çalışma kaydındadır.
- Telefon denemesi emülatörlerle yapılır (O-9). Canlı kurallar yalnız P-7.11 ile ve onayla yüklenir (O-10).

## Promptlar

<a id="p-71"></a>

### P-7.1 — Taraf alanı ve davetli kuralları

```text
- Guest modeli (lib/features/guests/domain/guest.dart) değişir (O-1; gerekçe: kullanıcının taslakta seçtiği taraf bilgisi):
  - enum GuestSide { bride, groom, both } aynı dosyada tanımlanır;
  - isteğe bağlı side alanı: Firestore'da "side", okumada r.optionalChoice('side', GuestSide.values); toMap'te yoksa yazılmaz; fromMap'in bilinen alanlarına 'side' eklenir;
  - copyWith'e side ve clearSide (bool) eklenir; == ve hashCode side'ı kapsar;
  - diğer alanlar ve doğrulamalar değişmez.
- docs/04'teki guests satırı "id, eventId, name, phone?, side?, tableId?" olur; bütünlük kontrollerine "guests.side varsa bride (gelin tarafı), groom (damat tarafı) veya both (ortak) değeridir (P-7.1)." eklenir.
- Saf işlevler; Firebase ve Flutter içermez: lib/features/guests/domain/guest_rules.dart.
- trLower(String): önce İ → i ve I → ı, sonra toLowerCase(). trUpper(String): önce i → İ ve ı → I, sonra toUpperCase().
- collapse(String): baştaki ve sondaki boşluğu kırpar, aradaki boşluk dizilerini tek boşluğa indirir.
- nameKey(String) = trLower(collapse(ad)); aynı ad uyarısında karşılaştırılır.
- compareGuestNames(String a, String b):
  - iki ad nameKey ile karakter karakter karşılaştırılır;
  - sıra "abcçdefgğhıijklmnoöpqrsştuüvwxyz"; boşluk bütün harflerden önce; listede olmayan karakterler harflerden sonra, kod birimi sırasıyla;
  - biri diğerinin başıysa kısa olan önce; eşitse a.compareTo(b);
  - örnek sıra: Can, Çağla, Ilgın, Irmak, İlker, Oya, Ömer, Zeynep; "Ali Can" "Alican"dan önce.
- letterOf(String ad): trLower(collapse(ad))'ın ilk karakteri yukarıdaki sırada bir harfse onun trUpper hâli, değilse "#".
- initialsOf(String ad): collapse(ad)'ın ilk iki kelimesinin ilk harfleri, trUpper ile ("Ayşe Yılmaz" → "AY", "ilker" → "İ").
- parsePhone(String input) → PhoneInput (value: String?, error: PhoneError?):
  - bütün boşluk karakterleri silinir (docs/04);
  - boşsa value null, hata yok;
  - ^\+?[0-9]{10,15}$ değilse error invalid;
  - uyuyorsa value sıkıştırılmış metindir (Guest modelindeki Values.phone ile aynı sonuç).
- formatPhone(String phone): ^0\d{10}$ → "0XXX XXX XX XX"; ^\+90\d{10}$ → "+90 XXX XXX XX XX"; diğerleri olduğu gibi.
- sideLabel(GuestSide): bride "Gelin tarafı", groom "Damat tarafı", both "Ortak". Ekrandaki sıra da budur.
- statusLabel(RsvpStatus): attending "Geliyor", pending "Bekliyor", declined "Gelmiyor". Ekrandaki sıra: Geliyor, Bekliyor, Gelmiyor.
- guestRowsOf(List<Synced<Guest>> guests, List<Synced<Rsvp>> rsvps) → List<GuestRow> (guest: Synced<Guest>, status: RsvpStatus, pending: bool):
  - bekleyenler dahil bütün davetliler;
  - status: aynı kimlikli yanıt varsa (bekleyen yazması olsa da) onun durumu, yoksa pending;
  - pending: davetlinin veya yanıtının bekleyen yazması varsa true;
  - sıra compareGuestNames, eşitlikte guest.id.
- matchesSearch(String ad, String sorgu): sorgu collapse ve trLower'dan sonra boşsa true; değilse nameKey(ad) sorguyu içeriyorsa true. Örnek: "ay" → Ayşe, Aydın, Kayra, Ayhan eşleşir; "i" Ilgın'la (ılgın) eşleşmez; "IŞIK" Işık'la eşleşir.
- statusCounts(List<GuestRow>) → her durumun satır sayısı ve toplam.
- sameNameGuest(String ad, List<Synced<Guest>> guests, {String? exceptId}) → Guest?: nameKey'i aynı olan ilk davetli (bekleyenler dahil, exceptId hariç; ad boşsa null).
- avatarColorOf(String guestId): [burgundy, gold, catPhoto, catMusic, declined, catFlowers] listesinden (kimliğin kod birimleri toplamı % 6). Bu işlev Color döndürdüğü için presentation/widgets altında olur; diğerleri domain'dedir.
- Katılım özeti P-5.3'teki attendanceOf'tur; değişmez: bekleyen yazması olan davetli özete katılmaz; bekleyen yazması olan yanıt yok sayılır ve o davetli onaya kadar "bekliyor" sayılır.
```

<a id="p-72"></a>

### P-7.2 — Yazma yöntemleri

```text
- GuestRepository'ye eklenir (okuma yöntemleri değişmez):
  - String newGuestId(): Firestore'da guests koleksiyonunda collection.doc().id;
  - Future<void> saveGuest(Guest guest, {RsvpStatus? status}): tek WriteBatch ile guests/{id} belgesine guest.toMap() yazar (set, belgenin tamamı); status verilmişse aynı toplu yazmada rsvps/{id} belgesine {eventId, status} yazar (set). Oluşturma ve düzenleme aynı yöntemdir; yeni davetlide status her zaman verilir, düzenlemede yalnız yanıt değiştiyse verilir (P-7.8);
  - Future<void> setStatus(String eventId, String guestId, RsvpStatus status): rsvps/{guestId} belgesine {eventId, status} yazar (set);
  - Future<void> deleteGuest(String guestId, {required bool hasRsvp}): tek WriteBatch ile guests/{id} belgesini, hasRsvp true ise rsvps/{id} belgesini de siler. hasRsvp okunan yanıtlarda o kimlikte belge olup olmadığıdır (yanıtsız davetli için olmayan belge silinmeye çalışılmaz).
- Düzenlemede okunan davetlinin tableId'si copyWith ile korunur; P07 tableId yazmaz ve silmez.
- Future'lar sunucu onayıyla tamamlanır (O-5). FirebaseException dataFailureOf ile DataException'a çevrilir; diğer hatalar unknown olur.
- Yazmadan önce modeller kendi doğrulamasından geçer (toMap); geçersiz değer Firestore'a gönderilmez.
- FirestoreGuestRepository bu yöntemleri uygular. Diğer depolar değişmez.
```

<a id="p-73"></a>

### P-7.3 — Yazma kuralları

```text
- firebase/firestore.rules dosyasına P07 bölümü eklenir; P02–P06 kuralları yalnız aşağıdaki iki satırda ve dosya başındaki açıklamada değişir.
- Dosya başındaki açıklamaya eklenecek metin: "P07: guests ve rsvps için sahibin ve atanmış organizatörün yazması; davetli ve yanıtı birlikte oluşur ve silinir; arşivli düğünde yazma kapalı (P-7.3)."
- P06'daki canWriteEvent kullanılır.
- guestPath(id) ve rsvpPath(id): /databases/$(database)/documents/guests/$(id) ve rsvps/$(id).
- validGuest(): alanlar yalnız eventId, name, phone, side ve tableId; eventId ve name zorunlu; eventId metin; validText(name, 1, 80); phone varsa metin ve '^[+]?[0-9]{10,15}$'; side varsa bride, groom veya both.
- validRsvp(): alanlar yalnız ve tam olarak eventId ve status; status pending, attending veya declined.
- guests/{id}:
  - create: canWriteEvent(request.resource.data.eventId), validGuest(), belgede tableId yok, existsAfter(rsvpPath(id)) ve getAfter(rsvpPath(id)).data.eventId == request.resource.data.eventId;
  - update: canWriteEvent(resource.data.eventId), eventId değişmez, validGuest(), request.resource.data.get('tableId', null) == resource.data.get('tableId', null);
  - delete: canWriteEvent(resource.data.eventId), resource.data.get('tableId', null) == null (masalı davetlinin silinmesi masa bağlantısıyla birlikte P08'dedir) ve !existsAfter(rsvpPath(id));
  - get ve list P-5.2'deki gibi.
- rsvps/{id}:
  - create: canWriteEvent(request.resource.data.eventId), validRsvp(), existsAfter(guestPath(id)) ve getAfter(guestPath(id)).data.eventId == request.resource.data.eventId;
  - update: canWriteEvent(resource.data.eventId), eventId değişmez, validRsvp() ve existsAfter(guestPath(id));
  - create ve update'te status declined ise getAfter(guestPath(id)).data.get('tableId', null) == null (docs/04; masalı davetlinin koltuğunu boşaltan yazma P08'dedir);
  - delete: canWriteEvent(resource.data.eventId) ve !existsAfter(guestPath(id));
  - get ve list P-5.2'deki gibi.
- Böylece davetli yanıtsız oluşturulamaz, yanıt davetlisiz kalamaz; ikisi P-7.2'deki toplu yazmayla birlikte oluşur ve silinir. Yanıtı olmayan (eski veya yarım kalmış) davetli tek başına silinebilir; ona yanıt setStatus ile sonradan oluşturulabilir.
- Değişen iki satır: guests ve rsvps bloklarındaki "allow create, update, delete: if false" satırları yukarıdaki kurallarla değiştirilir. tables ve tasks değişmez. firebase/tests/plan.test.mjs'in başındaki "bütün yazmalar kapalıdır" açıklaması da guests ve rsvps'in P07'de açıldığını yazacak biçimde güncellenir.
```

<a id="p-74"></a>

### P-7.4 — Yönlendirme ve bölüm haritası

```text
- Paths'e eklenir:
  - guests(id) '/dugunler/$id/davetliler', newGuest(id) '/dugunler/$id/davetliler/yeni', guest(id, guestId) '/dugunler/$id/davetliler/$guestId';
  - organizerGuests(id), organizerNewGuest(id), organizerGuest(id, guestId): aynı uzantılar '/organizator/$id' altında.
- Rotalar P-6.4'teki gibi üst düzeydir ve push ile açılır. S10 MaterialPage, S11 fullscreenDialog: true olan MaterialPage'dir. 'yeni' rotası ':guestId' rotasından önce tanımlanır. Animasyon azaltmada NoTransitionPage (O-7).
- router.dart'taki _isBudget(location, base), bölüm adını parametre alan _isSection(location, base, segment) olur; bütçe için 'butce', davetliler için 'davetliler' ile çağrılır. Bütçe yollarının davranışı değişmez.
- redirectFor'daki izinli yollara eklenir: couple için _isSection(location, Paths.events, 'davetliler'); organizer için _isSection(location, Paths.organizer, 'davetliler'). Tablonun diğer satırları değişmez.
- plan_links.dart: openGuests(context, id) openBudget ile aynı biçimde rolü okur; couple → Paths.guests(id), organizer → Paths.organizerGuests(id); rol null veya başka bir rolse hiçbir şey yapılmaz. defaultPlanLinks = {PlanSection.budget: openBudget, PlanSection.guests: openGuests}.
- S10 ve S11 rol değişince P-4.6'daki gibi kapanır.
```

<a id="p-75"></a>

### P-7.5 — Görsel tasarım, zarf ve hareket

```text
- Onaylanan taslaktaki görünümü uygula; O-6 ve O-7 geçerlidir. Parçalar lib/features/guests/presentation/widgets/ altında olur.
- Palette'e eklenen renkler (P-7.5):
  - yesBox #EAF2E3: "Geliyor" etiketinin ve simge kutusunun zemini;
  - heroYes #A9CC8C ve heroNo #E3A9A9: yalnız S10 özet kartındaki çubukta ve küçük renk kutularında.
  Başka yeni renk yoktur.
- Yanıt renkleri (etiket, simge kutusu, seçenek):
  - Geliyor: zemin yesBox, metin ve simge success #3B6D11, simge check_circle_outline;
  - Bekliyor: zemin soonBox #EFEAEC, metin ve simge muted #6B6266, simge schedule;
  - Gelmiyor: zemin errorBox #FBEEEE, metin ve simge errorText #791F1F, simge cancel_outlined.
- Diğer simgeler: davetli ekle person_add_alt_outlined, arama search, aramayı temizle close, formu kapat close, ad person_outline, telefon phone_outlined, düzenle edit_outlined, sil delete_outline, arşiv notu archive_outlined, bilgi info_outline, seçenek radio_button_checked ve radio_button_unchecked, yanıt değiştir expand_more.
- S10 özet kartı (GuestSummaryHero): P-6.12'deki SummaryHero zemini (taşınmadan kullanılır); içinde:
  - "Toplam" (13 sp, beyaz %85);
  - 6 dp altında toplam davetli (Android serif 28 sp, beyaz) ve 4 dp sonra "davetli" (13 sp, beyaz %75);
  - 13 dp altında yanıt çubuğu (HeroAttendanceBar; O-6'daki StackedBar zemini ve aralıkları farklı olduğu için kullanılmaz): 8 dp yükseklik; zemin beyaz %18, bütün çubuk 4 dp köşeyle kırpılır; geliyor heroYes, bekliyor beyaz %55, gelmiyor heroNo; sıfır olan parça çizilmez; parçalar arası 2 dp (aralıkta zemin görünür); toplam 0 ise yalnız zemin; GrowOnce ile bir kez soldan sağa açılır;
  - 11 dp altında üç kutu (eşit genişlik, aralar 8 dp): zemin beyaz %12, köşe 12 dp, iç boşluk 7×10 dp; üstte sayı (Android serif 20 sp, beyaz), altında 8×8 dp köşesi 2 dp renk kutusu ve 5 dp sonra "geliyor", "bekliyor" veya "gelmiyor" (12 sp, beyaz %85); kutu içeriği sığmazsa FittedBox(scaleDown) ile küçülür;
  - attendanceOf.hasPending true ise kutuların 8 dp altında PendingTag (P-6.6'daki özet kartı gibi);
  - sayılar attendanceOf'tandır; anlamsal etiket "Toplam {n} davetli, {a} geliyor, {p} bekliyor, {d} gelmiyor" (bekliyorsa ", sunucuya gönderilmeyi bekliyor"); çubuk ve renk kutuları süstür;
  - kart üzerindeki metinlerin karşıtlığı en az 4,5:1'dir; kutulardaki metinler heroTop üzerine beyaz %12 bindirilmiş zemine göre ölçülür.
- Arama alanı: 48 dp, zemin fieldFill #F6F1EF, köşe 16 dp, solda search (22 dp, fieldIcon), ipucu "Ad ara" (14,5 sp, #6B6266); anlamsal etiket "Ad ara"; metin varken sağda close düğmesi (anlamsal etiket "Aramayı temizle", 48 dp); odakta 1,5 dp burgundy çerçeve; klavye eylemi search.
- Süzgeç satırı: arama alanının 11 dp altında; yatay kaydırılabilir tek satır (SingleChildScrollView), çipler arası 7 dp; dört çip: "Tümü {n}", "Geliyor {n}", "Bekliyor {n}", "Gelmiyor {n}":
  - görünür 34 dp yükseklik, dokunma alanı 48 dp; köşe 18 dp; iç boşluk yatay 11 dp; ad 12,5 sp, sayı 12,5 sp orta kalınlık;
  - seçili: zemin burgundy, metin beyaz; seçili olmayan: beyaz zemin, 1 dp cardLine çizgi, ad ink, sayı #6B6266;
  - anlamsal etiket "{ad}, {n} davetli", seçili durumu ile;
  - seçili çipe yeniden dokunmak bir şey değiştirmez; süzgeç "Tümü" ile kalkar.
- Liste kartı: BudgetCard (köşe 16), iç boşluk yatay 12, dikey 2 dp:
  - harf başlığı: letterOf; yalnız görünen satırı olan harfler için; 12 sp orta kalınlık dueText #8A5A1E; üstte 8, altta 2 dp boşluk; ilk başlık dışında üstünde 1 dp divider; anlamsal olarak başlık;
  - davetli satırı: en az 58 dp; solda 38 dp daire (zemin avatarColorOf %13, ortada initialsOf 14 sp orta kalınlık avatarColorOf renginde). Daire süstür: anlamsal ağaçtan çıkarılır ve ad hemen yanında yazılı olduğu için baş harfler O-6'daki 4,5:1 metin karşıtlığı kuralının dışındadır; 12 dp sonra iki satır: ad (14 sp ink, tek satır, taşan "…") ve varsa "{sideLabel} · {formatPhone}" ya da yalnız biri (12 sp, #6B6266, tek satır, taşan "…"); 8 dp sonra yanıt etiketi;
  - aynı harf içindeki satırlar arası 1 dp divider #F0E8EA; başlığın hemen altında divider yoktur;
  - bekleyen satırda satırın altında, ad hizasından başlayarak PendingTag.
- Yanıt etiketi (ResponseChip): görünür 28 dp, köşe 14 dp; iç boşluk solda 9, sağda yazılabiliyorsa 6 (expand_more 16 dp, yanıt renginde, tam opak) değilse 9 dp; simge 15 dp, 4 dp sonra durum adı (12 sp orta kalınlık); renkler yukarıdaki gibi. Yazılabiliyorsa dokunma alanı 48 dp ve anlamsal etiket "Yanıtı değiştir: {ad}, şu an {durum}" (düğme); arşivde dokunulamaz ve anlamsal ağaçtan çıkarılır (durum satırın etiketinde yazılıdır).
- Davetli ekle düğmesi: AccountScaffold'un floatingActionButton'ında FloatingActionButton.extended, person_add_alt_outlined ve "Davetli ekle"; zemin burgundy, metin beyaz, köşe 16 dp, 56 dp. Liste sonunda 88 dp boşluk.
- Yanıt seçeneği (S11): üç kutu bir satırda (aralar 8 dp), en az 72 dp, köşe 16 dp, dikey iç boşluk 10 dp; ortada 36×36 dp köşesi 12 dp simge kutusu (yanıt rengi zemin, 20 dp simge) ve 6 dp altında ad (13 sp, sığmazsa FittedBox(scaleDown)). Çerçeve kutunun içine çizilir; seçili ve seçili olmayan kutunun boyu aynıdır. Seçili: zemin selectedBox #FBF4F6, 2 dp burgundy çerçeve, ad orta kalınlık ink; seçili olmayan: beyaz, 1 dp cardLine.
- Taraf çipi (S11): üç çip bir satırda (eşit genişlik, aralar 7 dp), 48 dp, köşe 14 dp; ad 13 sp, sığmazsa FittedBox(scaleDown); seçili ve seçili olmayan görünüm yanıt seçeneğiyle aynı.
- Grup etiketleri (S11'de "Taraf (isteğe bağlı)" ve "Yanıt"): AccountField'ın kendi etiketiyle aynı biçim (12 sp, burgundy); anlamsal olarak başlık.
- İşlem sürerken devre dışı kalan seçenek, çip ve metin düğmelerinin görünümü değişmez (O-6'daki soldurma kuralı); yalnız dokunma kapanır ve işlemi basılan öğedeki ilerleme göstergesi veya "Kaydediliyor" metni gösterir.
- Hata kartı (GuestsErrorCard): BudgetCard içinde solda O-4'teki simge (wifi_off veya error_outline, 20 dp fieldIcon), 10 dp sonra O-4'teki metin ({Ad} "Davetliler", 13 sp ink); 10 dp altında "Tekrar dene" çerçeveli düğmesi (SecondaryButton, refresh). P-6.6'daki PlanSectionCard kullanılmaz, çünkü onun bölüm adı "Katılım"dır.
- Zarf (EnvelopePainter, 210×190 birimlik alan; ekranda en çok 210 dp genişlikte, oran korunarak; arkasında P-6.12'deki PiggyHalo taşınmadan kullanılır):
  - gölge: elips merkez (105,172), yarıçap 66×7, #E8DFD6;
  - zarfın iç yüzü: dikdörtgen (38,78)–(172,160), #F6EAD8;
  - çizim sırası: gölge, iç yüz, açık kapak (açıkken), kart, zarf önü, kapalı kapak ve mühür (kapalıyken), mühür (açıkken), yıldızlar. Kart her zaman zarf önünün arkasındadır; son hâlde zarf önü kartın alt kısmını örter;
  - kart: (52,30) köşe, 106×82, köşe yarıçapı 6, zemin #FFFDF9, 2 birim gold çizgi; içinde kalp yolu "M92 58c0-6 8-9 13-2c5-7 13-4 13 2c0 8-13 15-13 15s-13-7-13-15z" (dolgusuz, 2 birim burgundy, yuvarlak birleşim); çizgiler (80,86)–(130,86) #D9B88F ve (88,96)–(122,96) #E8D6BD, 2 birim, yuvarlak uç;
  - zarf önü: "M38 78 L105 122 L172 78 L172 160 Q172 164 168 164 L42 164 Q38 164 38 160 Z", zemin #FFFAF2, 2,2 birim gold çizgi; iç çizgiler (38,160)–(92,116) ve (172,160)–(118,116), 1,8 birim #D9B88F;
  - kapak: üçgen (38,78), (105,y), (172,78); 2,2 birim gold çizgi; kapalıyken y = 122, zemin #FFF6EA ve zarf önünün üstünde; açıkken y = 40, zemin #FBF1E2 ve kartın arkasında;
  - mühür: merkez (105,122) yarıçap 13 burgundy daire, içinde kalp "M99 120c0-3 4-5 6-1c2-4 6-2 6 1c0 4-6 7-6 7s-6-3-6-7z" chipBox #F3E7D4 dolgu; kapak kapalıyken kapağın ucunda, açıkken zarf önünün üstünde aynı yerde;
  - üç yıldız, her biri kendi merkezinde ölçeklenir: "M30 40q1.7 6.3 8 8q-6.3 1.7-8 8q-1.7-6.3-8-8q6.3-1.7 8-8z" (merkez 30,48) gold; "M182 25.6q1.4 5 6.4 6.4q-5 1.4-6.4 6.4q-1.4-5-6.4-6.4q5-1.4 6.4-6.4z" (merkez 182,32) gold; "M188 111.2q1 3.8 4.8 4.8q-3.8 1-4.8 4.8q-1-3.8-4.8-4.8q3.8-1 4.8-4.8z" (merkez 188,116) catInvitation;
  - çizimin iç tonları (#E8DFD6, #F6EAD8, #FFFDF9, #E8D6BD, #FFFAF2, #FFF6EA, #FBF1E2) yalnız çizimin içindedir ve Palette'e eklenmez;
  - süstür, anlamsal ağaçtan çıkarılır.
- Hareket (O-7):
  - S10 tek PlanMotion ile kurulur (P-5.6); öğeler EntrySlot ile yerleştirilir.
  - Yerler: 0 arşiv notu (yoksa yer boş kalır); 1 özet kartı, boş görünümde zarf, yükleniyor veya hata kartı; 2 arama alanı ve süzgeç satırı, boş görünümde başlık ve metin; 3 liste başlığı ve liste kartı, boş görünümde düğme. Davetli ekle yüzen düğmesi 3. yerin aralığında Rise ile belirir.
  - Özet kartının çubuğu GrowOnce ile P-5.6'daki çubuklar gibi dolar.
  - Zarfın kendi 650 ms'lik denetleyicisi vardır ve boş görünüm sayfada ilk kez göründüğü karede bir kez başlar (P-6.5'teki kumbara kuralı): kapak 100–260 ms'de (easeOut) y = 122'den 40'a açılır ve easeOut uygulanmış ilerleme 0,5'e ulaşınca kapalı kapak çiziminden açık kapak çizimine geçer; kart 230–530 ms'de (easeOut) 46 birim aşağıdan yerine çıkar; yıldızlar 380, 440 ve 500 ms'de başlayarak 150 ms'de (easeOut) ölçek 0,3'ten 1'e ve opaklık 0'dan 1'e geçer. Aynı sayfada boş görünüm yeniden gelirse oynamaz. Son hâlde kapak açık, kart yukarıda, yıldızlar görünür.
  - Arama, süzgeç ve yanıt değişikliğinde liste animasyonsuz değişir.
```

<a id="p-76"></a>

### P-7.6 — S10 Davetliler

```text
- lib/features/guests/presentation/guests_screen.dart, guests_view_model.dart ve guests_texts.dart.
- Başlık "Davetliler" ve geri düğmesi. Tek AccountScaffold (animate: false).
- Sayfa düğün belgesini EventRepository.watch(eventId) ile O-4'teki kurallarla, davetlileri watchGuests ve yanıtları watchRsvps ile dinler. Abonelikler sayfa açılınca kurulur.
- Yazılabilir: düğün belgesi gelmiş ve arşivli değil. Okuyabilen herkes yazabilir; rol farkı yoktur.
- Davetli verisi P-5.8'deki Katılım bölümünün kuralıyla hazır sayılır (ana akış guests, ikinci akış rsvps; P-6.6'daki gibi).
- İçerik, düğün belgesi ve davetli verisi birlikte hazır olunca gösterilir. O zamana kadar yükleniyor görünür: 150 dp ve 220 dp iki yer tutucu (köşe 16, 10 dp aralık); anlamsal etiket "Davetliler yükleniyor".
- 10 saniye, hata metinleri ve Tekrar dene O-4'teki gibidir; {Ad} "Davetliler". Hata P-7.5'teki GuestsErrorCard'da, 1. yerde tek kart olarak görünür; Tekrar dene yalnız davetli ve yanıt aboneliklerini yeniden başlatır.
- Arşivliyse en üstte InfoNote (archive_outlined) "Bu düğün arşivlendi. Davetliler yalnız görüntülenebilir." ve 10 dp altında içerik. Arama ve süzgeç arşivde de kullanılır.
- Durumlar (r = guestRowsOf; boş = r boş):
  - Boş:
    - ortada hale ve zarf; 16 dp altında "Henüz davetli yok" (Android serif 22 sp, burgundy); 6 dp altında "Davetlilerini ekle; kimin geleceğini, kimden yanıt beklediğini burada takip et." (13,5 sp, #6B6266, ortalı);
    - yazılabiliyorsa 22 dp altında tam genişlikte "Davetli ekle" birincil düğmesi (PrimaryButton, person_add_alt_outlined); yüzen düğme bu durumda yoktur;
    - arşivliyse metin "Bu düğün için davetli eklenmedi." ve düğme yok.
  - Diğer durumlarda (yalnız bekleyen davetliler olsa da) sırasıyla özet kartı, 14 dp altında arama alanı, süzgeç satırı, 15 dp altında liste başlığı ve 8 dp altında liste kartı; yazılabiliyorsa yüzen düğme.
- Arama ve süzgeç sayfaya özeldir, kaydedilmez. Görünen satırlar: matchesSearch'e uyan ve süzgeç varsa durumu süzgeçteki olan satırlar. Çiplerdeki sayılar aramaya uyan satırların statusCounts'udur (bekleyenler dahil); özet kartı yalnız onaylı veriyi gösterir (O-4).
- Liste başlığı: solda "Davetliler" (14 sp orta kalınlık); sağda #6B6266 13 sp: arama boşsa "{görünen sayı} kişi", değilse "“{kırpılmış sorgu}” için {görünen sayı} sonuç".
- Görünen satır yoksa liste kartının içinde "Aramanla ve süzgeçle eşleşen davetli yok." (13 sp, #6B6266, 16 dp iç boşluk).
- Satıra dokunmak (yazılabiliyorsa) S11'i düzenleme için açar; yanıt etiketine dokunmak P-7.7'deki pencereyi açar; Davetli ekle S11'i yeni davetli için açar.
- Satırın anlamsal etiketi "{ad}" ve varsa ", {sideLabel}", sonra ", {durum}"; bekliyorsa ", sunucuya gönderilmeyi bekliyor"; yazılabiliyorsa düğme. Yanıt etiketi ayrı düğmedir.
- S11'den ve pencereden dönünce sayfa yeniden yüklenmez; canlı akış değişikliği gösterir.
```

<a id="p-77"></a>

### P-7.7 — Yanıt penceresi

```text
- showModalBottomSheet; isScrollControlled true ve içerik SingleChildScrollView içinde (en çok ekran yüksekliğinin %90'ı); zemin beyaz, üst köşeler 28 dp; enableDrag false, showDragHandle false (işlem sürerken sürüklenip kapanmasın diye); iç boşluk yatay 22, üst 20, alt 26 dp. Dışına dokunma ve geri tuşu Navigator.maybePop ile kapatır; işlem sürerken PopScope(canPop: false) ikisini de engeller.
- İçerik: davetlinin adı (18 sp orta kalınlık); 3 dp altında "Yanıtı seç; hemen kaydedilir." (13 sp, #6B6266); varsa 12 dp altında ErrorBox; altında üç seçenek (aralar 8 dp) ve 16 dp altında "Bilgileri düzenle" metin düğmesi (edit_outlined, burgundy, 48 dp).
- Seçenek: 56 dp, köşe 16 dp, iç boşluk yatay 14 dp; solda 34×34 dp köşesi 11 dp simge kutusu (yanıt rengi), 14 dp sonra ad (15 sp), sağda radio_button_checked (burgundy) veya radio_button_unchecked (softIcon) 22 dp. Seçili: zemin selectedBox, 2 dp burgundy çerçeve, ad orta kalınlık; diğerleri 1 dp cardLine. Anlamsal olarak tek seçimli grup, etiket "{durum}" ve seçili durumu.
- Seçili seçeneğe dokunmak pencereyi kapatır. Başka seçeneğe dokununca setStatus(eventId, guestId, durum):
  - o seçenekte radyo yerine 20 dp ilerleme göstergesi; bütün seçenekler ve Bilgileri düzenle devre dışı; geri tuşu ve dışına dokunma pencereyi kapatmaz;
  - sunucu onayında veya 10 saniyede pencere kapanır (O-5); onaylanmamış değişiklik listede yeni durumla ve bekleme etiketiyle görünür; özet onaya kadar o davetliyi "bekliyor" sayar (P-7.1);
  - hata olursa pencere açık kalır, ErrorBox'ta O-5'teki metin görünür ve seçenekler yeniden etkinleşir.
- Bilgileri düzenle pencereyi kapatır ve S11'i o davetlinin düzenlemesi için açar.
- Pencere açıkken davetli listeden kalkarsa (silinirse) veya düğün arşivlenirse pencere kapanır.
```

<a id="p-78"></a>

### P-7.8 — S11 Davetli formu ve silme

```text
- lib/features/guests/presentation/guest_form_screen.dart (ve gerekiyorsa guest_form_view_model.dart).
- Başlık yeni davetlide "Yeni davetli", düzenlemede "Davetliyi düzenle"; solda close düğmesi (anlamsal etiket "Kapat") kaydetmeden kapatır. İşlem sürerken close devre dışıdır ve geri tuşu sayfayı kapatmaz (PopScope).
- Sayfa düğün belgesini O-4'teki kurallarla, davetlileri ve yanıtları watchGuests ve watchRsvps ile dinler. Düğün belgesi arşivliyse sayfa kapanır ve S10'a dönülür.
- AccountScaffold'un 24 dp kenar boşluğu; form kartı yoktur (P-6.8 gibi). Gruplar arası 14 dp. Sırasıyla:
  - varsa ErrorBox; "Kaydet ve yenisini ekle"den sonra başarı satırı "“{ad}” eklendi." (13 sp, success, check_circle_outline 16 dp; anlamsal olarak canlı bölge); başarı satırı bir sonraki gönderimde kalkar;
  - ad alanı: AccountField, kendi etiketi "Ad", person_outline, maxLength 80, showCounter true, büyük harfle başlayan kelimeler (TextCapitalization.words);
  - aynı ad uyarısı: sameNameGuest(ad, davetliler, exceptId: düzenlenen kimlik) bir davetli döndürürse ad alanının 7 dp altında noteBox zeminli, köşe 12 dp, iç boşluk 8×11 dp kutu: info_outline 17 dp ve "Listede “{bulunan davetlinin adı}” adında biri zaten var. Aynı kişi değilse yine de kaydedebilirsin." (12,5 sp, noteText). Yazdıkça güncellenir; kaydı engellemez. Davetliler henüz gelmemişse uyarı yoktur;
  - telefon alanı: AccountField, kendi etiketi "Telefon (isteğe bağlı)", phone_outlined, klavye TextInputType.phone, ipucu "05xx xxx xx xx";
  - "Taraf (isteğe bağlı)" grup etiketi (P-7.5), 4 dp altında üç taraf çipi; seçili çipe yeniden dokunmak seçimi kaldırır; anlamsal etiket "{sideLabel}" ve seçili durumu;
  - "Yanıt" grup etiketi, 4 dp altında üç yanıt seçeneği; yeni davetlide Bekliyor seçilidir; biri her zaman seçilidir;
  - 18 dp altında "Kaydet" birincil düğmesi;
  - yeni davetlide 10 dp altında tam genişlikte "Kaydet ve yenisini ekle" çerçeveli düğmesi (SecondaryButton, person_add_alt_outlined);
  - yeni davetlide 12 dp altında "Her kişiyi ayrı ekle; aile için her kişi ayrı kayıt olur." (12 sp, #6B6266, ortalı);
  - düzenlemede 6 dp altında ortalı "Davetliyi sil" metin düğmesi (delete_outline, error, 48 dp).
- Alan hataları ilk gönderimde çıkar, sonra yazdıkça güncellenir (P-4.9):
  - ad collapse'tan sonra boşsa "Adı yaz.";
  - telefon parsePhone invalid ise "Telefonu 10–15 rakamla yaz; başta + olabilir.".
- Kaydedilen değerler: name = collapse(ad); phone = parsePhone değeri (boşsa yok); side seçiliyse; durum seçili yanıt.
- Yeni davetli:
  - sayfa açılınca newGuestId bir kez alınır; hata sonrası yeniden gönderimde aynı kimlik kullanılır;
  - Kaydet'te Guest(id, eventId, name, phone, side) ve status: seçili yanıtla saveGuest; onayda veya 10 saniyede sayfa kapanır ve S10'a dönülür;
  - Kaydet ve yenisini ekle aynı yazmayı yapar; onayda veya 10 saniyede sayfa açık kalır: başarı satırı görünür, ad ve telefon boşalır, taraf korunur, yanıt Bekliyor olur, alan hataları kalkar, yeni kimlik alınır ve odak ad alanına geçer.
- Düzenleme:
  - davetli kimliğinden, yanıtı aynı kimlikle bulunur. Form, davetli bulunduğunda ve yanıt akışı o kimliğin yanıtını içeren bir görüntü (önbellekten de olabilir) veya sunucudan bir görüntü verdiğinde dolar; sunucu görüntüsünde yanıt yoksa Bekliyor kabul edilir. Böylece yanıt henüz gelmemişken Bekliyor gösterilip gerçek yanıtın üzerine yazılmaz;
  - o zamana kadar alanlar yerine 200 dp yer tutucu (köşe 16), anlamsal etiket "Davetli yükleniyor";
  - davetliyi ve yanıtı içeren önbellek görüntüleri beklemeden kullanılır (O-4);
  - sunucu görüntüsünde davetli yoksa veya 10 saniyede bulunamazsa sayfa kapanır ve S10'a dönülür;
  - form dolmadan iki akıştan biri hata verirse yer tutucunun yerinde O-4'teki hata metni ({Ad} "Davetli") ve Tekrar dene; form dolduktan sonraki akış hataları formu değiştirmez;
  - alanlar bir kez dolar (telefon formatPhone ile); sonraki görüntüler kullanıcının yazdıklarını değiştirmez;
  - Kaydet yalnız ad (collapse), telefon (sıkıştırılmış), taraf veya yanıt son değerden farklıysa etkindir;
  - Kaydet'te saveGuest(davetli.copyWith(...)); status yalnız yanıt ilk değerinden farklıysa verilir (yanıt değişmediyse rsvps belgesine yazılmaz);
  - telefon veya taraf kaldırılırsa alan Firestore'dan kalkar (set belgenin tamamını yazar); tableId korunur;
  - onayda veya 10 saniyede sayfa kapanır ve S10'a dönülür.
- Kaydetme sırasında O-5: basılan düğme "Kaydediliyor", bütün düğmeler devre dışı, alanlar düzenlenebilir; hata olursa sayfa açık kalır ve girilenler korunur.
- Silme: confirmDialog başlık "Davetliyi sil?", metin "“{ad}” ve yanıtı silinecek. Bu işlem geri alınamaz.", onay "Sil", confirmColor error. Onaylanınca deleteGuest(kimlik, hasRsvp: o kimlikte yanıt okunmuşsa true); "Davetliyi sil" "Siliniyor" olur ve bütün düğmeler devre dışıdır; onayda veya 10 saniyede sayfa kapanır; hata ErrorBox'ta.
- SnackBar kullanılmaz.
```

<a id="p-79"></a>

### P-7.9 — Testler

```text
- O-8 geçerlidir. test/plan/fakes.dart'taki FakeGuestRepository'ye yazma yöntemleri eklenir: newGuestId 'n{n}' döner (düğün kimlikleriyle karışmasın diye); saveGuest, setStatus ve deleteGuest P-6.9'daki PendingWrite ile kaydedilir ve ack() veya fail() çağrılana kadar bekler. Okuma akışları P05'teki Feed'lerdir; depo kendi durumunu tutmaz.
- test/guests/guest_rules_test.dart: trLower ve trUpper (İ, I, i, ı); collapse; P-7.1'deki sıralama örnekleri, boşluk ve harf dışı karakter; letterOf ("#" dahil); initialsOf; parsePhone (boşluklu, +90'lı, 9 ve 16 rakam, harfli); formatPhone; matchesSearch örnekleri; guestRowsOf (yanıtsız davetli Bekliyor, bekleyen yazma bayrağı, sıra); statusCounts; sameNameGuest (büyük/küçük harf, fazla boşluk, exceptId).
- test/models/models_test.dart'taki guests örneğine side eklenir ve side enums listesine girer (bilinmeyen değerin reddi).
- test/guests/guests_screen_test.dart:
  - pumpApp'e links: defaultPlanLinks verilerek S07'deki Katılım kartının S10'u rolün yolunda açması (çift ve organizatör); karttaki "Davetli ekle"nin de açması; Masa düzeni ve Sıradaki işin "Yakında" kalması;
  - yer tutucu, önbellek kuralı, düğün belgesi gelmeden içeriğin gösterilmemesi, 10 saniye, üç hata metni, Tekrar dene'nin yalnız davetli aboneliklerini yeniden kurması; düğün belgesinde network hatasında "Düğün yüklenemedi." (O-4);
  - boş görünüm ve düğmesi; arşivde düğmesiz metin;
  - özet sayıları; yalnız bekleyen davetli varken özetin 0 olması; çip sayıları ve bekleyenlerin çiplere katılması;
  - harf başlıkları, aramada yalnız görünen harflerin başlıkları ve Türkçe sıra; taraf ve telefon satırı; seçili çipe yeniden dokunmanın bir şey değiştirmemesi;
  - arama (Türkçe harfler), süzgeç, ikisi birlikte, sonuç metni, eşleşme yok metni, aramayı temizleme;
  - özet kartında bekleme etiketi; onaylanmamış yanıt değişikliğinde satırın yeni durumu göstermesi ve özetin o davetliyi bekliyor sayması;
  - yanıt penceresi: seçim, aynı seçimde kapanma, onay ve 10 saniyede kapanma, hata kutusu, işlem sürerken geri tuşunun ve dışına dokunmanın kapatmaması, Bilgileri düzenle, davetli silinince ve arşivde kapanma;
  - organizatörde çiftle aynı düğmeler; arşivde not, yüzen düğme yok, etiket ve satırlar dokunulamaz;
  - düğün belgesi permission-denied ve "belge yok" ile kapanma; SnackBar bulunmaması.
- test/guests/guest_form_test.dart:
  - ad ve telefon hataları; sayaç ve 80 sınırı; aynı ad uyarısının görünmesi, güncellenmesi, kendisini saymaması ve kaydı engellememesi;
  - taraf seçimi ve kaldırılması; yanıtın varsayılanı;
  - yeni davetlide tek kimlik ve yeniden gönderimde aynı kimlik; collapse edilmiş ad, sıkıştırılmış telefon, boş isteğe bağlı alanların yazılmaması;
  - Kaydet ile dönüş; Kaydet ve yenisini ekle ile başarı satırı, boşalan alanlar, korunan taraf, yeni kimlik ve odak;
  - onay ve 10 saniye; yazma hatasında girilenlerin korunması;
  - düzenlemede ilk değerler; yanıt akışı davetliden sonra gelirken formun beklemesi ve gerçek yanıtla dolması; yalnız ad değişince yanıtın yazılmaması (status verilmez); sunucuda yanıtı olmayan davetlinin Bekliyor görünmesi; Kaydet'in yalnız değişiklikte etkin olması, telefon ve tarafın kaldırılması, tableId'nin korunması;
  - davetli silinince ve 10 saniyede bulunamayınca kapanma; önbellekten hemen dolma ve akış hatasında hata metni;
  - silme onayı: Vazgeç, Sil ve dönüş, hata; yanıtsız davetlide hasRsvp false;
  - işlem sürerken bütün düğmelerin devre dışı olması ve iki hızlı dokunuşta deponun bir kez çağrılması; arşivli belgede kapanma.
- test/guests/layout_test.dart (O-6): S10 dolu, boş, aramalı, süzgeçli, eşleşmesiz, bekleyen, hata, yükleniyor, arşivli; yanıt penceresi; S11 yeni, düzenleme, hatalı, uyarılı; ölçü ve renkler (satır 58 dp, çip 48 dp dokunma alanı, yanıt etiketi renkleri, yüzen düğme 56 dp, seçili çip zemini #652E42, harf başlığı #8A5A1E); özet kartında karşıtlık hesabı (kutu metinleri bindirilmiş zemine göre); yanıt penceresinin 360 dp ve 1,3 ölçekte hata kutusuyla kaydırılabilir olması; 360 dp ve 1,3 ölçekte 80 karakterlik ad, "Gelmiyor" etiketi, taraf çipleri ve özet kutularının taşmaması; süzgeç satırının kaydırılabilir olması.
- test/guests/motion_test.dart (O-7): 650 ms; yerlerin 60 ms aralığı; çubuğun dolması; zarfın kapak, kart ve yıldız zamanları; boş görünüm geç gelince de baştan oynaması ve ikinci kez oynamaması; arama ve süzgeçte animasyon olmaması; disableAnimations.
- test/guests/envelope_test.dart: altın görüntüler test/goldens/envelope.png (son kare) ve envelope_closed.png (başlangıç: kapak kapalı, kart aşağıda, yıldız yok), 420×380; ilk üretimde taslaktaki çizim ve GIF'le gözle karşılaştırılır, farklar kayda yazılır.
- test/events/router_test.dart'a eklenir: P-7.4'teki izinli ve yönlenen yollar; S07 → S10 → S11 yığını ve geri tuşu; açıkken rol değişimi. Bütçe yollarının testleri değişmeden geçer.
- Kural testleri: firebase/tests/guests.test.mjs (O-8'deki bütün olumlu ve olumsuz durumlar):
  - toplu oluşturma (davetli ve yanıt) kabul; yanıtsız davetli ve davetlisiz yanıt reddi; farklı eventId'li yanıt reddi;
  - davetli güncelleme kabul; eventId değiştirme, tableId ekleme veya değiştirme reddi; ad 0 ve 81 karakter, kırpılmamış ad, geçersiz telefon (9 rakam, harf), bilinmeyen taraf, fazla alan reddi; oluşturmada tableId reddi;
  - yanıt güncelleme kabul; bilinmeyen durum, fazla alan, eventId değiştirme reddi; masalı davetlide declined reddi (kurallar devre dışıyken tableId ile hazırlanmış davetliyle);
  - toplu silme kabul; yanıtı olan davetliyi tek başına veya davetlisi olan yanıtı tek başına silme reddi; yanıtı olmayan davetliyi silme kabul; yanıtı olmayan davetliye sonradan yanıt oluşturma kabul; masalı davetliyi silme reddi;
  - arşivli düğünde bütün yazmaların reddi.
- Değişen önceki testler (yalnız bunlar):
  - firebase/tests/plan.test.mjs: ortak döngüdeki "sahip ve organizatör oluşturamaz, güncelleyemez, silemez" testi expenses'le birlikte guests ve rsvps için de atlanır; tables ve tasks için kalır; dosya başındaki açıklama güncellenir;
  - test/models/models_test.dart: guests örneğine side;
  - test/plan/fakes.dart: FakeGuestRepository'ye yazma yöntemleri;
  - test/budget/budget_screen_test.dart: "S07 Bütçe kartı rakamları gösterir ve çiftte S08'i açar" testinde "Yakında" sayısı 3'ten 2'ye iner (Katılım artık açık); "varsayılan harita yalnız Bütçe'yi içerir" testi "varsayılan harita Bütçe ve Katılım'ı içerir" olur ve [PlanSection.budget, PlanSection.guests] bekler.
- P05 testleri ve yukarıdakiler dışındaki P06 testleri değişmeden geçer.
```

<a id="p-710"></a>

### P-7.10 — Doğrulama ve kayıt

```text
- O-9 geçerlidir.
- Emülatörde iki test hesabı (çift ve organizatör) ve atanmış bir düğün kullanılır. adb ile Türkçe karakter yazılamadığı için telefonda adlar ASCII yazılır (ör. "Ayse Yilmaz"); Türkçe sıra ve arama testlerde sınanır.
- Senaryolar:
- 1. Çift: S07'de Katılım kartı "Henüz davetli yok." ve "Davetli ekle" gösterir (artık "Yakında" değil) → karta dokun → S10 boş görünüm; zarf bir kez açılır.
- 2. Davetli ekle → ad, telefon, Gelin tarafı, Geliyor → Kaydet ve yenisini ekle → başarı satırı, alanlar boş → ikinci davetli Bekliyor → Kaydet → S10'da özet (1 geliyor, 1 bekliyor), harf başlıkları ve sıra; S07'de aynı sayılar.
- 3. Yeni davetlide ilk davetlinin adını küçük harfle yaz → aynı ad uyarısı → kapat.
- 4. İkinci davetlinin yanıt etiketine dokun → Gelmiyor → pencere kapanır, özet ve etiket güncellenir.
- 5. Birkaç davetli daha ekle → arama ve süzgeç birlikte → sonuç metni → aramayı temizle.
- 6. Bir davetliyi düzenle (telefonu sil, tarafı değiştir) → satır güncellenir; bir davetliyi sil (onayla) → özetten düşer.
- 7. Organizatör: S21 → S07 → S10 → davetli ekler ve bir yanıtı değiştirir; çiftin S10'unda görünür.
- 8. Bağlantısız: uygulama yönlendirme yokken yeniden başlatılır (P06'da görüldü: adb reverse --remove-all açık bağlantıyı kesmez) → "Geliyor" olan bir yanıtı "Gelmiyor" yap → 10 saniyede pencere kapanır, satırda yeni durum ve bekleme etiketi; özette o davetli onaya kadar "bekliyor" sayılır, "gelmiyor" sayısı artmaz → yönlendirme kurulunca etiket kalkar, özette "gelmiyor" olarak sayılır.
- 9. Çift düğünü arşivler → S10'da arşiv notu; yüzen düğme yok; etiket ve satırlar dokunulamaz; arama çalışır.
- 10. Kullanıcı "Animasyonları kaldır" ayarını açarsa S10 hareketsiz açılır; istemezse "yapılmadı" yazılır.
- Ekran görüntüleri: docs/ekranlar/P07-S10.png (dolu), P07-S10-bos.png (zarf), P07-S11.png (form).
```

<a id="p-711"></a>

### P-7.11 — Canlı kurallar (onaya bağlı)

```text
- O-10 geçerlidir.
- Kurallar yüklenmezse canlı uygulamada S10'daki her yazma "Bu işlem için yetkin yok." hatası verir, çünkü canlıdaki guests ve rsvps yazma kuralları kapalıdır; okuma ve S07'deki Katılım kartı çalışır. Bu durum kullanıcıya onay istenirken söylenir.
- Kullanıcı kendi hesabıyla bir davetli ekler, yanıtını değiştirir ve siler.
```

## Teknik gereksinimler ve iş kuralları

- **Yetki:** Davetliyi ve yanıtı düğünün sahibi ve atanmış organizatörü yazar; başka kimse yazamaz. Arşivli düğünde bütün yazmalar kapalıdır.
- **Bütünlük:** Davetli ve yanıtı aynı düğüne aittir, birlikte oluşur ve birlikte silinir. Kişi başına tek yanıt vardır (belge kimliği davetli kimliğidir). P07 masa bağlantısını değiştirmez; masalı davetlinin yanıtı olumsuza çevrilemez ve masalı davetli silinemez (masa bağlantısıyla birlikte yapılan yazmalar P08'dedir).
- **Alanlar:** Ad kırpılır, aradaki boşluklar teke iner, 1–80 karakterdir. Telefon boşluksuz, isteğe bağlı + ile 10–15 rakamdır. Taraf isteğe bağlıdır: Gelin tarafı, Damat tarafı veya Ortak. Boş isteğe bağlı alan yazılmaz.
- **Bir kişi bir kayıt:** Her davetli tek kişidir. Aynı ad uyarı verir, engellemez.
- **Hesap:** Katılım özeti yalnız sunucuda onaylanmış davetlileri ve yanıtları sayar; yanıtı olmayan veya yanıtı onaylanmamış davetli bekliyor sayılır; yeni veya düzenlenmiş, onaylanmamış davetli özete katılmaz. İnternet yokken yapılan değişiklik listede bekleme etiketiyle görünür (P-5.3, değişmez).
- **Sıra ve arama:** Liste Türkçe alfabeye göre sıralanır; arama Türkçe büyük ve küçük harfleri doğru eşler.
- **S07:** Davranışı ve görünümü değişmez; bölüm haritasına guests satırı eklenir.
- Ortak kurallar O-1–O-10 bu modülün bütün promptlarında geçerlidir.

## Kabul Kriterleri

- **AC-7.1** (P-7.1 · guest_rules_test ve models_test'i çalıştır): Taraf alanı modelde ve docs/04'tedir; Türkçe sıra, harf başlığı, baş harfler, telefon, arama, satırlar, sayılar ve aynı ad denetimi beklenen sonucu verir.
- **AC-7.2** (P-7.2 · Kodu incele, guests_screen_test ve guest_form_test'i çalıştır): Dört yazma yöntemi GuestRepository'dedir; davetli ve yanıt tek toplu yazmayla oluşur ve silinir; Firestore yalnız data katmanındadır; hatalar DataException'a çevrilir.
- **AC-7.3** (P-7.3 · npm test): Sahip ve atanmış organizatör davetli ve yanıt yazar; diğer herkes ve arşivli düğün reddedilir; yanıtsız davetli, davetlisiz yanıt, yanıtı olan davetlinin tek başına silinmesi, geçersiz alanlar, tableId değişikliği, masalı davetlide olumsuz yanıt ve masalı davetlinin silinmesi reddedilir; yanıtı olmayan davetli silinebilir. Önceki kural testleri yalnız P-7.9'da sayılan değişiklikle geçer.
- **AC-7.4** (P-7.4 · router_test ve guests_screen_test'i çalıştır): S07'deki Katılım kartı S10'u rolün yolunda açar; yeni yollar yalnız ilgili role izinlidir; bütçe yolları aynı çalışır; Masa düzeni ve Sıradaki iş "Yakında" kalır.
- **AC-7.5** (P-7.5 · layout_test, motion_test ve envelope_test'i çalıştır): Ölçüler, renkler ve karşıtlık promptlardaki gibidir; altın görüntüler eşleşir; açılış 650 ms içinde biter; animasyon azaltmada ilk kare son hâldir; süs öğeleri anlamsal ağaçta yoktur.
- **AC-7.6** (P-7.6 · guests_screen_test'i çalıştır): Bütün S10 durumları, arama, süzgeç, sayılar, sıra, bekleme etiketi, arşiv ve hata kuralları doğrudur; organizatör çiftle aynı işlemleri görür.
- **AC-7.7** (P-7.7 · guests_screen_test'i çalıştır): Yanıt penceresi seçim, onay, süre aşımı, hata ve kapanma kurallarıyla çalışır.
- **AC-7.8** (P-7.8 · guest_form_test'i çalıştır): Ekleme, "Kaydet ve yenisini ekle", düzenleme ve silme onay, süre aşımı ve hata kurallarıyla çalışır; yeni davetli tek kimlik kullanır; aynı ad uyarısı kaydı engellemez; Kaydet yalnız değişiklikte etkindir; düzenleme yanıt gelmeden dolmaz ve değişmeyen yanıtı yazmaz.
- **AC-7.9** (P-7.9 · flutter test ve npm test): Bütün testler geçer. Önceki testlerde yalnız P-7.9'da sayılan değişiklikler vardır ve kayıtta listelenmiştir.
- **AC-7.10** (P-7.10 · Kaydı ve ekran görüntülerini incele): Analiz temiz; APK imzası projedeki anahtarla aynı; on senaryonun sonucu ayrı yazılmış; taslakla farklar listelenmiş; yapılmayanlar belirtilmiş; kayıtta proje kimliği yok.
- **AC-7.11** (P-7.11 · Kaydı incele): Onay varsa yalnız Firestore kuralları yüklenmiş ve kullanıcı denemesi yazılmış; onay yoksa "yapılmadı" yazılmış.

## Kapsam Dışı

- Masaya yerleştirme ve masa ekranı (P08); davetlinin masasını gösterme.
- Davet gönderme, SMS, WhatsApp, telefonla arama ve rehberden kişi alma (yeni paket ve izin ister).
- Kişi sayısı, "+1", aile veya grup bağı; toplu ekleme, içe ve dışa aktarma.
- Tarafa göre süzme veya özet (taraf listede yalnız yazıyla görünür).
- Yanıt tarihi, not ve hatırlatma; bildirimler, Cloud Functions.
- Görevler (P09) ve onun boş ekran çizimi; organizatörle iletişim bağlantısı (P10 notu).
- Karanlık tema, iOS ve web.

## Çıktılar

Planlanan yollar: `lib/core/theme.dart`, `lib/app/router.dart`, `lib/features/guests/domain/guest.dart`, `lib/features/guests/domain/guest_rules.dart`, `lib/features/guests/domain/guest_repository.dart`, `lib/features/guests/data/firestore_guest_repository.dart`, `lib/features/guests/presentation/`, `lib/features/plan/presentation/plan_links.dart`, `firebase/firestore.rules`, `firebase/tests/guests.test.mjs`, `firebase/tests/plan.test.mjs`, `test/guests/`, `test/models/models_test.dart`, `test/plan/fakes.dart`, `test/budget/budget_screen_test.dart`, `test/events/router_test.dart`, `test/goldens/envelope.png`, `test/goldens/envelope_closed.png`, `docs/ekranlar/P07-S10.png`, `docs/ekranlar/P07-S10-bos.png`, `docs/ekranlar/P07-S11.png`.

Planla birlikte kaydedilenler: `prompts/README.md`, `docs/04-database-design.md` (side alanı), `docs/06-authentication-authorization.md` (P07 yazmaları), `docs/ekranlar/P07-taslak.png`, `docs/ekranlar/P07-zarf.gif`.

Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.
