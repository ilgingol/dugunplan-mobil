# P08 — Masa düzeni: S12

**Amaç:** S07'deki Masa düzeni bölümünü aç. [S12 Masa düzeni](../docs/02-functional-requirements.md) ekranı masaları yukarıdan bakılmış yuvarlak masalar olarak ya da liste olarak gösterir; "Geliyor" diyen davetli boş bir koltuğa yerleştirilir, masadan çıkarılır veya başka masaya taşınır; dolu masa seçilemez. S12'nin masa formu masa ekler, düzenler ve siler. tables için yazma kurallarını ve yazma yöntemlerini ekle; guests ve rsvps kurallarını koltuk bağlantısıyla birlikte yazılacak biçimde genişlet. S10 ve S11'de davetlinin masasını göster; masadaki davetli "Geliyor" dışına çevrilir veya silinirse koltuğunu aynı işlemde boşalt.

**Bağlam:**

- P07 tamamlandı; kod, telefon denemesi ve canlı kurallar bitti. P06 ve P07 uzak depoya henüz gönderilmedi. 1280 Dart ve 187 kural testi (3 bilerek atlanan) geçiyor. Önce şunları oku:
  - [ortak kurallar](00-ortak-kurallar.md) (O-1–O-10); bu dosyadaki her prompt onlarla birlikte uygulanır;
  - [çalışma kuralları](../AGENTS.md), docs/01–06 ve [rehber](README.md);
  - [P05](05-plan-ozeti.md): P-5.3 (seatingOf), P-5.4 (bölüm haritası), P-5.6 (hareket, GrowOnce), P-5.8 (bölümlerin hazır olma kuralı) ve P-5.9 (Masa düzeni kartı);
  - [P06](06-butce.md): yazma yöntemlerinin, kuralların ve yönlendirmenin kuruluşu; P-6.12'deki SummaryHero, HeroBar ve PiggyHalo;
  - [P07](07-davetliler.md): P-7.1 (guest_rules), P-7.3 (guests ve rsvps kuralları), P-7.5 (özet kutuları, arama alanı, avatar), P-7.6 (S10), P-7.7 (yanıt penceresi) ve P-7.8 (S11).
- **Taslak:**
  - Görünüm kullanıcıyla iki sürümde belirlendi ve onaylandı: [P08 ekran taslağı](../docs/ekranlar/P08-taslak.png) ve boş ekrandaki çizimin hareketi [P08-masa.gif](../docs/ekranlar/P08-masa.gif). O-2 geçerlidir. Taslağın tarayıcı dosyası yerel yazı tipi ve dosya yolları içerdiği için kaydedilmez (P-6.12 ve P07'deki gibi).
  - Kullanıcı ilk sürümdeki masaları beğenmedi ("masalar kötü olmuş şekli"). İkinci sürümde masa çizimi değişti: arkalıklı sandalyeler masaya döner, masa krem örtülüdür, dolu yerlerde tabak, ortada çiçek vardır; masa adı çizimin altına alındı. Çizimin geometrisi P-8.5'te sayılarıyla yazılıdır; bu planın parçasıdır.
  - Taslakla bilinen farklar; P-8.10 karşılaştırmasında beklenen farklar olarak yazılır:
    - kartların köşesi O-6'daki 16 dp'dir (taslakta 20);
    - Plan ve Liste seçicisi 48 dp'dir; seçili bölme gölgesiz, 1 dp cardLine çerçevelidir (taslakta 44 dp ve gölgeli);
    - kişi ekleme penceresinin başlığı "Kişi ekle", masa adı alt satırdadır; taşıma penceresinin başlığı "Başka masaya taşı", davetlinin adı alt satırdadır. Taslaktaki "Masa 2'ye kişi ekle" ve "Ayşe Yılmaz'ı taşı" kullanıcının yazdığı adlara Türkçe ek getirir; ek, adın son sesine göre değiştiği için güvenilir biçimde üretilemez;
    - bir seferde en çok 5 kişi yerleştirilir (P-8.3'teki sınır); taslakta sınır yoktu;
    - masasız şeridindeki sayı kişi ekleme penceresinin adaylarıyla aynıdır (bekleyen yazmalar dahil); özet kartındaki "masasız" kutusu yalnız onaylı veriyi sayar, bu yüzden internet yokken ikisi farklı olabilir;
    - masalar adlarına göre Türkçe sırayla, adlardaki sayılar sayı olarak sıralanır ("Masa 2", "Masa 10"'dan önce); taslaktaki sıra örnektir;
    - masa penceresinde bütün oturanlar kaydırılarak görünür; taslaktaki "ve 3 kişi daha" yalnız görseldir;
    - masa penceresinde "Kişi ekle" yalnız boş koltuk ve yerleştirilecek kişi varsa görünür;
    - masayı silme S12'nin masa formundadır; onay ekranın ortasında açılan confirmDialog'dur;
    - taslağın son ekranındaki bilgi notu yalnız açıklamadır, uygulamada yoktur; onay penceresinin metni P-8.8'deki gibidir;
    - simgeler Material karşılıklarıdır; yüzen düğme Material 3'ün 56 dp yüksekliğindedir.
- **Ekran kimliği:** docs/02'de S13 P09'un Görevler ekranıdır. Masa formu ayrı ekran kimliği almaz; "S12 masa formu" diye anılır ve S12'nin altında kendi rotasıyla açılır.
- **Koltuk yalnız "Geliyor" diyene aittir:** docs/02 "Katılacak kişiyi boş bir yere ata" der; docs/04 "Yanıt olumsuza dönerse koltuğu aynı işlemde boşalt" der. Bu planda masalı davetlinin yanıtı "Geliyor" dışına (Bekliyor veya Gelmiyor) dönerse koltuk aynı işlemde boşalır. Böylece masadaki herkes "Geliyor" sayılır ve S07'deki "yerleşti" sayısı masadaki kişilerle aynı kalır. P07'nin kuralı yalnız Gelmiyor'u engelliyordu; P-8.3 bunu Bekliyor'u da kapsayacak biçimde genişletir.
- **Karşılıklı bağlantı:** Bir davetli bir masadaysa davetlinin tableId'si o masanın kimliğidir ve masanın guestIds listesinde davetlinin kimliği vardır; ikisi her zaman aynı toplu yazmada değişir (docs/04). Kapasite guestIds'in uzunluğudur. Kurallar her iki tarafı da denetler (P-8.3).
- **Eşzamanlı atama (docs/02 kabul örneği):** Masaya ekleme FieldValue.arrayUnion ile, çıkarma FieldValue.arrayRemove ile yazılır. Kurallar sonuç listesinin kapasiteyi aşmamasını ve çıkarılan kişinin gerçekten masadan ayrılmasını ister. 10 kişilik masada 9 kişi varken iki ayrı atama gelirse ikincisinin sonucu 11 kişi olur ve reddedilir; eski listeyle yazılmış bir atama ise birinci kişiyi listeden düşürmeye çalışacağı için reddedilir. Bu, P-8.9'daki kural testinde sınanır; telefonla sınanmaz.
- **Toplu yazma sınırı:** Firestore kuralları bir toplu yazmada en çok 20, tek belgede en çok 10 farklı belgeye bakabilir. Masaya her eklenen kişi için kural o kişinin davetli ve yanıt belgesine, kişinin eski tableId'si silinmiş bir masayı gösteriyorsa o masanın yokluğuna da bakar. Bu yüzden bir yerleştirme yazması en çok 5 kişi içerir (kullanıcı, düğün, masa ve 5 × 3 belge = 18; sınır 20). Masayı silmek oturanların hepsini (en çok 30) masasız yapar; bu yazmada kurallar yalnız silinen masaya baktığı için sınır yoktur.
- **Masa silme:** Kurallar masanın silinmesini guestIds'e bakmadan kabul eder (30 kişiye kuralla tek tek bakılamaz). Uygulama masayı oturanların tableId'sini kaldırarak aynı toplu yazmada siler. Başka bir yolla silinmiş masaya işaret eden davetli (sahipsiz tableId) masasız sayılır; böyle bir davetli yeniden yerleştirilebilir ve koltuğu bırakılırken yalnız tableId'si kalkar (P-8.1).
- **S07'nin görünümü değişmez:** P-5.4'teki bölüm haritasına tables satırı eklenir; S07'deki Masa düzeni kartı bu satırla S12'yi açar. Kartın alt metinleri P-5.9'daki gibidir. P-5.3'teki seatingOf yalnız bir noktada değişir: yerleşmiş sayılmak için davetlinin tableId'si okunan ve bekleyen yazması olmayan bir masanın kimliği olmalıdır (sahipsiz tableId sayılmaz; P-8.1). P05'in mevcut testleri bu değişiklikle değişmeden geçer. Sıradaki iş "Yakında" kalır.
- **Davetlilerle bağlantı (P07 kodunda değişiklik):** S10 ve S11 masaları da okur. Değişen parçalar yalnız P-8.8'de sayılanlardır: satırdaki masa adı, yanıt penceresindeki ve formdaki onay, silme metni ve GuestRepository'nin üç yazma yöntemine eklenen koltuk bırakma değişkeni.
- **Organizatörün yetkisi:** [docs/06](../docs/06-authentication-authorization.md) işlem matrisine göre çift ve atanmış organizatör masayı oluşturur, okur, günceller, siler (CRUD) ve davetli yerleştirir. S12 iki rolde aynıdır. Arşivli düğünde ikisi de yalnız görüntüler.
- P06 ve P07'deki parçalar taşınmadan kullanılır: SummaryHero, HeroBar, BudgetCard, PendingTag (budget_widgets.dart), PiggyHalo (piggy_bank.dart), GuestSearchField, GuestAvatar, GuestsErrorCard (zorunlu name değişkeniyle; guest_widgets.dart) ve guest_rules.dart'taki işlevler. Tek değişen parça GuestSummaryHero'nun kutu parçasıdır; genel hâle gelir (P-8.5).
- **Liste boyutu:** S12, P06 ve P07'deki gibi AccountScaffold'un kaydırılan sütununda kurulur; bütün kartlar birlikte çizilir. Düğün başına birkaç on masa için yeterlidir.
- Plan, kaydedilmeden önce konuşmayı görmeyen bağımsız bir ajana yalnız belgeler, taslak ve mevcut kodla incelettirildi. Ajan 12 bulgu bildirdi (1 engelleyici, 3 önemli, 8 küçük). Koda ilişkin iddiaları mevcut kodla doğrulandı ve hepsi bu metne işlendi. Ayrıntı çalışma kaydındadır.
- Telefon denemesi emülatörlerle yapılır (O-9). Canlı kurallar yalnız P-8.11 ile ve onayla yüklenir (O-10).

## Promptlar

<a id="p-81"></a>

### P-8.1 — Masa kuralları ve özet

```text
- P02'deki SeatingTable modeli (lib/features/seating/domain/seating_table.dart) değişmez: label 1–30 karakter, capacity 1–30, guestIds tekrarsız ve kapasiteyi aşmaz.
- Saf işlevler; Firebase ve Flutter içermez: lib/features/seating/domain/seating_rules.dart.
- seatBatchLimit = 5 (bir yerleştirme yazmasındaki en çok kişi; P-8.3).
- compareTableLabels(String a, String b):
  - iki ad nameKey (P-7.1) ile küçük harfe çevrilip rakam dizileri ve rakam dışı parçalar olarak bölünür;
  - parçalar sırayla karşılaştırılır: iki rakam dizisi sayı değeriyle (eşitse kısa olan önce: "2" "02"den önce), iki metin parçası P-7.1'deki compareGuestNames sırasıyla, rakam dizisi metin parçasından önce;
  - biri diğerinin başıysa kısa olan önce; eşitse a.compareTo(b);
  - örnek sıra: Aile, Arkadaşlar, Gençler, İş, Masa 2, Masa 10, Masa 10A.
- tableNameTaken(String ad, List<Synced<SeatingTable>> tables, {String? exceptId}): nameKey(collapse(ad)) aynı olan bir masa varsa true (bekleyenler dahil, exceptId hariç).
- defaultTableLabel(List<Synced<SeatingTable>> tables): k = masa sayısı + 1 (bekleyenler dahil); "Masa {k}" tableNameTaken ise k bir artırılır; ilk boş ad döner.
- tableViewsOf(tables, guests, rsvps) → List<TableView> (table: Synced<SeatingTable>, occupied: int, free: int, full: bool, seated: List<GuestRow>):
  - bekleyenler dahil bütün masalar, compareTableLabels sırasıyla, eşitlikte id;
  - occupied = guestIds.length; free = capacity − occupied; full = free == 0;
  - seated: guestIds'teki kimliklerden okunan davetlilere karşılık gelen satırlar (P-7.1'deki guestRowsOf'tan, bekleyenler dahil), compareGuestNames sırasıyla. Okunmamış kimlik listede gösterilmez ama occupied'a katılır.
- isSeated(Guest g, List<Synced<SeatingTable>> tables): g.tableId dolu ve bu kimlikte okunan bir masa varsa true. Sahipsiz tableId masasız sayılır.
- unseatedRows(guests, rsvps, tables) → List<GuestRow>: guestRowsOf'taki satırlardan durumu attending olan ve isSeated false olanlar (bekleyenler dahil); sıra compareGuestNames. "Kişi ekle" penceresinin adaylarıdır.
- seatingTotals(tables, guests, rsvps) → SeatingTotals (seats, occupied, seated, unseated, free, hasPending); yalnız onaylı veri (O-4):
  - seats: bekleyen yazması olmayan masaların capacity toplamı; occupied: aynı masaların guestIds uzunlukları toplamı; free = seats − occupied;
  - seated: P-5.3'teki seatingOf(...).seated (aşağıdaki değişiklikle); unseated = seatingOf(...).attending − seated;
  - hasPending: seatingOf(...).hasPending.
- P-5.3'teki seatingOf'ta tek değişiklik: seated, geliyor durumundaki, bekleyen yazması olmayan ve tableId'si bekleyen yazması olmayan okunmuş bir masanın kimliği olan davetli sayısıdır. Diğer alanlar ve P-5.9'daki metinler değişmez.
- seatReleaseOf(Guest g, List<Synced<SeatingTable>> tables) → SeatRelease?: g.tableId null ise null; g.tableId'li masa okunmuşsa SeatRelease(g.tableId); okunmuş masalarda yoksa SeatRelease(null) (yalnız davetlinin tableId'si kalkar). Yalnız masa akışı en az bir görüntü vermişken çağrılır (P-8.8); olmayan masa belgesine yazılan update bütün toplu yazmayı düşüreceği için masalar bilinmeden karar verilmez.
- SeatRelease (lib/features/seating/domain/seat_release.dart): const SeatRelease(String? tableId); == ve hashCode tableId'yi kapsar.
- Metinler: seatCountLabel(occupied, capacity) "{occupied}/{capacity}"; freeLabel(free) "{free} boş koltuk"; full için "Dolu".
```

<a id="p-82"></a>

### P-8.2 — Yazma yöntemleri

```text
- TableRepository'ye eklenir (watchTables değişmez):
  - String newTableId(): tables koleksiyonunda collection.doc().id;
  - Future<void> createTable(SeatingTable table): tables/{id} belgesine table.toMap() yazar (set); guestIds boş listedir (aksi ArgumentError, Firestore'a gönderilmez);
  - Future<void> updateTable(String tableId, {required String label, required int capacity}): yalnız label ve capacity alanlarını update ile yazar; guestIds'e dokunmaz. Değerler yazmadan önce SeatingTable doğrulamasıyla aynı sınırlardan geçer;
  - Future<void> seatGuests(String tableId, List<String> guestIds): 1–seatBatchLimit kişi (aksi ArgumentError); tek WriteBatch: tables/{tableId} update {guestIds: arrayUnion(guestIds)} ve her kişi için guests/{id} update {tableId: tableId};
  - Future<void> moveGuest(String guestId, {required String fromTableId, required String toTableId}): tek WriteBatch: eski masada arrayRemove([guestId]), yeni masada arrayUnion([guestId]), guests/{guestId} update {tableId: toTableId};
  - Future<void> unseatGuest(String guestId, String tableId): tek WriteBatch: masada arrayRemove([guestId]), guests/{guestId} update {tableId: FieldValue.delete()};
  - Future<void> deleteTable(String tableId, List<String> guestIds): tek WriteBatch: tables/{tableId} delete ve guestIds'teki her kişi için guests/{id} update {tableId: FieldValue.delete()}.
- GuestRepository'nin üç yazma yöntemine isteğe bağlı SeatRelease? seat değişkeni eklenir; verilmezse P-7.2'deki davranış değişmez:
  - saveGuest(Guest guest, {RsvpStatus? status, SeatRelease? seat}): seat verilmişse guest.tableId null olmalıdır (çağıran copyWith(clearTableId: true) ile verir; aksi ArgumentError); seat.tableId doluysa aynı toplu yazmada tables/{seat.tableId} update {guestIds: arrayRemove([guest.id])};
  - setStatus(String eventId, String guestId, RsvpStatus status, {SeatRelease? seat}): seat verilmişse tek WriteBatch: rsvps/{guestId} set {eventId, status}, guests/{guestId} update {tableId: FieldValue.delete()} ve seat.tableId doluysa masada arrayRemove([guestId]);
  - deleteGuest(String guestId, {required bool hasRsvp, SeatRelease? seat}): seat.tableId doluysa aynı toplu yazmada masada arrayRemove([guestId]).
- Future'lar sunucu onayıyla tamamlanır (O-5). FirebaseException mapDataError ile DataException'a çevrilir (koleksiyon adı yazmanın ana belgesidir: masa yöntemlerinde tables, davetli yöntemlerinde guests veya rsvps); diğer hatalar unknown olur.
- FirestoreTableRepository ve FirestoreGuestRepository bu yöntemleri uygular. Diğer depolar değişmez. Firestore türleri yalnız data katmanındadır.
```

<a id="p-83"></a>

### P-8.3 — Yazma kuralları

```text
- firebase/firestore.rules dosyasına P08 bölümü eklenir. P02–P07 kuralları yalnız aşağıda sayılan yerlerde değişir.
- Dosya başındaki açıklamaya eklenecek metin: "P08: tables için sahibin ve atanmış organizatörün yazması; davetlinin tableId'si ile masanın guestIds listesi aynı toplu yazmada değişir; kapasite ve karşılıklı bağlantı denetlenir; koltuk yalnız Geliyor yanıtlı davetliye aittir; arşivli düğünde yazma kapalı (P-8.3)."
- tablePath(id): /databases/$(database)/documents/tables/$(id).
- validTable(): alanlar yalnız ve tam olarak eventId, label, capacity ve guestIds; eventId metin; validText(label, 1, 30); capacity int ve 1–30; guestIds liste; guestIds.size() <= capacity; guestIds.toSet().size() == guestIds.size().
- seatedHere(gid, tid): existsAfter(guestPath(gid)) && getAfter(guestPath(gid)).data.get('tableId', null) == tid.
- leftHere(gid, tid): !existsAfter(guestPath(gid)) || getAfter(guestPath(gid)).data.get('tableId', null) != tid.
- tables/{id}:
  - create: canWriteEvent(request.resource.data.eventId), validTable() ve guestIds.size() == 0;
  - update: canWriteEvent(resource.data.eventId), eventId değişmez, validTable(); added = yeni guestIds.removeAll(eski guestIds), removed = eski guestIds.removeAll(yeni guestIds); (added.size() == 0 && removed.size() <= 1) || (removed.size() == 0 && added.size() <= 5); removed.size() == 0 || leftHere(removed[0], id); her i = 0–4 için added.size() <= i || seatedHere(added[i], id) (kısa devre ile; beş koşul ayrı ayrı yazılır). Kural dilinde let yalnız işlev içinde kullanılabildiği için added ve removed bir işlevde (ör. seatChangeValid(id)) hesaplanır;
  - delete: canWriteEvent(resource.data.eventId);
  - get ve list P-5.2'deki gibi.
- seatFreed(gid, t): t == null || !existsAfter(tablePath(t)) || !(gid in getAfter(tablePath(t)).data.guestIds).
- seatTaken(gid, t): t == null || (existsAfter(tablePath(t)) && getAfter(tablePath(t)).data.eventId == request.resource.data.eventId && gid in getAfter(tablePath(t)).data.guestIds && existsAfter(rsvpPath(gid)) && getAfter(rsvpPath(gid)).data.status == 'attending').
- P07 bölümünde değişenler:
  - validGuest()'e eklenir: tableId varsa metin;
  - guests update: P07'deki "tableId değişmez" koşulunun yerine: eski = resource.data.get('tableId', null), yeni = request.resource.data.get('tableId', null); eski == yeni || (seatFreed(id, eski) && seatTaken(id, yeni)). Diğer koşullar (canWriteEvent, eventId değişmez, validGuest) aynı kalır;
  - guests delete: P07'deki "tableId yok" koşulunun yerine seatFreed(id, resource.data.get('tableId', null)); diğer koşullar aynı;
  - seatAllows(id): request.resource.data.status == 'attending' || getAfter(guestPath(id)).data.get('tableId', null) == null (P07'de yalnız declined engelleniyordu);
  - açıklama satırları buna göre güncellenir; guests create değişmez (yeni davetli masasızdır).
- tables bloğundaki "allow create, update, delete: if false" satırı yukarıdaki kurallarla değiştirilir. tasks değişmez. firebase/tests/plan.test.mjs'in başındaki açıklama tables'ın P08'de açıldığını yazacak biçimde güncellenir.
- Böylece: masaya yalnız masayı gösteren davetli eklenir; masadan çıkan davetli masayı göstermez; davetli yalnız onu listesinde tutan, aynı düğündeki bir masayı gösterebilir ve o an yanıtı Geliyor olmalıdır; koltuklu davetlinin yanıtı Geliyor dışına çevrilemez ve masasında oturan davetli silinemez (koltuk aynı yazmada boşalmadıkça).
- Bilinen sınır: yetkili bir kullanıcı uygulama dışından masayı oturanları güncellemeden silip aynı kimlikle boş masa oluşturursa, eski tableId'yi taşıyan davetliyi yalnız masaya arrayUnion yazarak yeniden oturtabilir; bu yazmada yanıt denetlenmez, çünkü masa işlemine her kişi için yanıt denetimi eklemek tek belgedeki 10 erişim sınırını aşar. Uygulama bu yolu kullanmaz; yazma yalnız sahip ve atanmış organizatöre açıktır.
```

<a id="p-84"></a>

### P-8.4 — Yönlendirme ve bölüm haritası

```text
- Paths'e eklenir:
  - seating(id) '/dugunler/$id/masalar', newTable(id) '/dugunler/$id/masalar/yeni', table(id, tableId) '/dugunler/$id/masalar/$tableId';
  - organizerSeating(id), organizerNewTable(id), organizerTable(id, tableId): aynı uzantılar '/organizator/$id' altında.
- Rotalar P-6.4 ve P-7.4'teki gibi üst düzeydir ve push ile açılır. S12 MaterialPage, masa formu fullscreenDialog: true olan MaterialPage'dir. 'yeni' rotası ':tableId' rotasından önce tanımlanır. Animasyon azaltmada NoTransitionPage (O-7).
- redirectFor'daki izinli yollara eklenir: couple için _isSection(location, Paths.events, 'masalar'); organizer için _isSection(location, Paths.organizer, 'masalar'). Tablonun diğer satırları değişmez.
- plan_links.dart: openSeating(context, id) openGuests ile aynı biçimde rolü okur; couple → Paths.seating(id), organizer → Paths.organizerSeating(id); rol null veya başka bir rolse hiçbir şey yapılmaz. defaultPlanLinks = {budget: openBudget, guests: openGuests, tables: openSeating}.
- S12 ve masa formu rol değişince P-4.6'daki gibi kapanır.
```

<a id="p-85"></a>

### P-8.5 — Görsel tasarım, masa çizimi ve hareket

```text
- Onaylanan taslaktaki görünümü uygula; O-6 ve O-7 geçerlidir. Parçalar lib/features/seating/presentation/widgets/ altında olur. Palette'e yeni renk eklenmez.
- Simgeler: masa ekle add, Plan table_restaurant_outlined, Liste view_list_outlined, masasız şeridi person_search_outlined, masayı düzenle edit_outlined, başka masaya taşı swap_horiz, masadan çıkar close, kişi ekle person_add_alt_outlined, arama search, masa adı alanı table_restaurant_outlined, kişi sayısını azalt remove, artır add, satır oku chevron_right, seçim kutusu check_box ve check_box_outline_blank, seçenek radio_button_checked ve radio_button_unchecked, sil delete_outline.
- Masa çizimi (TableDrawing; CustomPainter; değişkenler: capacity, filled, size S, detail = S >= 90, fill 0–1):
  - merkez c = S/2; masa yarıçapı R = 0,29S; sandalye merkezlerinin yarıçapı rc = 0,405S; sandalye genişliği w = min(0,13S, 2π·rc / capacity · 0,62);
  - k. sandalye (k = 0 … capacity−1) açı a = −90° + 360°·k / capacity noktasında (c + rc·cos a, c + rc·sin a), a − 90° döndürülmüş; k < filled ise dolu. Böylece dolu sandalyeler üstten başlayıp saat yönünde dizilir;
  - sandalye (yerel koordinatlar): oturak dikdörtgeni (−w/2, −h/2) köşeli, w × h, h = 0,78w, köşe 0,22w, 1,3 birim çizgi; arkalık dikdörtgeni (−0,58w, h/2 − 0,2b) köşeli, 1,16w × b, b = 0,3w, köşe b/2, 1 birim çizgi. Arkalık masadan dışarı bakar;
  - renkler: dolu oturak #7A3A52 (heroTop) zemin ve burgundy çizgi, dolu arkalık heroBottom zemin ve çizgi; boş oturak #FFFDFB zemin ve #D6C9CD çizgi, boş arkalık #EFE6E8 zemin ve #D6C9CD çizgi. fill < 1 iken dolu sandalyenin renkleri boş renklerden dolu renklere Color.lerp ile geçer;
  - masa: (c, c + 0,012S) merkezli R + 1 yarıçaplı burgundy %10 gölge dairesi; (c, c) merkezli R yarıçaplı #FFFAF3 daire, gold çizgi (detail ise 2, değilse 1,6 birim);
  - detail ise: R − 0,035S yarıçaplı #EAD9BD kesikli halka (1,2 birim, 2 dolu 3 boş); her dolu sandalyenin açısında, merkezden R − 0,085S uzaklıkta tabak: 0,046S yarıçaplı beyaz daire, catInvitation (#D9B88F) 1,1 birim çizgi ve içinde 0,026S yarıçaplı #EFE2CF 0,9 birim halka; tabakların opaklığı fill'dir;
  - detail ise ortada çiçek, k = S/105: merkezden 4,2k uzaklıkta, −90°'den başlayıp 72° aralıklı beş taç yaprağı (3,3k yarıçaplı #ECD3B0 daire); sap: (c − 9k, c + 5k) noktasından göreli (4k, −5k) denetim noktalı ve (8k, −k) bitişli ikinci derece eğri, #8FA37A, 1,6k birim, yuvarlak uç; orta: 2,8k yarıçaplı burgundy daire;
  - çizimin iç tonları (#FFFDFB, #D6C9CD, #EFE6E8, #FFFAF3, #EAD9BD, #EFE2CF, #ECD3B0, #8FA37A) yalnız çizimin içindedir ve Palette'e eklenmez;
  - süstür, anlamsal ağaçtan çıkarılır.
- Boş ekran çizimi (TableHalo; 210×190 birimlik alan; ekranda en çok 210 dp genişlikte, oran korunarak; arkasında PiggyHalo taşınmadan kullanılır). Çizim sırası:
  - gölge: elips merkez (105,182), yarıçap 70×6, #E8DFD6;
  - sekiz sandalye: k = 0–7, a = −90° + 45°·k, merkez (105 + 64·cos a, 95 + 64·sin a), w = 20, yukarıdaki sandalye çizimi; k = 0, 3 ve 6 dolu, diğerleri boş;
  - masa: (105,97) merkezli 45 yarıçaplı burgundy %10 gölge; (105,95) merkezli 44 yarıçaplı #FFFAF3 daire, 2,2 birim gold çizgi; 38 yarıçaplı #EAD9BD kesikli halka (1,4 birim, 2 dolu 3 boş); ortada k = 1,7 ile yukarıdaki çiçek;
  - üç yıldız, her biri kendi merkezinde ölçeklenir; yol "M0 -8l2.5 5.5 5.5 2.5-5.5 2.5-2.5 5.5-2.5-5.5-5.5-2.5 5.5-2.5z" merkezde (0,0): (22,30) ölçek 1 gold; (190,24) ölçek 0,8 gold; (194,150) ölçek 0,6 catInvitation;
  - süstür, anlamsal ağaçtan çıkarılır.
- Özet kartı (SeatingSummaryHero): P-6.12'deki SummaryHero (taşınmadan); içinde:
  - "Toplam" (13 sp, beyaz %85); 6 dp altında toplam koltuk (seats; Android serif 28 sp, beyaz) ve 4 dp sonra "koltuk" (13 sp, beyaz %75);
  - 13 dp altında HeroBar (P-6.12; fraction = occupied / seats, seats 0 ise 0; over false);
  - 11 dp altında üç kutu: "yerleşti" (seated), "masasız" (unseated), "boş koltuk" (free). Kutular P-7.5'teki özet kutularının biçimindedir, renk kutusu yoktur. GuestSummaryHero'daki kutu parçası (_HeroBox) renk kutusu isteğe bağlı olacak biçimde genel hâle getirilip guest_widgets.dart'tan dışa açılır; S10'un görünümü ve testleri değişmez;
  - hasPending ise kutuların 8 dp altında PendingTag;
  - anlamsal etiket "Toplam {seats} koltuk, {seated} kişi yerleşti, {unseated} kişi masasız, {free} boş koltuk" (bekliyorsa ", sunucuya gönderilmeyi bekliyor"); çubuk süstür;
  - metin karşıtlığı P-7.5'teki gibi ölçülür.
- Görünüm seçici (ViewToggle): özet kartının 14 dp altında; 48 dp yükseklik, zemin soonBox (taslakta #F3ECEE), köşe 14 dp, iç boşluk 3 dp; iki eşit bölme "Plan" ve "Liste" (simge 18 dp ve 6 dp sonra ad, 13,5 sp); seçili bölme beyaz zemin, köşe 11 dp, 1 dp cardLine çerçeve, burgundy orta kalınlık metin ve simge; seçili olmayan muted metin ve simge. Anlamsal olarak iki düğme, etiketleri "Plan görünümü" ve "Liste görünümü", seçili durumuyla.
- Masasız şeridi (UnseatedStrip; sayı unseatedRows.length, P-8.6): seçicinin 12 dp altında; noteBox zemin, köşe 16 dp, iç boşluk solda 12, sağda 4 dp, en az 48 dp; solda person_search_outlined 20 dp noteText; 10 dp sonra "{n} kişi henüz masada değil" (13 sp noteText; sayı ve "kişi" orta kalınlık); yazılabiliyorsa sağda "Yerleştir" metin düğmesi (burgundy, 13,5 sp orta kalınlık, 48 dp). Arşivde düğme yoktur.
- Plan görünümü: şeridin (yoksa seçicinin) 12 dp altında iki sütunlu ızgara, aralar 10 dp; her satırdaki iki kart IntrinsicHeight ile aynı yüksekliktedir:
  - masa kartı (TableTile): beyaz, köşe 16 dp, 1 dp cardLine, iç boşluk 10 dp; full ise zemin nextTint ve çerçeve nextLine; içinde ortalı TableDrawing (S = min(132, kartın iç genişliği), detail), 4 dp altında ad satırı: masa adı (Android serif 15 sp burgundy, tek satır, taşan "…") ve 4 dp sonra seatCountLabel (12,5 sp muted); bekleyen masada altında 4 dp aralıkla PendingTag;
  - full ise sağ üstte (üstten 9, sağdan 10 dp) "Dolu" etiketi: chipBox zemin, köşe 9 dp, iç boşluk 2×7 dp, 11 sp orta kalınlık dueText; karşıtlığı en az 4,5:1;
  - kartın tamamı tek düğmedir: anlamsal etiket "{ad}, {occupied} / {capacity} kişi" ve full ise ", dolu", bekliyorsa ", sunucuya gönderilmeyi bekliyor"; dokununca masa penceresi (P-8.7) açılır. Arşivde de açılır (yalnız görüntüleme).
- Liste görünümü: aynı yerde BudgetCard (iç boşluk yatay 14, dikey 2 dp); satırlar arası 1 dp divider; her satır en az 64 dp, tek düğme ve anlamsal etiketi masa kartıyla aynı:
  - solda 56 dp TableDrawing (detail yok); 12 dp sonra sütun: masa adı (14,5 sp ink, tek satır, taşan "…") ve full ise 6 dp sonra "Dolu" etiketi; 6 dp altında 6 dp yüksekliğinde çubuk (zemin soonBox, dolgu burgundy, köşe 3 dp; oran occupied / capacity; GrowOnce ile dolar; süstür);
  - 12 dp sonra sağda occupied (Android serif 17 sp ink) ve " / {capacity}" (12 sp muted); 4 dp sonra chevron_right 20 dp softIcon (süs); bekleyen masada satırın altında PendingTag.
- Plan görünümündeki çizimlerin fill değeri GrowOnce'tan gelir: dolu sandalyeler bir kez boş renkten dolu renge geçer, tabaklar belirir. Liste görünümündeki küçük çizimler ve pencerelerdeki çizimler fill = 1 ile çizilir.
- Masa ekle düğmesi: AccountScaffold'un floatingActionButton'ında FloatingActionButton.extended, add simgesi ve "Masa ekle"; zemin burgundy, metin beyaz, köşe 16 dp, 56 dp. Liste sonunda 88 dp boşluk.
- Pencerelerdeki seçim satırı (SeatPickRow ve TablePickRow): en az 56 dp, iç boşluk yatay 2 dp; aralarında 1 dp divider:
  - SeatPickRow: solda check_box (burgundy) veya check_box_outline_blank (softIcon) 24 dp; 12 dp sonra ad (14 sp ink) ve varsa altında sideLabel (12 sp muted); devre dışıyken simge lockedLine rengindedir, metin değişmez (O-6'daki soldurma kuralı); anlamsal olarak onay kutusu, etiketi "{ad}" (taraf varsa ", {taraf}"), seçili durumu ile;
  - TablePickRow: solda radio_button_checked (burgundy) veya radio_button_unchecked (softIcon) 22 dp; 12 dp sonra 40 dp TableDrawing (detail yok); 12 dp sonra masa adı (14 sp ink) ve altında full ise "Dolu", değilse freeLabel (12 sp muted); full satır devre dışıdır, radyo yerine lockedLine renkli radio_button_unchecked; anlamsal olarak tek seçimli grup, etiketi "{ad}, {Dolu ya da freeLabel}".
- Hata kartı: P-7.5'teki GuestsErrorCard taşınmadan, name: "Masa düzeni" ile kullanılır.
- İşlem sürerken devre dışı kalan öğelerin görünümü değişmez (O-6); yalnız dokunma kapanır ve işlemi basılan öğedeki ilerleme göstergesi veya "Kaydediliyor" gösterir.
- Hareket (O-7):
  - S12 tek PlanMotion ile kurulur (P-5.6); öğeler EntrySlot ile yerleştirilir.
  - Yerler: 0 arşiv notu (yoksa yer boş kalır); 1 özet kartı, boş görünümde çizim, yükleniyor veya hata kartı; 2 görünüm seçici ve masasız şeridi, boş görünümde başlık ve metin; 3 ızgara veya liste kartı, boş görünümde düğme. Masa ekle yüzen düğmesi 3. yerin aralığında Rise ile belirir.
  - HeroBar, listedeki çubuklar ve plan görünümündeki sandalye dolumu GrowOnce ile P-5.6'daki çubuklar gibi dolar; görünüm değişince sonradan görünenler kendi 400 ms'lik denetleyicisiyle dolar (O-7).
  - Boş ekran çiziminin kendi 650 ms'lik denetleyicisi vardır ve boş görünüm sayfada ilk kez göründüğü karede bir kez başlar (P-6.5'teki kumbara kuralı): masa ve gölgeler 0–195 ms'de (easeOutCubic) opaklık 0'dan 1'e ve ölçek 0,9'dan 1'e (merkez (105,95)); k. sandalye 195 + 32,5k ms'de başlayıp 117 ms'de (easeOutCubic) opaklık 0'dan 1'e ve ölçek 0,4'ten 1'e (kendi merkezinde); yıldızlar 507 ms'de başlayıp 98 ms'de (doğrusal) ölçek ve opaklık 0'dan 1'e. Aynı sayfada boş görünüm yeniden gelirse oynamaz. Son hâlde masa, sekiz sandalye ve yıldızlar görünür.
  - Görünüm değişikliğinde ve canlı veri değişikliğinde kartlar animasyonsuz değişir.
```

<a id="p-86"></a>

### P-8.6 — S12 Masa düzeni

```text
- lib/features/seating/presentation/seating_screen.dart, seating_view_model.dart ve seating_texts.dart.
- Başlık "Masa düzeni" ve geri düğmesi. Tek AccountScaffold (animate: false).
- Sayfa düğün belgesini EventRepository.watch(eventId) ile O-4'teki kurallarla, masaları watchTables, davetlileri watchGuests ve yanıtları watchRsvps ile dinler. Abonelikler sayfa açılınca kurulur.
- Yazılabilir: düğün belgesi gelmiş ve arşivli değil. Okuyabilen herkes yazabilir; rol farkı yoktur.
- Veri P-5.8'deki Masa düzeni bölümünün kuralıyla hazır sayılır (ana akış masalar; davetliler ve yanıtlar ikinci akışlar).
- İçerik, düğün belgesi ve veri birlikte hazır olunca gösterilir. O zamana kadar yükleniyor görünür: 150 dp ve 220 dp iki yer tutucu (köşe 16, 10 dp aralık); anlamsal etiket "Masa düzeni yükleniyor".
- 10 saniye, hata metinleri ve Tekrar dene O-4'teki gibidir; {Ad} "Masa düzeni". Hata GuestsErrorCard'da (ad "Masa düzeni"), 1. yerde tek kart olarak görünür; Tekrar dene yalnız masa, davetli ve yanıt aboneliklerini yeniden başlatır.
- Arşivliyse en üstte InfoNote (archive_outlined) "Bu düğün arşivlendi. Masa düzeni yalnız görüntülenebilir." ve 10 dp altında içerik. Görünüm seçici arşivde de kullanılır.
- Durumlar (v = tableViewsOf; boş = v boş):
  - Boş:
    - ortada hale ve TableHalo; 16 dp altında "Henüz masa yok" (Android serif 22 sp, burgundy); 6 dp altında "Masaları ekle, “Geliyor” diyen davetlileri boş koltuklara yerleştir." (13,5 sp, muted, ortalı);
    - yazılabiliyorsa 22 dp altında tam genişlikte "Masa ekle" birincil düğmesi (PrimaryButton, add); yüzen düğme bu durumda yoktur;
    - arşivliyse metin "Bu düğün için masa eklenmedi." ve düğme yok.
  - Diğer durumlarda (yalnız bekleyen masalar olsa da) sırasıyla özet kartı (seatingTotals), görünüm seçici, unseatedRows boş değilse masasız şeridi (sayısı unseatedRows.length), plan veya liste görünümü; yazılabiliyorsa yüzen düğme.
- Görünüm seçimi sayfaya özeldir, kaydedilmez; varsayılan Plan.
- Masa kartına veya satırına dokunmak masa penceresini açar; Masa ekle masa formunu yeni masa için açar; şeritteki Yerleştir masa seçme penceresini (P-8.7, yerleştirme kipi) açar.
- Masa formundan ve pencerelerden dönünce sayfa yeniden yüklenmez; canlı akış değişikliği gösterir.
```

<a id="p-87"></a>

### P-8.7 — Masa penceresi, kişi ekleme ve masa seçme

```text
- Üç pencere de showModalBottomSheet'tir: isScrollControlled true, içerik kaydırılabilir (en çok ekran yüksekliğinin %90'ı), zemin beyaz, üst köşeler 28 dp, enableDrag false, showDragHandle false, iç boşluk yatay 22, üst 20, alt 22 dp. Dışına dokunma ve geri tuşu Navigator.maybePop ile kapatır; işlem sürerken PopScope(canPop: false) ikisini de engeller. Varsa en üstte ErrorBox (yazma hatası metinleri O-5'teki gibidir; yerleştirme, taşıma ve kişi eklemede permissionDenied için "Yerleştirilemedi. Masa dolmuş veya değişmiş olabilir; listeyi kontrol edip tekrar dene."). Pencere açıkken masa silinirse veya düğün arşivlenirse pencere kapanır.
- Masa penceresi (TableSheet):
  - üst satır: 64 dp TableDrawing (detail yok), 14 dp sonra masa adı (18 sp orta kalınlık) ve 3 dp altında "{occupied} / {capacity} kişi · {freeLabel}" ya da full ise "{occupied} / {capacity} kişi · Dolu" (13 sp muted); yazılabiliyorsa sağda edit_outlined düğmesi (anlamsal etiket "Masayı düzenle", 48 dp): pencereyi kapatır ve masa formunu düzenleme için açar;
  - 8 dp altında oturanlar (TableView.seated): her satır en az 56 dp; GuestAvatar (38 dp), 12 dp sonra ad (14 sp ink, tek satır, taşan "…") ve varsa sideLabel (12 sp muted); bekleyen satırda altında PendingTag; yazılabiliyorsa sağda swap_horiz (anlamsal etiket "Başka masaya taşı: {ad}") ve close (anlamsal etiket "Masadan çıkar: {ad}") düğmeleri, 48 dp, fieldIcon; satırlar arası 1 dp divider;
  - kimse yoksa "Bu masada henüz kimse yok." (13 sp muted, 16 dp dikey boşluk);
  - yazılabiliyor, free > 0 ve unseatedRows boş değilse 12 dp altında tam genişlikte "Kişi ekle" çerçeveli düğmesi (SecondaryButton, person_add_alt_outlined): kişi ekleme penceresini açar (masa penceresi açık kalır); free > 0 ama aday yoksa "Yerleştirilecek kişi yok." (13 sp muted);
  - Masadan çıkar: unseatGuest(guestId, tableId) onaysız yazılır (geri alınabilir bir işlemdir); basılan düğmede 20 dp ilerleme göstergesi, bütün düğmeler devre dışı; onayda veya 10 saniyede düğmeler yeniden etkinleşir ve pencere açık kalır (liste canlı akışla güncellenir); hata ErrorBox'ta;
  - Başka masaya taşı: masa seçme penceresini taşıma kipinde açar (masa penceresi açık kalır).
  - Arşivde düzenle, taşı, çıkar ve Kişi ekle yoktur; satırlar dokunulamaz.
- Kişi ekleme penceresi (SeatPickerSheet):
  - başlık "Kişi ekle" (18 sp orta kalınlık); 3 dp altında "{masa adı} · {freeLabel}" (13 sp muted); 12 dp altında GuestSearchField (P-7.5; ipucu "Ad ara");
  - 8 dp altında adaylar: unseatedRows içinden matchesSearch'e (P-7.1) uyanlar, SeatPickRow olarak; seçim sayfaya özeldir; arama değişince seçim korunur;
  - en çok m = min(free, seatBatchLimit) kişi seçilebilir; m kişi seçiliyken seçili olmayan satırlar devre dışıdır;
  - aday yoksa "Yerleştirilecek kişi yok. Davetliler ekranında “Geliyor” seçilen kişiler burada görünür." (13 sp muted, ortalı); aramaya uyan yoksa "Aramanla eşleşen kişi yok.";
  - altta (içerikle birlikte kayar) 12 dp boşluktan sonra ortalı bilgi satırı (12,5 sp muted): seçim yoksa free > seatBatchLimit ise "Bir seferde en çok 5 kişi yerleştirilir." değilse boş; seçim varsa "{k} kişi seçildi · {free − k} boş koltuk kalır"; 10 dp altında tam genişlikte "Yerleştir ({k})" birincil düğmesi (k = 0 iken "Yerleştir" ve devre dışı);
  - Yerleştir'de seatGuests(tableId, seçilen kimlikler, ekrandaki sırayla); düğme "Yerleştiriliyor", seçim ve diğer düğmeler devre dışı; onayda veya 10 saniyede pencere kapanır; hata olursa pencere açık kalır, seçim korunur ve ErrorBox'ta metin görünür;
  - pencere açıkken seçilen bir kişi aday olmaktan çıkarsa (yerleşir, yanıtı değişir, silinir) seçimden düşer; masa dolarsa (free 0) pencere kapanır.
- Masa seçme penceresi (TablePickerSheet), iki kip:
  - taşıma kipi: başlık "Başka masaya taşı"; alt satır "{davetli adı} · şu an {masa adı}"; liste: davetlinin masası dışındaki bütün masalar (tableViewsOf sırasıyla) TablePickRow olarak; altta 12 dp sonra "Taşı" birincil düğmesi (seçim yokken devre dışı); Taşı'da moveGuest(guestId, fromTableId, toTableId); düğme "Taşınıyor"; onayda veya 10 saniyede pencere kapanır ve masa penceresine dönülür; hata ErrorBox'ta;
  - yerleştirme kipi (şeritteki Yerleştir): başlık "Masa seç"; alt satır "{unseatedRows.length} kişi henüz masada değil"; liste bütün masalar; düğme "Devam" (seçim yokken devre dışı): pencereyi kapatır ve seçilen masa için kişi ekleme penceresini açar;
  - iki kipte de full masa seçilemez; hiçbir masada boş koltuk yoksa listenin altında "Boş koltuk yok. Yeni masa ekle veya bir masanın kişi sayısını artır." (13 sp muted);
  - bekleyen masa listede vardır ve seçilebilir.
```

<a id="p-88"></a>

### P-8.8 — S12 masa formu ve davetlilerle bağlantı

```text
- lib/features/seating/presentation/table_form_screen.dart.
- Başlık yeni masada "Yeni masa", düzenlemede "Masayı düzenle"; solda close düğmesi (anlamsal etiket "Kapat") kaydetmeden kapatır. İşlem sürerken close devre dışıdır ve geri tuşu sayfayı kapatmaz (PopScope).
- Sayfa düğün belgesini O-4'teki kurallarla ve masaları watchTables ile dinler. Düğün belgesi arşivliyse sayfa kapanır ve S12'ye dönülür.
- AccountScaffold'un 24 dp kenar boşluğu; form kartı yoktur (P-6.8 ve P-7.8 gibi). Gruplar arası 14 dp. Sırasıyla:
  - varsa ErrorBox;
  - ad alanı: AccountField, kendi etiketi "Masa adı", table_restaurant_outlined, maxLength 30, showCounter true, TextCapitalization.sentences; yeni masada defaultTableLabel ile dolu gelir: masalardan sunucu görüntüsü veya masa içeren önbellek görüntüsü gelmeden "Masa 1" yazılıdır; böyle bir görüntü ilk geldiğinde kullanıcı alana henüz dokunmadıysa ad bir kez defaultTableLabel ile yenilenir (O-4). Masa akışı hata verirse ad olduğu gibi kalır ve aynı ad denetimi okunan masalarla yapılır; ekran hata göstermez;
  - "Kişi sayısı" grup etiketi (P-7.5'teki GroupLabel), 4 dp altında sayı seçici: 56 dp yükseklik, zemin fieldFill, köşe 16 dp, iç boşluk yatay 6 dp; solda remove, sağda add düğmesi (görünür 44 dp beyaz daire, 1 dp cardLine çerçeve, burgundy 22 dp simge, dokunma alanı 48 dp; anlamsal etiketleri "Kişi sayısını azalt" ve "Kişi sayısını artır"); ortada değer (Android serif 24 sp ink) ve 4 dp sonra "kişi" (13 sp muted); ortadaki değer anlamsal olarak "Kişi sayısı, {n} kişi" ve artırma ve azaltma eylemleriyle sunulur;
  - 6 dp altında "1 ile 30 arasında. Oturan kişi sayısının altına inilemez." (12,5 sp muted);
  - 18 dp altında ortalı önizleme: 150 dp TableDrawing (capacity seçili değer, filled oturan sayısı, detail, fill 1) ve 4 dp altında P-8.5'teki ad satırı (yazılan ad, collapse; boşsa yalnız sayı); süstür;
  - 18 dp altında "Kaydet" birincil düğmesi;
  - düzenlemede 6 dp altında ortalı "Masayı sil" metin düğmesi (delete_outline, error, 48 dp).
- Kişi sayısı: yeni masada başlangıç 10; en küçük değer max(1, oturan sayısı = son okunan guestIds.length), en büyük 30; sınırdaki düğme devre dışıdır. Okunan oturan sayısı seçili değerin üstüne çıkarsa değer en küçük değere çıkar.
- Alan hataları ilk gönderimde çıkar, sonra yazdıkça güncellenir (P-4.9): ad collapse'tan sonra boşsa "Masa adını yaz."; tableNameTaken(ad, masalar, exceptId: düzenlenen kimlik) ise "Bu adda bir masa var.".
- Yeni masa: sayfa açılınca newTableId bir kez alınır; hata sonrası yeniden gönderimde aynı kimlik kullanılır; Kaydet'te createTable(SeatingTable(id, eventId, label: collapse(ad), capacity, guestIds: [])); onayda veya 10 saniyede sayfa kapanır ve S12'ye dönülür.
- Düzenleme:
  - masa kimliğinden bulunur; önbellekten gelen ve masayı içeren görüntü beklemeden kullanılır (O-4); o zamana kadar alanlar yerine 200 dp yer tutucu (köşe 16), anlamsal etiket "Masa yükleniyor";
  - sunucu görüntüsünde masa yoksa veya 10 saniyede bulunamazsa sayfa kapanır ve S12'ye dönülür; form dolmadan akış hata verirse yer tutucunun yerinde O-4'teki hata metni ({Ad} "Masa") ve Tekrar dene;
  - alanlar bir kez dolar; sonraki görüntüler yazılanları değiştirmez (oturan sayısı ve en küçük değer güncellenir);
  - Kaydet yalnız ad (collapse) veya kişi sayısı son değerden farklıysa etkindir; updateTable(tableId, label, capacity); onayda veya 10 saniyede sayfa kapanır.
- Kaydetme sırasında O-5: "Kaydediliyor", bütün düğmeler devre dışı, alanlar düzenlenebilir; hata olursa sayfa açık kalır ve girilenler korunur. Düzenlemede permissionDenied için metin "Kaydedilemedi. Masadaki kişi sayısı değişmiş olabilir; tekrar dene." (form açıkken biri yerleştirdiyse kurallar kapasiteyi reddeder); diğer hatalar O-5'teki gibidir.
- Silme: confirmDialog başlık "Masayı sil?"; metin oturan yoksa "“{ad}” silinecek. Bu işlem geri alınamaz.", varsa "“{ad}” silinecek; oturan {n} kişi masasız kalır. Davetliler silinmez. Bu işlem geri alınamaz."; onay "Sil", confirmColor error. Onaylanınca deleteTable(tableId, masanın son okunan guestIds'i); "Masayı sil" "Siliniyor" olur ve bütün düğmeler devre dışıdır; onayda veya 10 saniyede sayfa kapanır; hata ErrorBox'ta.
- SnackBar kullanılmaz.
- Davetlilerle bağlantı (P07 ekranlarında yalnız şu değişiklikler):
  - S10 ve S11 masaları da watchTables ile dinler. Masa akışı ekranın hazır olmasını beklemez; hatası ekranı değiştirmez (masa adları görünmez).
  - Koltuk bırakan işlemler (aşağıdaki üç durum) masa akışı henüz görüntü vermemişse veya hata vermişse yazılmaz: onay penceresi açılmaz, işlemin yapıldığı yerin ErrorBox'ında "Masa bilgisi yüklenemedi. Biraz sonra tekrar dene." görünür (yanıt penceresinde pencerenin, S11'de formun hata kutusu). Masa akışı henüz görüntü vermemişse, görüntü gelince işlem yeniden denenebilir. Hata vermişse masa akışı için ayrı Tekrar dene yoktur; akış sayfa yeniden açılınca kurulur ve o zamana kadar bu işlemler yapılamaz.
  - S10 satırının ikinci satırı: varsa sideLabel, varsa masa adı (isSeated ise davetlinin masasının adı), varsa formatPhone; aralarında " · ". Satırın anlamsal etiketi "{ad}", varsa ", {sideLabel}", varsa ", {masa adı}", sonra ", {durum}" (bekliyorsa ", sunucuya gönderilmeyi bekliyor").
  - Yanıt penceresi (P-7.7): davetlinin tableId'si doluysa ve seçilen yanıt Geliyor değilse önce confirmDialog: başlık "Masadan çıkarılsın mı?", metin "“{ad}” için ayrılan koltuk ({masa adı}) boşalacak." (masa adı bilinmiyorsa parantezsiz), onay "{durum} yap" (ör. "Gelmiyor yap"), confirmColor burgundy. Vazgeç'te hiçbir şey yazılmaz ve pencere açık kalır. Onayda setStatus(eventId, guestId, durum, seat: seatReleaseOf(davetli, masalar)); sonrası P-7.7'deki gibidir.
  - S11 (P-7.8): düzenlemede davetlinin tableId'si doluysa, ilk yanıt Geliyor ve seçili yanıt Geliyor değilse Kaydet'te önce aynı onay; onayda saveGuest(davetli.copyWith(..., clearTableId: true), status: seçili yanıt, seat: seatReleaseOf(...)). Diğer durumlarda P-7.8'deki gibi tableId korunur.
  - Davetliyi silme (P-7.8): davetlinin tableId'si doluysa onay metni "“{ad}” ve yanıtı silinecek; ayrılan koltuk ({masa adı}) boşalacak. Bu işlem geri alınamaz." (masa adı bilinmiyorsa parantezsiz); deleteGuest(kimlik, hasRsvp: ..., seat: seatReleaseOf(...)).
```

<a id="p-89"></a>

### P-8.9 — Testler

```text
- O-8 geçerlidir. test/plan/fakes.dart'taki FakeTableRepository'ye yazma yöntemleri eklenir: newTableId 't{n}' döner; createTable, updateTable, seatGuests, moveGuest, unseatGuest ve deleteTable P-6.9'daki PendingWrite ile kaydedilir ve ack() veya fail() çağrılana kadar bekler. PendingWrite'a isteğe bağlı seat alanı (SeatRelease?) eklenir; FakeGuestRepository saveGuest, setStatus ve deleteGuest'te seat'i bu alana yazar. args demetlerinin biçimi değişmez; böylece P07 testlerindeki args denetimleri değişmeden geçer. Okuma akışları P05'teki Feed'lerdir.
- test/seating/seating_rules_test.dart: compareTableLabels örnekleri (Türkçe harfler, sayılar, "02", harf ekli sayı); tableNameTaken (büyük/küçük harf, fazla boşluk, exceptId); defaultTableLabel (boş liste, dolu ad atlanır); tableViewsOf (occupied, free, full, okunmamış kimlik, sıra); isSeated ve sahipsiz tableId; unseatedRows (yalnız Geliyor, masalılar hariç, sahipsiz tableId dahil, bekleyen dahil); seatingTotals (yalnız onaylı veri); seatReleaseOf'un üç durumu.
- test/plan/plan_rules_test.dart'a eklenir: seatingOf'ta sahipsiz tableId'li ve bekleyen masaya bağlı davetlinin yerleşmiş sayılmaması. Mevcut seatingOf testleri değişmeden geçer.
- test/seating/seating_screen_test.dart:
  - pumpApp'e links: defaultPlanLinks verilerek S07'deki Masa düzeni kartının S12'yi rolün yolunda açması (çift ve organizatör); Sıradaki işin "Yakında" kalması;
  - yer tutucu, önbellek kuralı, düğün belgesi gelmeden içeriğin gösterilmemesi, 10 saniye, üç hata metni, Tekrar dene'nin yalnız masa, davetli ve yanıt aboneliklerini yeniden kurması; düğün belgesinde network hatasında "Düğün yüklenemedi." (O-4);
  - boş görünüm ve düğmesi; arşivde düğmesiz metin;
  - özet sayıları ve yalnız onaylı veriyle hesaplanması; bekleme etiketi; masasız şeridi (görünme koşulu, sayı, arşivde düğmesiz);
  - Plan ve Liste geçişi, aynı masaların aynı sırayla görünmesi; "Dolu" etiketi; kartların anlamsal etiketi;
  - masa penceresi: oturanlar, boş masa metni, Masadan çıkar (onay, 10 saniye, hata, işlem sürerken düğmelerin devre dışı olması), Kişi ekle düğmesinin görünme koşulları, düzenle;
  - kişi ekleme: adaylar, arama, çoklu seçim, m sınırı (free ve 5), bilgi satırları, Yerleştir'in ekrandaki sırayla seatGuests çağırması, onay ve 10 saniyede kapanma, hata ve özel permissionDenied metni, aday düşmesi ve masa dolunca kapanma;
  - masa seçme: taşıma kipinde davetlinin masasının listede olmaması, dolu masanın seçilememesi, moveGuest çağrısı; yerleştirme kipinde Devam ile kişi ekleme penceresinin açılması; boş koltuk yok metni;
  - pencere açıkken masa silinince ve arşivde kapanma; organizatörde çiftle aynı düğmeler; arşivde not, yüzen düğme, Yerleştir ve pencere düğmeleri yok;
  - düğün belgesi permission-denied ve "belge yok" ile kapanma; SnackBar bulunmaması.
- test/seating/table_form_test.dart:
  - önerilen ad ve masalar geç gelince bir kez güncellenmesi; ad hataları, sayaç ve 30 sınırı; aynı ad hatası (kendisi hariç);
  - sayı seçici: 1 ve 30 sınırı, oturan sayısının altına inilememesi, oturan sayısı artınca değerin yükselmesi, anlamsal eylemler;
  - yeni masada tek kimlik ve yeniden gönderimde aynı kimlik; collapse edilmiş ad; boş guestIds;
  - düzenlemede ilk değerler, Kaydet'in yalnız değişiklikte etkin olması, updateTable'ın guestIds yazmaması; masa silinince ve 10 saniyede bulunamayınca kapanma; önbellekten hemen dolma ve akış hatasında hata metni;
  - silme onayının iki metni, Vazgeç, Sil ve deleteTable'a guestIds verilmesi, hata;
  - onay, 10 saniye, yazma hatasında girilenlerin korunması; işlem sürerken düğmelerin devre dışı olması ve iki hızlı dokunuşta deponun bir kez çağrılması; arşivli belgede kapanma.
- test/guests/ eklemeleri (P-8.8):
  - guests_screen_test: satırda masa adı ve anlamsal etiketi; masa akışı hatasında ekranın değişmemesi; yanıt penceresinde masalı davetli için onay (Vazgeç'te yazma yok; onayda seat ile setStatus; Geliyor'a dokunmada onay yok; masasız davetlide onay yok); sahipsiz tableId'de SeatRelease(null); masa akışı gelmemişken ve hata vermişken onay açılmadan "Masa bilgisi yüklenemedi…" metni ve yazma olmaması;
  - guest_form_test: Geliyor'dan Bekliyor'a geçen masalı davetlide onay ve clearTableId + seat ile saveGuest; ad değişikliğinde tableId'nin korunması; masalı davetlinin silme metni ve seat ile deleteGuest; masa akışı gelmemişken kayıt ve silmenin yazılmaması.
- test/seating/layout_test.dart (O-6): S12 plan, liste, boş, bekleyen, hata, yükleniyor, arşivli; üç pencere; masa formu yeni, düzenleme, hatalı; ölçü ve renkler (seçici 48 dp, şerit en az 48 dp, kart köşesi 16, dolu kart zemini nextTint, "Dolu" etiketinin karşıtlığı, liste satırı 64 dp, seçim satırları 56 dp, sayı seçici düğmeleri 48 dp dokunma alanı, yüzen düğme 56 dp); özet kartında karşıtlık; 360 dp ve 1,3 ölçekte 30 karakterlik masa adı, iki sütunlu ızgara, özet kutuları, pencereler ve sayı seçicinin taşmaması; çizimlerin anlamsal ağaçta olmaması.
- test/seating/motion_test.dart (O-7): 650 ms; yerlerin 60 ms aralığı; HeroBar, liste çubukları ve sandalye dolumunun GrowOnce ile dolması; boş ekran çiziminin masa, sandalye ve yıldız zamanları; boş görünüm geç gelince de baştan oynaması ve ikinci kez oynamaması; görünüm değişikliğinde kartların animasyonsuz değişmesi; disableAnimations.
- test/seating/table_drawing_test.dart: altın görüntüler test/goldens/table_drawing.png (yan yana 132 dp 10/7, 132 dp 8/8 ve 56 dp 6/0; 360×160), table_halo.png (boş ekran çiziminin son karesi) ve table_halo_start.png (başlangıç: hiçbir şey görünmez), 420×380; ilk üretimde taslaktaki çizim ve GIF'le gözle karşılaştırılır, farklar kayda yazılır.
- test/events/router_test.dart'a eklenir: P-8.4'teki izinli ve yönlenen yollar; S07 → S12 → masa formu yığını ve geri tuşu; açıkken rol değişimi. Bütçe ve davetli yollarının testleri değişmeden geçer.
- Kural testleri: firebase/tests/tables.test.mjs (O-8'deki bütün olumlu ve olumsuz durumlar):
  - masa oluşturma kabul; dolu guestIds ile oluşturma, ad 0 ve 31 karakter, kırpılmamış ad, kapasite 0, 31 ve ondalık, fazla ve eksik alan reddi;
  - ad ve kapasite güncelleme kabul; kapasiteyi oturan sayısının altına indirme, eventId değiştirme reddi;
  - yerleştirme (masa arrayUnion ve davetli tableId aynı toplu yazmada) 1 ve 5 kişiyle kabul; 6 kişiyle ret; eski tableId'leri beş farklı silinmiş masayı gösteren 5 kişinin yerleştirilmesi kabul (belge erişim sınırı içinde); yalnız masaya veya yalnız davetliye yazma reddi; Bekliyor veya Gelmiyor yanıtlı, yanıtsız ve başka düğündeki davetliyi yerleştirme reddi; kapasiteyi aşma reddi; tekrarlanan kimlik reddi;
  - eşzamanlı atama (docs/04, sorgu ve test planı): 10 kişilik masada 9 kişi varken iki ayrı kişinin yerleştirmesi Promise.allSettled ile aynı anda gönderilir; tam olarak biri kabul edilir; ardından masada 10 kişi olduğu ve reddedilen davetlide tableId bulunmadığı (yarım kayıt kalmadığı) doğrulanır. Ayrıca sırayla gönderilen iki yerleştirmede ikincisi (arrayUnion ile) ve eski listeyle (set ile) yazılmış ikinci yerleştirme reddedilir;
  - taşıma (iki masa ve davetli) kabul; dolu masaya taşıma ve yalnız iki masayı veya yalnız davetliyi yazma reddi;
  - masadan çıkarma (masa arrayRemove ve davetli tableId kaldırma) kabul; yalnız birini yazma reddi; bir yazmada iki kişi çıkarma reddi;
  - masa silme ve oturanların tableId'sini kaldırma kabul; 30 kişilik masanın silinmesi kabul; sahipsiz tableId'li davetlinin tableId'sini kaldırma ve yeniden yerleştirme kabul;
  - koltuklu davetlinin yanıtını Gelmiyor veya Bekliyor yapıp koltuğunu aynı yazmada boşaltma kabul; koltuğu boşaltmadan ret;
  - koltuklu davetliyi yanıtı ve koltuğuyla birlikte silme kabul; koltuğu boşaltmadan silme reddi;
  - arşivli düğünde bütün masa ve yerleştirme yazmalarının reddi; başka kullanıcıların reddi.
- Değişen önceki testler (yalnız bunlar):
  - firebase/tests/plan.test.mjs: ortak döngüdeki "sahip ve organizatör oluşturamaz, güncelleyemez, silemez" testi tables için de atlanır; tasks için kalır; dosya başındaki açıklama güncellenir;
  - firebase/tests/guests.test.mjs: hazırlıkta m2'nin masası (tables/t1, aynı düğün, guestIds ['m2']) de oluşturulur; böylece masalı davetliye ilişkin ret testleri tutarlı bir masayla çalışır. "masalı davetlinin yanıtı Gelmiyor yapılamaz; diğerleri yapılabilir" testi "masalı davetlinin yanıtı Gelmiyor veya Bekliyor yapılamaz" olur ve Bekliyor için de ret bekler;
  - test/plan/fakes.dart: FakeTableRepository'ye yazma yöntemleri, PendingWrite'a seat alanı ve FakeGuestRepository'nin seat'i oraya yazması;
  - test/budget/budget_screen_test.dart: "S07 Bütçe kartı rakamları gösterir ve çiftte S08'i açar" testinde "Yakında" sayısı 2'den 1'e iner; "varsayılan harita Bütçe ve Katılım'ı içerir" testi "varsayılan harita Bütçe, Katılım ve Masa düzeni'ni içerir" olur ve [PlanSection.budget, PlanSection.guests, PlanSection.tables] bekler;
  - test/guests/guests_screen_test.dart: "Katılım kartı S10'u çiftin yolunda açar; Masa düzeni ve Sıradaki iş Yakında kalır" testi "…; Sıradaki iş Yakında kalır" olur ve "Yakında" sayısı 2'den 1'e iner;
  - test/guests/guest_form_test.dart: "yanıt değişince yazılır; tableId korunur" testi (k2 masada ve Geliyor) P-8.8 ile çelişir. Test "masalı davetlinin yanıtı Bekliyor yapılınca onay sorulur; tableId kaldırılır ve seat ile kaydedilir" olur: masa akışına t1 (guestIds ['k2']) verilir, onay penceresi beklenir, kaydedilen davetlide tableId null, seat SeatRelease('t1') ve durum pending olur. tableId'nin korunması ayrı testte (yalnız ad değişince) sınanır.
- P05, P06 ve P07'nin yukarıdakiler dışındaki testleri değişmeden geçer.
```

<a id="p-810"></a>

### P-8.10 — Doğrulama ve kayıt

```text
- O-9 geçerlidir.
- Emülatörde iki test hesabı (çift ve organizatör) ve atanmış bir düğün kullanılır. Davetliler P07'deki gibi ASCII adlarla eklenir; en az beşi "Geliyor" olur.
- Senaryolar:
- 1. Çift: S07'de Masa düzeni kartı "Henüz masa yok" gösterir ve artık "Yakında" değildir → karta dokun → S12 boş görünüm; masa ve sandalyeler bir kez belirir.
- 2. Masa ekle → önerilen ad "Masa 1", kişi sayısı 4 → Kaydet → S12 plan görünümü; özet 4 koltuk, masasız şeridi Geliyor sayısını gösterir.
- 3. Şeritte Yerleştir → Masa 1 → üç kişi seç → Yerleştir → çizimde üç dolu sandalye ve tabak; özet ve S07 metni güncellenir.
- 4. İkinci masa ekle (2 kişilik) → masa penceresinden bir kişiyi ikinci masaya taşı; ikinci masa dolunca taşıma penceresinde "Dolu" ve seçilemez; bir kişiyi masadan çıkar.
- 5. Liste görünümüne geç → aynı masalar, sayılar ve çubuklar.
- 6. Masa formunda kişi sayısını oturanların altına indirmeye çalış → eksi düğmesi devre dışı; masa adını değiştir → kart güncellenir.
- 7. S10'da masalı davetlinin satırında masa adı görünür → yanıtını Gelmiyor yap → onay → S12'de koltuğu boşalmış ve kişi masasız sayılmaz (Geliyor değil).
- 8. Masalı bir davetliyi S11'den sil → koltuk boşalır; oturanı olan bir masayı sil → kişiler masasız şeridine döner, davetliler silinmez.
- 9. Organizatör: S21 → S07 → S12 → bir kişi yerleştirir; çiftin S12'sinde görünür.
- 10. Bağlantısız: uygulama yönlendirme yokken yeniden başlatılır → bir kişi yerleştir → 10 saniyede pencere kapanır, masa kartında bekleme etiketi; özet onaya kadar değişmez → yönlendirme kurulunca etiket kalkar ve özet güncellenir.
- 11. Çift düğünü arşivler → S12'de arşiv notu; yüzen düğme ve Yerleştir yok; masa penceresi açılır ama düğmesizdir.
- 12. Kullanıcı "Animasyonları kaldır" ayarını açarsa S12 hareketsiz açılır; istemezse "yapılmadı" yazılır.
- Eşzamanlı atama telefonda denenmez; P-8.9'daki kural testiyle sınanır ve bu kayıtta belirtilir.
- Ekran görüntüleri: docs/ekranlar/P08-S12.png (plan), P08-S12-liste.png (liste), P08-S12-bos.png (boş), P08-masa-penceresi.png (masa penceresi).
```

<a id="p-811"></a>

### P-8.11 — Canlı kurallar (onaya bağlı)

```text
- O-10 geçerlidir.
- Kurallar yüklenmezse canlı uygulamada S12'deki her yazma "Bu işlem için yetkin yok." hatası verir, çünkü canlıdaki tables yazma kuralları kapalıdır; okuma ve S07'deki Masa düzeni kartı çalışır. Ayrıca masa olmadığı için S10'daki P07 yazmaları değişmeden çalışır. Bu durum kullanıcıya onay istenirken söylenir.
- Kullanıcı kendi hesabıyla bir masa ekler, bir kişi yerleştirir, onu taşır veya çıkarır ve masayı siler.
```

<a id="p-812"></a>

### P-8.12 — Düzeltme: bekleyen yazmada masa özetleri

P08'in telefon denemesinde (P-8.10, senaryo 10) görüldü: bağlantı yokken bir masaya kişi yerleştirilince S12'nin özet kartı 7 koltuk yerine 3 koltuk gösterdi. Nedeni P-8.1'deki tanımdır: seatingTotals ve seatingOf bekleyen yazması olan masayı ve davetliyi tamamen dışarıda bırakır, ama Firestore bekleyen bir belgenin önceki, onaylı hâlini vermez. Var olan bir masaya yapılan her yerleştirme, taşıma ve çıkarma o masayı bekleyen yapar; bu yüzden masanın kapasitesi ve önceden oturanlar da özetten düşer ve P-8.10'daki "özet onaya kadar değişmez" beklentisi tutmaz. P06 ve P07'de de var olan bir kaydı bağlantısız düzenlemek onu onaya kadar özetten çıkarır (P-5.3); orada bu yalnız düzenlemede görülür. P08'de ise masa düzenindeki her işlem var olan bir belgeyi değiştirdiği için her seferinde görülür.

Kaydedilmiş P-8.1, P-8.6 ve P-5.3'teki hesaplar değişmez. Düzeltme, gösterilen sayının hangi ana ait olduğunu belirler: bekleyen yazma varken son onaylı hesap gösterilir. Bekleyen yazma toplamlara yine katılmaz (O-4, docs/03). Bu yalnız S12 özet kartı ve S07 Masa düzeni kartı içindir; S07'nin Bütçe ve Katılım kartları ile S08 ve S10 P-5.3'teki gibi kalır (kullanıcının onayına sunulan fark).

```text
- lib/core/model/confirmed_hold.dart (yeni): ConfirmedHold<T> sınıfı; Firebase türü içermez.
  - update(T current, {required bool pending}): pending false ise current saklanır; true ise saklanan değer değişmez.
  - value: saklanan son değer veya null. reset() saklanan değeri siler.
  Bu, P-3.5'teki kesinleşmiş profil davranışının genel hâlidir.
- Saklama yeri ve anı (PlanViewModel, P-5.8): tables bölümünün çalışması (_Run) bir ConfirmedHold tutar. Saklanan değer masa, davetli ve yanıt listelerinin kopyasıdır (List.of; SectionData'ya referans saklanmaz). Güncelleme _onValue'da, tables bölümünün her görüntüsünden sonra yapılır; çizimde yapılmaz. Saklama koşulu:
  - bölümün üç akışı (tables, guests, rsvps) en az birer görüntü vermiştir (önbellekten veya sunucudan; bunun için _Feed'e "görüntü geldi" bilgisi eklenir);
  - üç listede de bekleyen yazması olan öğe yoktur.
  Bölüm yeniden kurulunca (Tekrar dene, restart, bölüm hatası, yeni _Run) saklanan değer sıfırlanır. S12 de aynı PlanViewModel'i kullandığı için iki ekranın sıfırlama kuralı aynıdır.
- SectionData'ya salt okunur seatingBasis eklenir: bölümde bekleyen yazma varsa ve saklanan değer varsa saklanan üç liste, yoksa güncel üç liste. PlanSectionCard ve S12 bunu SectionState.data üzerinden okur.
- S07 Masa düzeni kartı: metin (P-5.9) seatingOf(seatingBasis) ile, bekleme etiketi güncel listelerle hesaplanan seatingOf(...).hasPending ile belirlenir.
- S12 özet kartı: sayılar seatingTotals(seatingBasis) ile, hasPending güncel listelerle hesaplanır (bekleme etiketi P-8.6'daki gibi görünür ve onayla kalkar).
- Değişmeyenler: masa kartları, liste satırları, masa penceresi, masasız şeridi ve kişi ekleme adayları bekleyenler dahil güncel veriyi gösterir (P-8.6, P-8.7).
- Bilinen sınırlar (kayıtta ve docs/04'te yazılır):
  - sayfa bekleyen yazma sürerken açılırsa (ör. uygulama bağlantısızken yeniden başlatıldıysa) saklanan değer yoktur; özet P-8.1 ve P-5.3'teki tanımla hesaplanır;
  - bekleyen yazma sürerken başka bir kullanıcının onaylı değişikliği gelirse özet, bekleyen yazmalar onaylanana kadar bunu göstermez;
  - oturanı olmayan masanın bağlantısız silinmesi yalnız masa belgesini siler; listede bekleyen öğe kalmadığı için özet hemen yeni sayıya geçer ve bekleme etiketi görünmez.
- Testler:
  - test/core/confirmed_hold_test.dart (yeni): başlangıçta value null; bekleyen update değeri saklamaz; onaylı update saklar; ardından bekleyen update saklananı değiştirmez; yeniden onaylı update yeni değeri saklar; reset siler.
  - test/seating/seating_screen_test.dart (yeni testler; fullTables ile onaylı açılış, özet 16 koltuk):
    - t1'e bekleyen yerleştirme (t1 bekleyen, guestIds'e bir kişi eklenmiş; davetlinin tableId'si bekleyen): özet sayıları açılıştakiyle aynı, bekleme etiketi görünür; Aile kartı yeni sayıyı ve bekleme etiketini gösterir; onaylı görüntü gelince özet yeni sayılara geçer ve etiket kalkar;
    - bekleyen taşıma (iki masa ve davetli bekleyen) ve oturanı olan masanın bekleyen silinmesi (masa listeden çıkmış, oturanları bekleyen) sırasında özet sayıları değişmez;
    - oturanı olmayan masanın silinmesi: özet hemen yeni sayıya geçer, bekleme etiketi yoktur;
    - sayfa bekleyen veriyle açılır (üç akışın ilk görüntüsünde bekleyen öğe var): özet P-8.1'deki tanımla hesaplanır;
    - masalar önbellekten önce gelir, davetliler ve yanıtlar sonra bekleyen bir öğeyle gelir: saklanan değer oluşmaz, özet P-8.1'deki tanımla hesaplanır (sıfırlar gösterilmez);
    - bölüm hatası ve Tekrar dene sonrası saklanan değer kullanılmaz.
  - test/plan/plan_screen_test.dart (yeni testler): S07 onaylı masa verisiyle açılır ("… kişiden …'ü masaya yerleşti"); bekleyen yerleştirme gelince metin aynı kalır ve bekleme etiketi görünür; onayla metin güncellenir. Aynı anda bekleyen bir yanıt değişikliğinde Katılım kartı P-5.3'teki gibi bekleyeni dışarıda bırakır.
  - P05, P07 ve P08'in mevcut testleri değişmeden geçer. "özet yalnız onaylı veriyle; bekleme etiketi" testi onaylı açılıp yeni bir bekleyen masa eklediği için yine 16 koltuk görür (yeni masa saklanan değerde de yoktur).
- Doğrulama: dart format, flutter analyze, flutter test. Telefonda P-8.10'un 10. senaryosu emülatörlerle yeniden yapılır: bağlantısız yerleştirmede S12 özeti ve S07 kartı değişmez, bekleme etiketi görünür; bağlantı gelince yeni sayılar görünür. Telefona kurulum, veri silme ve canlı sürüme dönüş ayrı onayla yapılır (O-9).
- Kapsam dışı: P-8.10'da bir kez görülüp yeniden üretilemeyen yanlış kişi sayısı. Yeniden görülürse ayrı bir düzeltme olur.
```

## Teknik gereksinimler ve iş kuralları

- **Yetki:** Masayı ve yerleştirmeyi düğünün sahibi ve atanmış organizatörü yazar; başka kimse yazamaz. Arşivli düğünde bütün yazmalar kapalıdır.
- **Bütünlük:** Davetli, yanıt ve masa aynı düğüne aittir. Davetlinin tableId'si ile masanın guestIds listesi aynı toplu yazmada değişir; taşıma iki masayı ve davetliyi tek işlemde değiştirir. Masadaki kişi sayısı kapasiteyi aşmaz. Koltuk yalnız "Geliyor" yanıtlı davetliye aittir; yanıt Geliyor dışına dönerse veya davetli silinirse koltuk aynı işlemde boşalır. Masa silinirken oturanlar aynı işlemde masasız olur; davetliler silinmez. Kurallar kapasiteyi ve karşılıklı bağlantıları da denetler (docs/04).
- **Eşzamanlılık:** 10 kişilik masada 9 kişi varken iki eşzamanlı atamadan en fazla biri başarılı olur (docs/02).
- **Alanlar:** Masa adı kırpılır, aradaki boşluklar teke iner, 1–30 karakterdir ve düğünde tekrar etmez (istemci denetimi). Kişi sayısı 1–30 tam sayıdır ve oturan sayısının altına inemez. Bir yerleştirmede en çok 5 kişi vardır.
- **Hesap:** Özet yalnız sunucuda onaylanmış masaları, davetlileri ve yanıtları sayar. Sahipsiz tableId masasız sayılır. İnternet yokken yapılan değişiklik bekleme etiketiyle görünür.
- **Sıra:** Masalar adlarına göre Türkçe ve sayılar sayı değeriyle sıralanır; oturanlar Türkçe ad sırasıyladır.
- **S07:** Görünümü değişmez; bölüm haritasına tables satırı eklenir; seatingOf yalnız sahipsiz tableId için değişir.
- Ortak kurallar O-1–O-10 bu modülün bütün promptlarında geçerlidir.

## Kabul Kriterleri

- **AC-8.1** (P-8.1 · seating_rules_test ve plan_rules_test'i çalıştır): Masa sırası, ad önerisi, aynı ad denetimi, masa görünümleri, masasızlar, özet, koltuk bırakma kararı ve sahipsiz tableId kuralı beklenen sonucu verir; P05'in mevcut seatingOf testleri değişmeden geçer.
- **AC-8.2** (P-8.2 · Kodu incele, seating_screen_test, table_form_test ve guests testlerini çalıştır): Altı masa yöntemi TableRepository'de, koltuk bırakma değişkeni GuestRepository'nin üç yazma yöntemindedir; masa ve davetli aynı toplu yazmada değişir; Firestore yalnız data katmanındadır; hatalar DataException'a çevrilir.
- **AC-8.3** (P-8.3 · npm test): Sahip ve atanmış organizatör masa ve yerleştirme yazar; diğer herkes ve arşivli düğün reddedilir; tek taraflı bağlantı, kapasite aşımı, Geliyor olmayan davetlinin yerleştirilmesi, 6 kişilik yerleştirme, koltuğu boşaltmadan yanıtın Geliyor dışına çevrilmesi ve silme reddedilir; 10 kişilik masada 9 kişi varken iki eşzamanlı atamadan yalnız biri kabul edilir. Önceki kural testleri yalnız P-8.9'da sayılan değişiklikle geçer.
- **AC-8.4** (P-8.4 · router_test ve seating_screen_test'i çalıştır): S07'deki Masa düzeni kartı S12'yi rolün yolunda açar; yeni yollar yalnız ilgili role izinlidir; bütçe ve davetli yolları aynı çalışır; Sıradaki iş "Yakında" kalır.
- **AC-8.5** (P-8.5 · layout_test, motion_test ve table_drawing_test'i çalıştır): Ölçüler, renkler ve karşıtlık promptlardaki gibidir; altın görüntüler eşleşir; açılış 650 ms içinde biter; animasyon azaltmada ilk kare son hâldir; süs öğeleri anlamsal ağaçta yoktur.
- **AC-8.6** (P-8.6 · seating_screen_test'i çalıştır): Bütün S12 durumları, özet, görünüm seçici, masasız şeridi, bekleme etiketi, arşiv ve hata kuralları doğrudur; organizatör çiftle aynı işlemleri görür.
- **AC-8.7** (P-8.7 · seating_screen_test'i çalıştır): Masa penceresi, kişi ekleme ve masa seçme seçim, sınır, onay, süre aşımı, hata ve kapanma kurallarıyla çalışır; dolu masa seçilemez.
- **AC-8.8** (P-8.8 · table_form_test ve guests testlerini çalıştır): Masa ekleme, düzenleme ve silme onay, süre aşımı ve hata kurallarıyla çalışır; kişi sayısı oturanların altına inmez; S10'da masa adı görünür; masalı davetlinin yanıtı Geliyor dışına çevrilirken ve silinirken onay sorulur ve koltuk aynı yazmada boşalır.
- **AC-8.9** (P-8.9 · flutter test ve npm test): Bütün testler geçer. Önceki testlerde yalnız P-8.9'da sayılan değişiklikler vardır ve kayıtta listelenmiştir.
- **AC-8.10** (P-8.10 · Kaydı ve ekran görüntülerini incele): Analiz temiz; APK imzası projedeki anahtarla aynı; on iki senaryonun sonucu ayrı yazılmış; taslakla farklar listelenmiş; yapılmayanlar belirtilmiş; kayıtta proje kimliği yok.
- **AC-8.11** (P-8.11 · Kaydı incele): Onay varsa yalnız Firestore kuralları yüklenmiş ve kullanıcı denemesi yazılmış; onay yoksa "yapılmadı" yazılmış.
- **AC-8.12** (P-8.12 · confirmed_hold_test, seating_screen_test ve plan_screen_test'i çalıştır, telefonda senaryo 10'u yinele): Bekleyen yerleştirme, taşıma ve oturanı olan masanın silinmesi sırasında S12 özet kartının ve S07 Masa düzeni kartının sayıları son onaylı değerde kalır, bekleme etiketi görünür; onayla yeni sayılara geçilir. Değer yalnız üç akış birer görüntü verdikten sonra ve bekleyen öğe yokken saklanır; yeniden kurulan bölümde sıfırlanır. Bekleyen veriyle açılan sayfada ve oturansız masa silmede P-8.1'deki hesap kullanılır. Masa kartları, şerit ve S07'nin diğer kartları değişmez. Mevcut testler değişmeden geçer. Telefonda bağlantısız yerleştirmede özet değişmez.

## Kapsam Dışı

- Sürükle bırak ile yerleştirme, masaları salonda serbestçe konumlandırma, köşeli veya uzun masalar.
- Tarafa göre otomatik yerleştirme veya öneri; masaya not, menü veya çocuk sandalyesi.
- Masa planını yazdırma, PDF veya resim olarak dışa aktarma.
- Bir seferde 5'ten fazla kişiyi tek yazmada yerleştirme (kural belge sınırı).
- Görevler (P09) ve onun boş ekran çizimi; organizatörle iletişim bağlantısı (P10 notu).
- Karanlık tema, iOS ve web.

## Çıktılar

Planlanan yollar: `lib/app/router.dart`, `lib/features/seating/domain/seating_rules.dart`, `lib/features/seating/domain/seat_release.dart`, `lib/features/seating/domain/table_repository.dart`, `lib/features/seating/data/firestore_table_repository.dart`, `lib/features/seating/presentation/`, `lib/features/guests/domain/guest_repository.dart`, `lib/features/guests/data/firestore_guest_repository.dart`, `lib/features/guests/presentation/` (P-8.8'deki değişiklikler), `lib/features/plan/domain/plan_rules.dart` (seatingOf), `lib/features/plan/presentation/plan_links.dart`, `firebase/firestore.rules`, `firebase/tests/tables.test.mjs`, `firebase/tests/guests.test.mjs`, `firebase/tests/plan.test.mjs`, `test/seating/`, `test/guests/`, `test/plan/plan_rules_test.dart`, `test/plan/fakes.dart`, `test/budget/budget_screen_test.dart`, `test/events/router_test.dart`, `test/goldens/table_drawing.png`, `test/goldens/table_halo.png`, `test/goldens/table_halo_start.png`, `docs/ekranlar/P08-S12.png`, `docs/ekranlar/P08-S12-liste.png`, `docs/ekranlar/P08-S12-bos.png`, `docs/ekranlar/P08-masa-penceresi.png`.

Planla birlikte kaydedilenler: `prompts/README.md`, `docs/04-database-design.md` (koltuk kuralları), `docs/06-authentication-authorization.md` (P08 yazmaları), `docs/ekranlar/P08-taslak.png`, `docs/ekranlar/P08-masa.gif`.

Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.
