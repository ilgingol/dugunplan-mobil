# P04 — Düğün: düğünlerim, düğün formu ve organizatör paneli

**Amaç:** Çiftin düğün oluşturmasını, düğünlerini listelemesini, bilgilerini düzenlemesini, düğünü arşivlemesini ve organizatörünü kısa bir kodla atamasını ekle. Organizatör kendisine atanan düğünleri görür. [S05, S06 ve S21](../docs/02-functional-requirements.md) ekranlarını, role göre başlangıç sayfalarını ve events ile organizer_codes güvenlik kurallarını yap.

**Bağlam:**

- P03 tamamlandı: oturum, yönlendirme, S01–S04, users kuralları, 559 Dart ve 53 kural testi hazır. Önce [çalışma kurallarını](../AGENTS.md), [ekran akışlarını](../docs/02-functional-requirements.md), [mimariyi](../docs/03-technical-architecture.md), [veri modelini](../docs/04-database-design.md), [arayüz kurallarını](../docs/05-ui-ux-guidelines.md), [yetki belgesini](../docs/06-authentication-authorization.md) ve [P03](03-hesap.md) dosyasını oku. P02'deki [WeddingEvent](02-firebase-veri.md#p-26) modeli bu aşamada organizatör alanlarıyla genişletilir. P03'ün ortak arayüz parçaları (lib/features/account/presentation/widgets/) taşınmadan yeniden kullanılır; onlara yalnız P-4.7'de sayılan isteğe bağlı parametreler eklenir.
- Ekranların görünümü kod yazılmadan önce taslakla belirlendi. Kullanıcı taslağı dört sürümde değerlendirdi; resimli kapakları ve kısa organizatör kodunu seçerek onayladı: [P04 ekran taslağı](../docs/ekranlar/P04-taslak.png) (tarayıcıda açılan hâli [P04-taslak.html](../docs/ekranlar/P04-taslak.html)). Taslak ile bu promptlar çelişirse promptlardaki metin ve ölçüler geçerlidir. Taslaktaki telefon çerçevesi yaklaşık 310 px genişliğindedir; promptlardaki ölçüler 360–412 dp genişliğindeki ekranlar içindir. Bu yüzden bazı yazı ve öğeler taslaktakinden 1–4 birim büyüktür. Taslaktaki takvim temsilidir; uygulamada Material tarih seçici açılır. Taslaktaki simgeler internetten yüklenir; uygulama yalnız Flutter'ın yerleşik Material simgelerini kullanır.
- Kapaklar fotoğraf değildir; bu projede çizilmiş resimlerdir. Taslaktaki kapakları çizen [P04-kapak.js](../docs/ekranlar/P04-kapak.js) bu planın parçasıdır. Uygulama aynı resimleri bu dosyadaki tarifle kodla çizer. Resim dosyası, internet veya ek paket kullanılmaz.
- Organizatör ataması kararı: Çift organizatörü e-posta adresiyle bulamaz, çünkü her kullanıcı yalnız kendi profilini okur ve ücretsiz planda sunucu işlevi yoktur. Bu yüzden her organizatörün organizer_codes koleksiyonunda 8 karakterlik bir kodu bulunur; bu, 16. koleksiyondur. Kodu organizatör kendisi paylaşır; kod başkasına iletilirse organizatör yeni kod alarak sonraki atamaları durdurabilir. Kurallar atamada kodun güncel olduğunu ve organizatörün etkin olduğunu denetler. Her düğünün en fazla bir organizatörü olur. Bir organizatör birden çok düğünle çalışabilir.
- Plan, koddan önce konuşmayı görmeyen bağımsız bir ajana yalnız belgeler, taslak ve mevcut kodla incelettirildi. Ajan ilk turda 24 bulgu bildirdi; koda ilişkin iddiaları mevcut kodla doğrulandı. Bulguların 23'ü önerildiği gibi, rol değişimiyle ilgili olanı P03'ün kayıt davranışını korumak için farklı bir yolla bu metne işlendi. İkinci turda ajan düzeltmeleri denetledi; engelleyici bulgu yoktu, 1 önemli ve 11 küçük eksik bildirdi; onlar da kayıttan önce işlendi. Ayrıntı çalışma kaydındadır.
- Otomatik testler Firebase'e bağlanmaz. Telefon denemesi P-3.3'teki gibi bilgisayardaki Auth ve Firestore emülatörlerine bağlanan hata ayıklama derlemesiyle yapılır; canlı projeye test verisi yazılmaz. Canlı kuralların yüklenmesi yalnız [P-4.14](#p-414) ile ve kullanıcının açık onayıyla yapılır. Firebase proje kimliği hiçbir belgeye, komut örneğine veya kayda yazılmaz.
- S07 ve planlama ekranları P05 ve sonrasındadır. Bu aşamada çiftin düğün kartı düğün sayfasını (S06 düğün ayarları veya arşivliyse salt okunur düğün bilgileri), organizatörün kartı salt okunur düğün bilgilerini açar. P05 kart dokunuşunu S07'ye bağlarken bu kuralı yeni numaralı görevle değiştirir. Tedarikçi ve yönetici, P10 ve P14 kendi sayfalarını ekleyene kadar S04 ile başlar.

## Promptlar

<a id="p-41"></a>

### P-4.1 — Paket

```text
- flutter pub add share_plus ile paylaşım paketini ekle; bu adım pub.dev erişimi ister.
- Sürümü bu ortamda çöz, pubspec.lock dosyasını kaydet.
- Gerekçe: S21'deki "Paylaş" düğmesi Android paylaşım penceresini açar; Flutter'da yerleşik paylaşım yoktur.
- Çözülen sürümün kullanımdan kaldırılmamış metin paylaşma çağrısı kullanılır (11 ve sonraki sürümlerde SharePlus.instance.share(ShareParams(text: metin))); analiz uyarısı kalmaz.
- Paket Android derleme ayarında değişiklik isterse (minSdk, compileSdk, Kotlin veya Gradle sürümü) değişiklik bu adımda yapılır, gerekçesiyle kayda yazılır ve imza denetimi P-4.13'te tekrarlanır.
- Kopyalama için Flutter'ın Clipboard sınıfı, tarih seçimi için Material showDatePicker ve P03'te eklenen flutter_localizations yeterlidir.
- Tarih biçimi için intl veya başka paket eklenmez; Türkçe ay ve gün adları P-4.4'teki saf işlevlerdedir.
- Kapak çizimi için resim, SVG, animasyon veya yazı tipi paketi eklenmez. Testler için paket eklenmez; paylaşım testleri P-4.5'teki shareTextProvider ikamesiyle yapılır.
- Çözülen sürümü ve gerekçeyi çalışma kaydına yaz.
```

<a id="p-42"></a>

### P-4.2 — Veri modeli

```text
- lib/core/firebase/collections.dart dosyasına organizerCodes = 'organizer_codes' ekle; all listesi 16 ad içerir.
- lib/core/model/values.dart dosyasına organizerCode(collection, field, value) ekle:
  - yalnız 23456789ABCDEFGHJKMNPQRSTUVWXYZ karakterlerinden (0, 1, I, L ve O yok) tam 8 karakter;
  - değilse ModelException.
- WeddingEvent'e organizerName? ve organizerCode? alanlarını ekle.
  - organizerUid, organizerName ve organizerCode üçü birlikte bulunur veya üçü birlikte bulunmaz; aksi ModelException.
  - organizerName kırpılmış 2–60 karakterdir (AppUser.displayName kuralı); organizerCode Values.organizerCode kuralına uyar.
  - organizerUid ownerUid'e eşit olamaz (P02 kuralı değişmez).
  - copyWith yalnız title, city ve archived alır; organizerUid ve clearOrganizerUid parametreleri kaldırılır (lib ve test içinde kullanan yer yoktur).
  - withOrganizer(OrganizerCode code) üç alanı birlikte yazar: organizerUid = code.uid, organizerName = code.displayName, organizerCode = code.code.
  - withoutOrganizer() üç alanı birlikte kaldırır.
  - ownerUid ve dateKey hiçbir yöntemle değişmez.
- lib/features/events/domain/organizer_code.dart: OrganizerCode(code, uid, displayName).
  - Belge kimliği koddur ve Values.organizerCode kuralına uyar.
  - Belgedeki alanlar yalnız uid ve displayName'dir; displayName kırpılmış 2–60 karakter.
  - fromMap(id, data) ve toMap() diğer modellerdeki MapReader kalıbıyla yazılır; ==, hashCode diğer modeller gibi.
- P02 testleri 15 koleksiyon varsaydığı için şu değişiklikler bu promptla planlanır:
  - test/models/values_test.dart'taki koleksiyon sayısı testi 16 olur ve adında 16 yazar; Values.organizerCode için geçerli kod, 7 ve 9 karakter, küçük harf, 0, 1, I, L ve O içeren kod testleri eklenir;
  - test/models/models_test.dart'taki "AC-2.6 15 koleksiyonun her biri için model vardır" testinin adı 16 olur;
  - cases listesine organizer_codes için ModelCase eklenir: id '7K3Q9XMP', valid {uid: 'uid2', displayName: 'Selin Kaya'}, zorunlu alanlar uid ve displayName; metin sınırları listesine (organizer_codes, displayName, 2, 60) eklenir; geçersiz belge kimliği testi eklenir;
  - events ModelCase'inin valid örneğine organizerName: 'Selin Kaya' ve organizerCode: '7K3Q9XMP' eklenir; metin sınırları listesine (events, organizerName, 2, 60) eklenir;
  - "ilişki ve durum kuralları" grubuna üç organizatör alanından yalnız biri veya ikisi bulunan belgenin ve geçersiz organizerCode değerinin reddi eklenir.
- Diğer P02 testleri değişmez.
```

<a id="p-43"></a>

### P-4.3 — Güvenlik kuralları

```text
- firebase/firestore.rules dosyasına events ve organizer_codes kurallarını ekle.
- users kuralları değişmez; diğer 13 koleksiyon kapalı kalır; dosyanın başındaki açıklama P04'ü anlatacak biçimde güncellenir.
- Ortak işlevler:
  - activeProfile(): verified(), kendi users belgesi var ve active true;
  - myRole(): kendi users belgesindeki role;
  - validText(v, min, max): metin, baştaki ve sondaki boşluk kırpılmış, uzunluk aralıkta;
  - validDateKey(v): ^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$ biçimi;
  - validCode(v): ^[23456789ABCDEFGHJKMNPQRSTUVWXYZ]{8}$ biçimi.
- events okuma (get ve list): activeProfile() ve (ownerUid kendisi veya organizerUid kendisi ve myRole() organizer).
  - Liste sorguları ownerUid == uid veya organizerUid == uid koşuluyla yapılır; koşulsuz veya başkasının uid'siyle yapılan sorgu reddedilir.
- events oluşturma:
  - activeProfile() ve myRole() couple;
  - alanlar tam olarak ownerUid, title, dateKey, city, archived;
  - ownerUid kendisi, title validText 2–80, city validText 2–40, dateKey validDateKey, archived false.
  - Organizatör alanları oluşturmada yazılamaz.
  - Geçmiş gün kuralı istemcidedir; kural yalnız biçimi denetler.
- events güncelleme:
  - activeProfile(), myRole() couple, mevcut ownerUid kendisi ve mevcut archived false.
  - Değişen alanlar (diff ile) yalnız title, city, archived, organizerUid, organizerName ve organizerCode olabilir; ownerUid ve dateKey değişmez.
  - Yeni title ve city geçerlidir, archived bool'dur.
  - Arşiv tek yönlüdür: arşivli belge hiçbir şekilde güncellenemez.
  - Organizatör alanlarından biri değişiyorsa ya üçü birden yeni belgede bulunmaz ya da şunların hepsi sağlanır:
    - validCode(organizerCode);
    - organizer_codes/{organizerCode} var, uid alanı organizerUid'e ve displayName alanı organizerName'e eşit;
    - organizerUid kendisi değil;
    - users/{organizerUid} var, role organizer ve active true.
  - Organizatör alanları değişmiyorsa bu denetim yapılmaz. Böylece organizatör kodunu yenilese veya adını değiştirse de çift başlığı ve şehri güncelleyebilir.
  - Bir istekte en çok üç ayrı belge okunur (kendi users belgesi, kod belgesi, organizatörün users belgesi).
- events silme kapalıdır.
- organizer_codes okuma:
  - get: activeProfile();
  - list: activeProfile() ve yalnız uid == kendisi koşuluyla yapılan sorgu; koşulsuz veya başkasının uid'siyle yapılan sorgu reddedilir. Böylece düğün belgesinden organizerUid'i öğrenen çift organizatörün yeni kodunu bulamaz.
- organizer_codes oluşturma:
  - activeProfile() ve myRole() organizer;
  - belge kimliği validCode;
  - alanlar tam olarak uid ve displayName;
  - uid kendisi, displayName kendi users belgesindeki displayName'e eşit.
- organizer_codes güncelleme: activeProfile(), myRole() organizer, mevcut uid kendisi, değişen alan yalnız displayName ve yeni değer kendi users belgesindeki displayName'e eşit.
- organizer_codes silme: activeProfile() ve mevcut uid kendisi.
- Kural açıklamaları Türkçedir.
- firestore.indexes.json değişmez: sorgular tek eşitlik koşulludur, sıralama istemcide yapılır.
- Testler P-4.12'dedir.
```

<a id="p-44"></a>

### P-4.4 — Saf kurallar: tarih, mevsim, sıralama, kod ve form

```text
- lib/features/events/domain/event_rules.dart; Flutter ve Firebase kullanmaz.
- turkeyToday(DateTime now): now UTC'ye çevrilir, 3 saat eklenir (Türkiye yaz saati uygulamaz) ve o günün tarihi DateTime.utc(yıl, ay, gün) olarak döner.
- dateKeyOf(DateTime d): d'nin yıl, ay ve gün alanlarından "YYYY-MM-DD" (ay ve gün iki basamak) üretir; saat dilimi dönüşümü yapmaz.
- daysUntil(String dateKey, DateTime today): iki takvim günü arasındaki gün farkı; ikisi de DateTime.utc ile kurulur, saat dilimi kayması olmaz; geçmiş gün için negatif.
- Season enum: spring, summer, autumn, winter.
  - seasonOf(dateKey): ay 3–5 spring, 6–8 summer, 9–11 autumn, 12, 1 ve 2 winter.
- Ay adları: Ocak, Şubat, Mart, Nisan, Mayıs, Haziran, Temmuz, Ağustos, Eylül, Ekim, Kasım, Aralık.
- Gün adları: Pazartesi, Salı, Çarşamba, Perşembe, Cuma, Cumartesi, Pazar.
- formatDate(dateKey) → "12 Haziran 2027"; formatLongDate(dateKey) → "12 Haziran 2027, Cumartesi"; günün başında sıfır yazılmaz.
- Kalan gün sayısı binlik ayraç olmadan yazılır (ör. 1408).
- Sıralama:
  - compareEvents(a, b): önce dateKey, eşitse title.compareTo, o da eşitse id.compareTo (Türkçe harf sıralaması uygulanmaz);
  - splitActive(events, today) → (featured, others): featured, kalan günü 0 veya daha fazla olanların compareEvents'e göre ilkidir, yoksa null; others, kalan diğer gelecek ve bugünkü düğünler compareEvents sırasıyla, ardından günü geçenler compareEvents'in tersiyle (en yeniden eskiye);
  - sortArchived(events): compareEvents'in tersi (en yeni gün önce).
- Doğrulayıcılar geçerliyse null, değilse metin döner:
  - titleError(String): kırpılmış 2–80 karakter, değilse "Başlık 2 ile 80 karakter arasında olmalı.";
  - cityError(String): kırpılmış 2–40 karakter, değilse "Şehir 2 ile 40 karakter arasında olmalı.";
  - dateError(String? dateKey, DateTime today): seçilmemişse "Tarih seç.", bugünden önceyse "Geçmiş bir gün seçilemez."
- Organizatör kodu:
  - organizerCodeAlphabet = 23456789ABCDEFGHJKMNPQRSTUVWXYZ (31 karakter);
  - generateOrganizerCode(Random random): alfabeden random.nextInt(31) ile seçilen 8 karakter; uygulama Random.secure() verir, testler tohumlu Random verir;
  - normalizeOrganizerCode(String input): boşluklar ve tireler silinir, yalnız a–z harfleri A–Z'ye çevrilir (Türkçe i/ı dönüşümü uygulanmaz); sonuç alfabeden 8 karakterse kodu, değilse null döner;
  - formatOrganizerCode(code) → "7K3Q-9XMP";
  - organizerShareText(code) → "DüğünPlan organizatör kodum: 7K3Q-9XMP".
- firstName(displayName): kırpılmış adın ilk boşluğa kadarki kısmı.
```

<a id="p-45"></a>

### P-4.5 — Depo arayüzleri, sağlayıcılar ve Firestore uygulamaları

```text
- lib/features/events/domain/event_repository.dart:
  - EventItem: event (WeddingEvent), hasPendingWrites.
  - EventListSnapshot: items, isFromCache.
  - EventSnapshot: item? (belge yoksa null), isFromCache.
  - EventRepository arayüzü:
    - Stream<EventListSnapshot> watchOwned(uid);
    - Stream<EventListSnapshot> watchAssigned(uid);
    - Stream<EventSnapshot> watch(eventId);
    - String newId();
    - Future<void> create(WeddingEvent event);
    - Future<void> updateDetails(eventId, title, city);
    - Future<void> assignOrganizer(eventId, OrganizerCode code);
    - Future<void> removeOrganizer(eventId);
    - Future<void> archive(eventId).
  - EventFailure enum: network, permissionDenied, unknown; hatalar EventException(EventFailure failure) ile, akışta hata olayı olarak bildirilir.
  - Saf işlev eventFailureOf(String code): unavailable, deadline-exceeded → network; permission-denied → permissionDenied; diğer her kod → unknown.
- lib/features/events/domain/organizer_code_repository.dart:
  - OwnCodeSnapshot: codes (OrganizerCode listesi), isFromCache.
  - OrganizerCodeRepository arayüzü:
    - Stream<OwnCodeSnapshot> watchOwn(uid);
    - Future<OrganizerCode?> lookup(code) (yalnız sunucudan okur; belge yoksa null);
    - Future<OrganizerCode> create(uid, displayName);
    - Future<OrganizerCode> regenerate(uid, displayName);
    - Future<void> syncName(code, displayName).
  - Hatalar EventException ve eventFailureOf ile bildirilir.
- lib/features/events/data/ altında FirestoreEventRepository ve FirestoreOrganizerCodeRepository yaz.
- watchOwned events where ownerUid == uid, watchAssigned events where organizerUid == uid, watch tek belgeyi dinler; hepsi includeMetadataChanges: true kullanır.
  - Listede WeddingEvent.fromMap'in reddettiği belge atlanır, akış hata vermez; tek belge akışında bu durum unknown hatasıdır.
- create: doc(newId).set(event.toMap()) (birleştirme yok).
- updateDetails: yalnız update({title, city}) kırpılmış değerlerle.
- assignOrganizer: yalnız update({organizerUid, organizerName, organizerCode}) koddaki değerlerle.
- removeOrganizer: yalnız update ile üç alana FieldValue.delete().
- archive: yalnız update({archived: true}).
- Başka alan yazılmaz.
- lookup: organizer_codes/{code} belgesini GetOptions(source: Source.server) ile okur; çevrimdışıyken network hatası verir.
- create(uid, displayName): işlemin dışında en çok 5 tur dönen bir döngü. Her turda generateOrganizerCode(Random.secure()) ile yeni kod üretilir ve runTransaction (SDK'nın varsayılan yeniden deneme sayısıyla) içinde kod belgesi okunur; belge varsa tur boşa gider, yoksa {uid, displayName} yazılır ve kod döner. 5 tur boşa giderse unknown.
- regenerate: kendi kodları where uid == uid sorgusuyla sunucudan okunur (işlem içinde sorgu yapılamaz). Ardından create'teki 5 turlu döngü çalışır; yazan işlem aynı işlemde okunan eski kodların hepsini siler. Okuma veya işlem başarısız olursa eski kod yerinde kalır.
- syncName: yalnız update({displayName}).
- Sağlayıcılar lib/app/session.dart içinde, P03 depolarının yanında tanımlanır:
  - eventRepositoryProvider = Provider<EventRepository> (FirestoreEventRepository);
  - organizerCodeRepositoryProvider = Provider<OrganizerCodeRepository> (FirestoreOrganizerCodeRepository);
  - nowProvider = Provider<DateTime Function()> (DateTime.now);
  - shareTextProvider = Provider<Future<void> Function(String text)> (P-4.1'deki share_plus çağrısı).
- Testler bu dört sağlayıcıyı ikameyle değiştirir.
- Firebase türleri data katmanında kalır; presentation ve domain Firebase görmez (P03 source_rules_test bunu denetler).
- Günlüğe uid, kod, ad veya e-posta yazılmaz; yalnız hata türü yazılır.
```

<a id="p-46"></a>

### P-4.6 — Yönlendirme, başlangıç sayfaları ve düğün sayfası

```text
- Paths'e eklenir:
  - events = '/dugunler' (S05);
  - newEvent = '/dugunler/yeni' (S06 yeni düğün);
  - event(id) → '/dugunler/$id', rota deseni '/dugunler/:id' (çiftin düğün sayfası);
  - organizer = '/organizator' (S21);
  - organizerEvent(id) → '/organizator/$id', rota deseni '/organizator/:id' (organizatörün düğün sayfası).
- '/dugunler/yeni' rotası '/dugunler/:id' rotasından önce tanımlanır.
- redirectFor imzası: String? redirectFor(SessionStatus status, {required bool registering, required String location, UserRole? role}).
  - role yalnız active durumunda kullanılır ve P-3.5'teki kesinleşmiş profilden (shown) okunur; null ise vendor ve admin satırı uygulanır.
  - :id içeren yollar desenle eşleşir; :id boş olamaz ve / içeremez.
- P-3.5 tablosunun active satırı role göre ayrılır:
| Durum | İzinli yollar | Diğer her yol → |
| active, couple | /dugunler, /dugunler/yeni, /dugunler/:id, /profil | /dugunler |
| active, organizer | /organizator, /organizator/:id, /profil | /organizator |
| active, vendor veya admin | /profil | /profil |
- Diğer satırlar değişmez.
- Sayfa türleri:
  - /dugunler ve /organizator başlangıç sayfasıdır: NoTransitionPage, durum değişince go ile açılır.
  - /profil couple ve organizer için MaterialPage'dir ve S05 veya S21'deki baş harf düğmesinden push ile açılır; vendor ve admin için NoTransitionPage ve başlangıç sayfasıdır.
  - /dugunler/yeni, /dugunler/:id ve /organizator/:id MaterialPage'dir ve push ile açılır; geri tuşu açan sayfaya döner.
  - MediaQuery.disableAnimationsOf true ise bütün sayfalar NoTransitionPage'dir.
- S04'te (profile_screen.dart) AccountScaffold'un showBack değeri couple ve organizer için true, vendor ve admin için false'tur. P-3.11'in diğer kuralları değişmez.
- Rol değişimi: AppRouter en son active durumdaki rolü tutar (active dışındaki durumlarda boştur). Durum active iken rol tutulan rolden farklıysa ve tutulan rol boş değilse config.go ile yeni rolün başlangıç sayfası açılır; yığında yalnız o sayfa kalır.
  - Örnekler: çift S05 → S04 açıkken rolü organizer olursa yalnız /organizator kalır; vendor S04'teyken rolü couple olursa /dugunler açılır.
  - Tutulan rol her active bildiriminde (oturum ve hesap denetleyicisinden gelen) güncellenir, active dışındaki her durumda boşaltılır.
  - config.go çağrılan bildirimde yönlendirici ayrıca uyarılmaz.
  - Diğer durumlarda P03'teki denetim (yalnız en üstteki sayfa izinli değilse yönlendirici uyarılır) değişmez; böylece kayıt sürerken S02 açık kalır.
- Düğün sayfası (event_screen.dart, event_view_model.dart): /dugunler/:id ve /organizator/:id aynı sayfayı açar; GoRouter extra kullanılmaz, belge watch(eventId) ile dinlenir.
  - Tek AccountScaffold'u event_screen.dart kurar; yer tutucu, hata görünümü, düğün ayarları ve düğün bilgileri görünümleri yalnız başlığı ve içerik öğelerini verir. Böylece görünüm değişince giriş animasyonu tekrar başlamaz.
  - İlk belge gelene kadar başlık /dugunler/:id için "Düğün ayarları", /organizator/:id için "Düğün bilgileri"dir ve P-4.7'deki önizleme yer tutucusu görünür.
  - Görünüm ilk gelen belgeye göre bir kez seçilir: /dugunler/:id'de arşivli değilse düğün ayarları (P-4.10), arşivliyse düğün bilgileri (P-4.11); /organizator/:id'de her zaman düğün bilgileri. Sayfa açıkken belge değişse de görünüm değişmez; içerik güncellenir.
  - Çift sayfadaki "Arşivle" ile arşivlediğinde sayfa P-4.10'daki gibi kapanır.
  - Önbellekten gelen belge hemen gösterilir ve süre kuralı uygulanmaz; bekleyen yazmalı belge de gösterilir.
  - Akış permission-denied verirse veya sunucudan "belge yok" gelirse sayfa kapanır ve rolün başlangıç sayfasına go ile dönülür.
  - Hiç belge gelmeden veya yalnız önbellekten "belge yok" geldikten sonra 10 saniye dolarsa sayfa aynı biçimde kapanır.
  - Akış network veya unknown hatası verirse sayfa açık kalır ve P-4.8'deki hata görünümü "Düğün yüklenemedi." başlığıyla gösterilir; "Tekrar dene" aboneliği yeniden başlatır.
- Rol veya etkinlik değişince açık düğün verisi ve form değerleri bırakılır.
```

<a id="p-47"></a>

### P-4.7 — Görsel tasarım ve kapak çizimi

```text
- Onaylanan taslaktaki görünümü uygula.
- P-3.6'nın ortak düzeni ve P-3.7'nin renkleri, bileşenleri ve boşluk kuralları geçerlidir. Ekranlar AccountScaffold ile kurulur.
- Palette'e eklenen renkler: success #3B6D11 (onay simgesi), skeleton #F1EBE9 (yer tutucu), lockedLine #D9CFD2 (kilitli tarih kutusunun kesik çizgisi). Başka yeni renk yoktur.
- P03 parçaları (AccountScaffold, FormCard, AccountField, PrimaryButton, SecondaryButton, ErrorBox, InfoNote, StatusIcon, RoleChip, EntranceFade ve PopIn) ile lib/features/account/domain/account_rules.dart içindeki initialsOf import edilerek kullanılır ve taşınmaz. InitialsAvatar 72 dp sabit olduğu için kullanılmaz; P04'teki 32 ve 36 dp daireler yeni parçalardır ve initialsOf'u çağırır.
- account_widgets.dart'a yalnız şu isteğe bağlı parametreler eklenir; varsayılanları P03 davranışını aynen korur ve P03 testleri bu parametreler olmadan değişmeden geçer:
  - AccountScaffold: actions (List<Widget>?, varsayılan null);
  - AccountField: readOnly (false), onTap (null), focusNode (null), textCapitalization (TextCapitalization.none), inputFormatters (null), maxLength (null; verilirse sayaç gizlidir), hintText (null), suffixText (null), autocorrect (true), enableSuggestions (true), monospace (false; true ise metin monospace 15 sp, harf aralığı 1);
  - PrimaryButton ve SecondaryButton: icon (IconData?, varsayılan null; verilirse metnin solunda 18 dp, araya 8 dp);
  - InfoNote: icon (IconData?, varsayılan null; verilirse solda 18 dp, metin renginde, araya 8 dp).
- Başka P03 dosyası, P-4.6'daki profile_screen.dart değişikliği dışında değişmez.
- Düğün ekranlarının ortak parçaları lib/features/events/presentation/widgets/ altında olur.
- Kapak çizimi WeddingCover (wedding_cover.dart, CustomPainter):
  - docs/ekranlar/P04-kapak.js içindeki inner(s) işlevini aynı sırayla (1–15), aynı koordinat, renk, opaklık ve sayılarla çizer.
  - Mevsim eşlemesi: spring ilkbahar, summer yaz, autumn sonbahar, winter kis. Üreteç tohumlarındaki si sırası: ilkbahar 0, yaz 1, sonbahar 2, kis 3.
  - Üreteç CoverRandom(int seed) sınıfıdır; next() her çağrıda x = x × 16807 mod 2147483647 hesaplar ve (x − 1) / 2147483646 döner. Tam sayı aritmetiğiyle JS'teki diziyi aynen verir.
  - JS'te toFixed(n) ile yazılan her değer Dart'ta da n basamağa yuvarlanır: (v × 10^n).round() / 10^n. f1 bir, opaklıklar iki, yaprak açısı sıfır basamaktır.
  - Çizim 600×400 birimlik düzlemde yapılır ve görünüm penceresine (x, y, genişlik, yükseklik) göre ölçeklenir:
    - ölçek = max(kutu genişliği / pencere genişliği, kutu yüksekliği / pencere yüksekliği);
    - pencere kutuda ortalanır, kutunun dışı kırpılır.
  - Pencereler ve JS'teki adları: büyük kart, önizleme ve düğün bilgileri kartı 0 115 600 240 (ban); küçük kapak 330 120 240 280 (th); kemer 330 110 240 290 (kemer); tam 0 0 600 400 (big, yalnız altın görüntü testinde).
  - SVG'den Dart'a çeviri:
    - linearGradient doldurulan dikdörtgenin üst kenarından alt kenarına uygulanır (SVG objectBoundingBox): gökyüzü 0–400, sis 186–262, su 256–400;
    - radialGradient verilen merkez ve yarıçapla, düzlem biriminde çizilir;
    - feGaussianBlur stdDeviation değeri her şekle ayrı ayrı MaskFilter.blur(BlurStyle.normal, değer) olarak uygulanır; grup bulanıklığı da grubun her şekline ayrı uygulanır; MaskFilter tuval dönüşümüyle ölçeklenir;
    - SVG filtre bölgesi (x, y, width, height) uygulanmaz;
    - grup opaklığı (bulutlar, parıltı çizgileri, kuşlar) saveLayer ile tek katman olarak uygulanır;
    - A ve a yay komutları arcToPoint ve relativeArcToPoint ile, sweep-flag 1 için clockwise: true, büyük yay bayrağı 0 için largeArc: false çizilir;
    - v, q ve l göreli komutları relativeLineTo ve relativeQuadraticBezierTo ile çizilir;
    - rotate açıları derecedir ve elips kendi merkezi etrafında döner;
    - stroke-linecap round olan çizgiler StrokeCap.round, diğerleri StrokeCap.butt kullanır.
  - Şekil başına bulanıklık ve filtre bölgesinin uygulanmaması, taslakla kabul edilmiş tek çizim farklarıdır.
  - shouldRepaint yalnız mevsim veya pencere değişince true döner.
  - Kapak süstür ve anlamsal ağaçtan çıkarılır.
- Kemerli çizim (EmptyArch): P04-kapak.js'teki arch(s) gibi 260×200 birimlik düzlemde; 195×150 dp; kemer penceresinde yaz kapağı; altın kemer çizgisi, madalyon, yüzükler ve üç yıldız. Süstür.
- Büyük düğün kartı (EventHeroCard):
  - Beyaz, köşe 20 dp, 1 dp #ECE3E6 çizgi, gölgesiz, içerik köşelerden kırpılır.
  - Üstte kapak; en/boy oranı 2,5.
  - Kapak etiketi kapağın sol üstünden 10 dp içeride durur.
  - Kapağın altında 16 dp yatay ve 14 dp dikey iç boşlukla satır, öğeler arası 10 dp:
    - solda başlık (Android serif 20 sp, #652E42, satır çarpanı 1,25, en çok 2 satır, taşan "…"), 2 dp altında tarih satırı (13 sp, #6B6266, en çok 2 satır, taşan "…");
    - sağda 12 dp sol iç boşluk ve 1 dp #F0E8EA sol çizgiyle ortalanmış kalan gün sütunu: sayı Android serif 28 sp #652E42, altında "gün kaldı" 12 sp #6B6266.
- Kapak etiketi: zemin beyazın %90'ı, köşe 12 dp, iç boşluk 3×10 dp, solda 14 dp simge, 4 dp sonra metin 12 sp #6E5226, tek satır, taşan "…".
- Küçük düğün kartı (EventCard):
  - Beyaz, köşe 16 dp, 1 dp #ECE3E6 çizgi, iç boşluk 12 dp yatay ve 10 dp dikey, öğeler arası 12 dp.
  - Solda çizgi dahil 52×62 dp kemer biçimli kapak: üst köşeler 26 dp, alt köşeler 10 dp, 1 dp #B88B4C çizgi.
  - Ortada başlık (16 sp orta kalınlık, #282428, tek satır, taşan "…") ve altında tarih satırı (13 sp, #6B6266, tek satır, taşan "…").
  - Sağda sağa yaslı kalan gün: sayı Android serif 20 sp #652E42, altında "gün" 12 sp #6B6266.
- Kalan gün gösterimi (iki kartta da):
  - gün > 0: sayı ve alt metin;
  - gün = 0: sayı yerine aynı yazıyla "Bugün", alt metin yok;
  - gün < 0: "Geçti" (14 sp, #6B6266), alt metin yok.
- Önizleme kartı (S06): büyük kartın aynısı; kapak en/boy oranı 3,5 (büyük kart penceresi), başlık 17 sp, tarih satırı 12 sp, sayı 24 sp; kapak etiketi yoktur.
- Baş harf düğmesi: 32 dp #652E42 daire, initialsOf ile baş harfler, Android serif 15 sp #FCF9F6; dokunma alanı 48 dp; anlamsal etiketi "Profil"; AccountScaffold actions içinde, sağında 8 dp boşluk. Ad P-3.5'teki kesinleşmiş profilden gelir.
- Organizatör satırı: zemin #FBF4F6, köşe 12 dp, iç boşluk 10 dp; solda 36 dp #652E42 daire ve içinde initialsOf ile baş harfler (Android serif 16 sp, #FCF9F6); 10 dp sonra ad (14 sp orta kalınlık, #282428) ve altında ikincil metin (12 sp, #6B6266); sağda isteğe bağlı 20 dp check_circle_outline #3B6D11. Daire ve onay simgesi süstür.
- Kod gösterimi: zemin #F6F1EF, köşe 12 dp, dikey iç boşluk 14 dp, ortada monospace 26 sp, harf aralığı 3, #282428, "7K3Q-9XMP" biçiminde. Kod yerine durum metni yazılırken metin 14 sp #6B6266'dır.
- Kilitli tarih kutusu (LockedDateBox): alan kutusu boyunda, beyaz zemin, köşe 12 dp, 1 dp #D9CFD2 kesik çizgi (4 dp çizgi, 3 dp boşluk), solda 20 dp lock_outline #8A6F78, metin 14 sp #282428, sağda "değiştirilemez" (11 sp, #6B6266). Üstünde P-3.7'deki alan etiketi biçiminde "Tarih". Dokunulamaz; anlamsal etiketi "Tarih, {tarih}, değiştirilemez".
- Arşiv satırı: üstte 1 dp #F0E8EA çizgi, 12 dp dikey iç boşluk, solda 20 dp archive_outlined #6B6266, 8 dp sonra metin (14 sp, #6B6266), sağda expand_more veya expand_less; satırın tamamı dokunulabilir ve en az 48 dp.
- Yer tutucular: #F1EBE9 düz renk, içerik genişliğinde; büyük kart 200 dp yükseklik ve 20 dp köşe, küçük kart 84 dp ve 16 dp köşe, önizleme 160 dp ve 20 dp köşe. Parıltı veya döngülü animasyon yoktur.
- Hata görünümü (S05, S21 ve düğün sayfası): P03'teki account_status_view gibi üste yaslı ve yatayda ortalanmış; 16 dp üst boşluk, durum simgesi (network için wifi_off, diğerlerinde error_outline); 16 dp altında başlık (16 sp, ortada); 4 dp altında açıklama (14 sp, #6B6266, ortada): network "İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.", permissionDenied "Bu işlem için yetkin yok.", unknown "Bir sorun oluştu. Tekrar dene."; 20 dp altında "Tekrar dene" birincil düğmesi.
- Bölüm başlığı: 16 sp orta kalınlık #282428; üstte 20 dp, altta 8 dp.
- Bilgi satırı: solda 20 dp simge #8A6F78, 12 dp sonra etiket (12 sp, #6B6266) ve altında değer (16 sp, #282428); satır iç boşluğu 10 dp dikey; satırlar arasında 1 dp #F0E8EA çizgi.
- İletişim kutusu P-3.7'deki gibidir; metni 14 sp #6B6266, düğmeleri sağa yaslı metin düğmeleridir.
- Simgeler (Material, dış görünümlü): başlık favorite_border, tarih calendar_today_outlined, şehir place_outlined, kilitli tarih ve tarih notu lock_outline, organizatör kodu key_outlined, organizatör etiketi how_to_reg_outlined, bekleme schedule, bağlantı hatası wifi_off, diğer yükleme hataları error_outline, arşiv archive_outlined, ekleme add, kopyala content_copy, kopyalandı check, paylaş share_outlined, yeni kod refresh, arşiv satırı expand_more ve expand_less.
- Düğme dışındaki simgeler süstür ve anlamsal ağaçtan çıkarılır.
- Animasyon: S05, S21 ve düğün sayfası ilk açıldığında içerik P-3.7'deki gibi 300 ms'de bir kez belirir; yükleniyor, veri, boş ve hata durumları arasındaki geçişlerde tekrar oynamaz. Boş listedeki kemerli çizim, ilk göründüğünde P-3.7'deki durum simgesi gibi 150 ms sonra başlayıp 500 ms'de belirir. Liste öğeleri ayrıca canlanmaz. MediaQuery.disableAnimationsOf true ise hiçbiri başlamaz.
```

<a id="p-48"></a>

### P-4.8 — S05 Düğünlerim

```text
- lib/features/events/presentation/events_screen.dart ve events_view_model.dart.
- Başlık çubuğunda "Düğünlerim", geri düğmesi yok, sağda baş harf düğmesi (Paths.profile'ı push ile açar).
- Liste kendi düğünlerinden (watchOwned) gelir ve canlı güncellenir.
- Arşivli olmayan düğünler etkin, arşivliler arşiv sayılır.
- Bugün turkeyToday(nowProvider()), kalan gün daysUntil ile hesaplanır; ekran oluşturulduğunda ve uygulama ön plana döndüğünde (AppLifecycleState.resumed) yeniden hesaplanır.
- Etkin düğünler splitActive ile ayrılır: featured büyük kartta, others küçük kartlarda gösterilir. featured yoksa büyük kart gösterilmez.
- Sırasıyla:
  - 4 dp üst boşluk;
  - varsa büyük kart;
  - her küçük kart 10 dp aralıkla (büyük kart yoksa ilk küçük kart 4 dp üst boşluğun hemen altındadır);
  - arşiv varsa 14 dp altında arşiv satırı: "Arşivlenen düğünler (n)";
  - 16 dp altında "Düğün oluştur" birincil düğmesi (add simgeli; Paths.newEvent'i push ile açar).
- Arşiv satırı kapalı başlar. Dokununca altında arşivli düğünler sortArchived sırasıyla, küçük kartlarda, %60 opaklıkla, 10 dp aralıkla görünür. Tekrar dokununca kapanır. Açık/kapalı durumu saklanmaz.
- Büyük kartta, organizatör atanmışsa kapak etiketi how_to_reg_outlined simgeli "Organizatör: {organizerName}" olur. Bekleyen yazma varsa bunun yerine schedule simgeli "Sunucuya gönderilmeyi bekliyor" görünür. İkisi de yoksa etiket yoktur.
- Küçük kartta bekleyen yazma varsa tarih satırının 4 dp altında P-3.11'deki bekleme etiketi görünür.
- Tarih satırı büyük kartta "{uzun tarih} · {şehir}", küçük kartta "{tarih} · {şehir}" biçimindedir.
- Karta dokunmak Paths.event(id)'yi push ile açar.
- Kartın anlamsal etiketi "{başlık}, {uzun tarih}, {şehir}, {n} gün kaldı" biçimindedir; gün 0 ise sonu "bugün", geçtiyse "günü geçti" olur. Kapak süstür.
- Boş durum (etkin düğün yok), içerik yatayda ortalanmış:
  - 18 dp üst boşluk, kemerli çizim;
  - 8 dp altında "İlk düğününü oluştur" (Android serif 22 sp, #652E42);
  - 6 dp altında "Başlığı, tarihi ve şehri girerek planlamaya başla." (14 sp, #6B6266);
  - 20 dp altında add simgeli "Düğün oluştur" birincil düğmesi;
  - arşiv varsa 14 dp altında arşiv satırı.
- Yükleniyor: 4 dp üst boşlukla büyük kart ve küçük kart yer tutucusu, aralarında 10 dp; grubun anlamsal etiketi "Düğünler yükleniyor".
  - Sunucudan ilk anlık görüntü gelene kadar sürer.
  - Önbellekten gelen boş liste yükleniyor durumunu değiştirmez; önbellekten gelen dolu liste hemen gösterilir.
  - 10 saniyede sunucu yanıtı gelmezse ve önbellekte düğün yoksa hata (network) gösterilir. Sonradan gelen sunucu görüntüsü hatanın yerine listeyi koyar.
- Akış hatasında hata görünümü (P-4.7) "Düğünler yüklenemedi." başlığıyla gösterilir; "Tekrar dene" aboneliği yeniden başlatır ve yükleniyor durumuna döner.
- Mesajlar ekranın içindedir; SnackBar kullanılmaz.
```

<a id="p-49"></a>

### P-4.9 — S06 Yeni düğün

```text
- lib/features/events/presentation/event_form_screen.dart ve event_form_view_model.dart.
- Başlık çubuğunda "Yeni düğün" ve geri düğmesi.
- Sırasıyla:
  - "Önizleme" (12 sp, #6B6266, 4 dp sol boşluk);
  - 2 dp altında önizleme kartı;
  - 12 dp altında form kartı: varsa hata kutusu, Başlık, Tarih, Şehir;
  - 12 dp altında lock_outline simgeli bilgi notu "Düğün tarihi oluşturduktan sonra değiştirilemez.";
  - 12 dp altında "Düğünü oluştur" birincil düğmesi.
- Önizleme alanlar değiştikçe güncellenir:
  - başlık boşsa başlık yerine "Düğününün adı" (#6B6266);
  - tarih seçilmemişse kapak bugünün mevsimiyle (seasonOf(dateKeyOf(today))) çizilir ve kalan gün sütunu gizlenir;
  - tarih satırı: tarih ve şehir varsa "{uzun tarih} · {şehir}", yalnız tarih varsa "{uzun tarih}", yalnız şehir varsa "{şehir}", ikisi de yoksa "Tarih ve şehir" (#6B6266).
- Alanlar:
  - Başlık: favorite_border, cümle başı büyük harf (TextCapitalization.sentences), klavye eylemi sonraki; sonraki Şehir'e geçer, tarih seçici açılmaz.
  - Tarih: calendar_today_outlined, readOnly, klavye açmaz; boşken yer tutucu "Gün seç"; seçilince "12 Haziran 2027" biçimi.
  - Şehir: place_outlined, kelime başı büyük harf (TextCapitalization.words), klavye eylemi bitti; bitti formu gönderir.
- Tarih alanına dokununca showDatePicker açılır:
  - uygulama yerel ayarı Türkçedir (tr_TR);
  - today = turkeyToday(nowProvider()); firstDate DateTime(today.year, today.month, today.day), lastDate DateTime(today.year + 10, today.month, today.day) (29 Şubat Dart'ın kuralıyla 1 Mart olur), currentDate firstDate;
  - initialDate seçili gün veya firstDate;
  - seçilen gün dateKeyOf ile saklanır; vazgeçilirse değer değişmez.
- Gönderim: alanlar titleError, dateError ve cityError ile denetlenir; alan hataları P-3.6'daki gibi ilk gönderimde görünür, sonra canlı denetlenir. Tarih hatası tarih alanının hata metnidir.
- Geçerliyse newId ile WeddingEvent oluşturulur: ownerUid kendisi, kırpılmış başlık ve şehir, seçilen dateKey, archived false. Düğmede "Oluşturuluyor".
- create'in sunucu onayı gelince veya 10 saniye dolunca sayfa kapanır ve S05'e dönülür; onaylanmamış düğün S05'te bekleme etiketiyle görünür.
- Hatalar hata kutusunda: network P-3.8'deki metin, permissionDenied "Bu işlem için yetkin yok.", unknown "Bir sorun oluştu. Tekrar dene." Girilen değerler korunur.
- Bir işlem sürerken ekrandaki bütün düğmeler devre dışıdır, alanlar düzenlenebilir kalır ve ikinci dokunuş işlem başlatmaz (P-3.6).
```

<a id="p-410"></a>

### P-4.10 — S06 Düğün ayarları

```text
- lib/features/events/presentation/event_settings_view.dart ve event_settings_view_model.dart; P-4.6'daki düğün sayfası arşivli olmayan düğünde bu görünümü seçer.
- Başlık çubuğunda "Düğün ayarları" ve geri düğmesi.
- Sırasıyla:
  - önizleme kartı (kayıtlı tarih, alanlardaki başlık ve şehir; başlık alanı boşsa "Düğününün adı"; kapak etiketi yok);
  - 12 dp altında form kartı: varsa hata kutusu, Başlık, kilitli tarih kutusu, Şehir, "Kaydet" birincil düğmesi ve varsa altında bilgi notu.
- Başlık ve Şehir P-4.9'daki gibidir; Şehir'deki bitti, Kaydet etkinse kaydeder, değilse yalnız klavyeyi kapatır.
- Alanlar ilk açılışta belgedeki değerlerle dolar; kullanıcı bir alanı değiştirdikten sonra canlı güncelleme o alanı ezmez.
- Kaydet yalnız kırpılmış başlık veya şehir son kaydedilen değerden (bekleyen yazma dahil) farklı ve titleError ile cityError geçerliyse etkindir. Düğmede "Kaydediliyor".
  - Sunucu onayında bilgi notu "Değişiklikler kaydedildi."
  - 10 saniyede onay gelmezse işlem göstergesi biter, düğme normal kurala döner ve not "Değişiklik henüz sunucuya ulaşmadı. İnternet gelince gönderilecek." olur; onay sonradan gelirse not "Değişiklikler kaydedildi." olur.
  - Hatalar form kartındaki hata kutusunda P-4.9'daki metinlerle.
- "Organizatör" bölüm başlığı ve altında organizatör kartı (form kartı biçiminde). Kart belgenin güncel hâlini (bekleyen yazma dahil) gösterir.
  - Organizatör yoksa:
    - varsa hata kutusu;
    - "Organizatör kodu" alanı: key_outlined, hintText "Örnek: 7K3Q-9XMP", TextCapitalization.characters, autocorrect ve öneriler kapalı, monospace; inputFormatters sırasıyla: girilen veya yapıştırılan metin 9 karakterden uzunsa ve sonunda 4 harf/rakam, isteğe bağlı tire ve 4 harf/rakam varsa yalnız bu kısmı alır (paylaşılan "DüğünPlan organizatör kodum: 7K3Q-9XMP" metni yapıştırılınca alanda "7K3Q-9XMP" kalır); yalnız a–z, A–Z, 0–9 ve tireye izin verir; a–z harflerini A–Z'ye çevirir; maxLength 9, sayaç gizli; klavye eylemi bitti (yalnız klavyeyi kapatır);
    - alanın altında yardım metni "8 karakterlik kodu organizatörün kendi panelinden sana gönderir.";
    - 10 dp altında "Organizatör olarak ekle" birincil düğmesi.
  - Kod denetimi:
    - normalizeOrganizerCode geçerli bir kod verdiğinde lookup kendiliğinden yapılır. Sürerken alanın 10 dp altında 16 dp ilerleme göstergesi ve "Kod kontrol ediliyor" (12 sp, #6B6266) görünür.
    - Alan değişince önceki sonuç, alan hatası ve kart hata kutusu silinir; alan değiştikten sonra gelen eski lookup sonucu yok sayılır.
    - Kod bulunursa ve uid'si kendi uid'si değilse alanın 10 dp altında organizatör satırı (ad, "Organizatör", onay simgesi) görünür ve düğme etkinleşir.
    - Kod bulunmazsa, bulunan kodun uid'si kendi uid'siyse veya alandaki tireler çıkarıldığında 8 ya da daha fazla karakter olduğu hâlde normalizeOrganizerCode null dönerse alanın hata metni "Bu kod etkin bir organizatöre ait değil. Kodu kontrol et." olur; düğme devre dışıdır.
    - lookup hata verirse kart hata kutusunda P-4.9'daki metin görünür (network P-3.8'deki metin, permissionDenied "Bu işlem için yetkin yok.", unknown "Bir sorun oluştu. Tekrar dene."); düğme devre dışıdır.
  - Ekle: assignOrganizer(eventId, bulunan kod); düğmede "Ekleniyor".
    - permissionDenied aynı alan hatasını verir (kod yenilenmiş, ad değişmiş veya organizatör etkin değil).
    - network ve unknown kart hata kutusunda P-4.9'daki metinlerle gösterilir.
  - Organizatör varsa:
    - organizatör satırı: organizerName ve "Bu düğünün organizatörü", onay simgesi yok;
    - 10 dp altında "Organizatörü kaldır" çerçeveli düğmesi; onay sorulmaz; düğmede "Kaldırılıyor";
    - kaldırınca kod alanı boş olarak geri gelir.
  - Atama ve kaldırmada da Kaydet'teki 10 saniyelik onay kuralı geçerlidir; bilgi notu organizatör kartının en altında görünür: onayda atama için "Organizatör eklendi.", kaldırma için "Organizatör kaldırıldı.", süre aşımında Kaydet'teki gecikme metni.
- 14 dp altında ortada "Düğünü arşivle" metin düğmesi (archive_outlined, #A32D2D).
  - Dokununca iletişim kutusu: başlık "Düğünü arşivle?", metin "Arşivlenen düğün listende kalır, ama bilgileri değiştirilemez ve planlama yapılamaz.", "Vazgeç" (#652E42) ve "Arşivle" (#A32D2D) metin düğmeleri.
  - Arşivle: archive; sunucu onayında veya 10 saniye sonra sayfa kapanır ve S05'e dönülür. Hata olursa sayfa açık kalır ve hata form kartındaki hata kutusunda P-4.9'daki metinlerle görünür.
- Bir işlem sürerken ekrandaki bütün düğmeler devre dışıdır.
- Mesajlar ekranın içindedir; SnackBar kullanılmaz.
```

<a id="p-411"></a>

### P-4.11 — S21 Organizatör paneli ve düğün bilgileri

```text
- lib/features/events/presentation/organizer_panel_screen.dart ve organizer_panel_view_model.dart.
- Başlık çubuğunda "Organizatör paneli", geri düğmesi yok, sağda baş harf düğmesi.
- Liste watchAssigned ile gelir; arşivli düğünler gösterilmez ve sayılmaz.
- splitActive, kartlar, anlamsal etiketler, yükleniyor, süre aşımı ve hata durumu S05'teki gibidir; kartlarda organizatör etiketi yoktur, bekleme etiketi kuralı aynıdır; hata başlığı "Düğünler yüklenemedi." olur.
- Düğün varsa sırasıyla:
  - "Merhaba, {firstName}" (Android serif 22 sp, #652E42); ad kesinleşmiş profilden gelir;
  - 2 dp altında özet (13 sp, #6B6266): "{n} düğün sana atandı." ve featured varsa boşlukla, kalan günü 0'dan büyükse "En yakını {gün} gün sonra.", 0 ise "En yakını bugün."; featured yoksa yalnız ilk cümle;
  - 4 dp altında varsa büyük kart, küçük kartlar 10 dp aralıkla;
  - 14 dp altında kod kartı.
- Düğün yoksa, içerik yatayda ortalanmış:
  - 18 dp üst boşluk, kemerli çizim;
  - 6 dp altında "Henüz sana atanmış düğün yok" (Android serif 20 sp, #652E42);
  - 4 dp altında "Kodunu çiftle paylaş; seni eklediklerinde düğün burada görünür." (14 sp, #6B6266);
  - 12 dp altında kod kartı (içi sola yaslı).
- Liste yükleniyor veya hata durumundayken kod kartı görünmez.
- Karta dokunmak Paths.organizerEvent(id)'yi push ile açar.
- Kod kartı form kartı biçimindedir:
  - "Organizatör kodun" (14 sp orta kalınlık);
  - varsa 8 dp altında hata kutusu;
  - 8 dp altında kod gösterimi;
  - 6 dp altında "Çift bu kodu yazınca adını görür ve seni düğününe ekleyebilir." (12 sp, #6B6266);
  - 10 dp altında yan yana, eşit genişlikte, aralarında 8 dp "Kopyala" (content_copy) ve "Paylaş" (share_outlined) çerçeveli düğmeleri;
  - 6 dp altında ortada "Yeni kod al" metin düğmesi (refresh simgesi 16 dp, metin 12 sp).
- Kodun hazırlanması (watchOwn):
  - önbellekten gelen dolu kod listesi hemen gösterilir; birden çok kod varsa kimliği alfabetik olarak ilk olan gösterilir;
  - gösterilecek kod yokken kod gösteriminde "Kod hazırlanıyor" yazar ve kod kartındaki bütün düğmeler devre dışıdır;
  - sunucudan boş liste gelirse create(uid, kesinleşmiş ad) kendiliğinden bir kez çağrılır; önbellekten gelen boş liste kod oluşturmaz;
  - 10 saniyede gösterilecek kod olmazsa, akış hata verirse veya create başarısız olursa kod gösteriminde "Kod alınamadı." ve altında "Tekrar dene" metin düğmesi görünür; Tekrar dene aboneliği yeniden başlatır ve gerekirse create'i yeniden dener.
  - Sonradan gelen kod "Kod alınamadı." durumunun yerini alır. Bir create sürerken Tekrar dene yeni create başlatmaz; aynı anda en çok bir create çalışır.
- Ad eşitleme: S21 açıkken watchOwn'un her sunucu görüntüsünde ve kesinleşmiş ad her değiştiğinde, gösterilen koddaki ad kesinleşmiş addan farklıysa syncName(kod, ad) çağrılır; aynı (kod, ad) çifti için en çok bir kez. Hatası gösterilmez.
- Kopyala: Clipboard.setData ile "7K3Q-9XMP" biçimi panoya yazılır; düğme 2 saniye boyunca check simgesi ve "Kopyalandı" gösterir.
- Paylaş: shareTextProvider ile organizerShareText(code) paylaşılır; Android paylaşım penceresi açılır. Hata gösterilmez.
- Yeni kod al:
  - iletişim kutusu: başlık "Yeni kod alınsın mı?", metin "Eski kod artık çalışmaz. Seni daha önce ekleyen çiftlerin düğünleri listende kalır.", "Vazgeç" ve "Yeni kod al" metin düğmeleri (#652E42);
  - onayda regenerate(uid, kesinleşmiş ad); sürerken kod kartındaki bütün düğmeler devre dışıdır ve "Yeni kod al" metni yerinde ilerleme göstergesi olmadan "Hazırlanıyor" yazar;
  - başarıda yeni kod watchOwn'dan gelir; hata kod kartındaki hata kutusunda: network P-3.8'deki metin, diğerleri "Bir sorun oluştu. Tekrar dene." Hata kutusu bir sonraki işlemde silinir.
- Düğün bilgileri görünümü: lib/features/events/presentation/event_info_view.dart; P-4.6'daki düğün sayfası /organizator/:id'de ve arşivli /dugunler/:id'de bu görünümü seçer.
  - Başlık çubuğunda "Düğün bilgileri" ve geri düğmesi.
  - Sırasıyla:
    - büyük kart (tarih satırı ve kapak etiketi yok);
    - 12 dp altında form kartı biçiminde iki bilgi satırı: calendar_today_outlined "Tarih" ve uzun tarih; place_outlined "Şehir" ve şehir;
    - 12 dp altında bilgi notu: arşivliyse "Bu düğün arşivlendi. Bilgileri değiştirilemez.", değilse "Düğün bilgilerini yalnız çift değiştirebilir. Planlama ekranları sonraki aşamalarda eklenecek."
  - Düzenleme, organizatör veya arşiv düğmesi yoktur.
```

<a id="p-412"></a>

### P-4.12 — Testler

```text
- Firebase'e bağlanmayan Dart testleri yaz. Sahte EventRepository ve OrganizerCodeRepository yalnız test/events/fakes.dart içinde bulunur; sunucu, önbellek, bekleyen yazma, hata ve geciken yanıt durumlarını üretebilir.
- Test adlarına AC kodunu yaz. Zaman gerektiren testler sahte zamanla yürür; bugün nowProvider ikamesinden gelir.
- P-4.6 çiftin başlangıç sayfasını değiştirdiği için şu P03 testleri değişir; başka P03 testi değişmez:
  - test/account/fakes.dart: pumpApp'e events, codes ve now parametreleri eklenir. Verilmezse sunucudan gelmiş boş düğün listesi veren sahte düğün deposu, u1 için sunucudan gelmiş tek kodlu ('7K3Q9XMP', ad 'Ayşe Yılmaz') liste veren sahte kod deposu ve sabit saat kullanılır. Sahte kod deposunun create ve regenerate yöntemleri yeni kodu watchOwn akışına da yayınlar. Sahte depolar test/events/fakes.dart'tan içe aktarılır.
  - test/account/profile_test.dart: openProfile, profildeki role göre açılan başlangıç sayfasından (couple S05, organizer S21) baş harf düğmesine dokunup pumpAndSettle ile S04'ü açar; vendor ve admin'de S04 zaten açıktır. Beklentiler değişmez.
  - S04'ü başlangıç sayfası olarak bekleyen şu satırlarda appUser() yerine appUser(role: UserRole.vendor) yazılır; böylece S04 P03'teki gibi başlangıç sayfasıdır ve beklentiler değişmez: account_status_test.dart 46. satır ("hesap pasif yapılınca görünüm kendiliğinden değişir") ve 68. satır ("profil hatası ve Tekrar dene"), motion_test.dart 95. satır ("AC-3.7 S04 animasyonu 650 ms içinde biter"), layout_test.dart 50. satır ('S04' görünümü), router_test.dart 83. satır ("girişten ve çıkıştan sonra geri tuşu önceki sayfaya dönmez"). UserRole kullanan bu dosyalara gerekiyorsa app_user.dart importu eklenir.
  - test/account/router_test.dart'taki redirectFor tablo testi değişmez: rol verilmediğinde vendor ve admin satırı uygulandığı için active beklentisi yine /profil'dir. Rol satırları test/events/router_test.dart'tadır.
- test/events/event_rules_test.dart:
  - turkeyToday'in UTC 20:59 ve 21:00 sınırında günü doğru vermesi;
  - dateKeyOf ve daysUntil için gelecek, bugün, geçmiş, artık yıl ve yıl dönümü;
  - seasonOf için 12 ay;
  - formatDate ve formatLongDate örnekleri (2027-06-12 → "12 Haziran 2027, Cumartesi", 2028-02-05 → "5 Şubat 2028, Cumartesi");
  - compareEvents, splitActive (gelecek, bugün, geçmiş, hepsi geçmiş, aynı gün ve aynı başlık) ve sortArchived;
  - doğrulayıcı sınırları (1, 2, 80, 81 karakter başlık; 1, 2, 40, 41 karakter şehir; boşluklu metin; geçmiş gün; seçilmemiş gün);
  - tohumlu Random ile üretilen kodların alfabeden 8 karakter olması;
  - normalizeOrganizerCode için küçük harf, tire, boşluk, 7 ve 9 karakter, 0, O, I, L ve Türkçe harf;
  - formatOrganizerCode, organizerShareText ve firstName.
- test/events/failure_mapping_test.dart: eventFailureOf için her kod ve bilinmeyen kod.
- test/events/cover_test.dart:
  - CoverRandom(1)'in ilk üç değeri (16807, 282475249, 1622650073 tam sayılarına karşılık gelen değerler);
  - dört mevsim ve dört pencere için WeddingCover'ın hatasız çizmesi;
  - kapak ve kemerli çizimin anlamsal ağaçta olmaması;
  - dört mevsimin tam pencere altın görüntüleri test/goldens/cover_spring.png, cover_summer.png, cover_autumn.png ve cover_winter.png (600×400). İlk üretimde görüntüler taslaktaki kapaklarla gözle karşılaştırılır ve farklar çalışma kaydına yazılır.
- test/events/router_test.dart:
  - couple, organizer, vendor, admin ve null rol için her yolun tablodaki yere gitmesi; :id desenleri;
  - çiftin /organizator'a, organizatörün /dugunler/yeni'ye gidememesi;
  - S05'ten açılan sayfalarda geri tuşunun S05'e dönmesi;
  - S04 açıkken rol couple'dan organizer'a ve vendor'a değişince yeni başlangıç sayfasına gidilmesi ve yığında tek sayfa kalması; S21 → S04 açıkken organizer'dan couple'a değişince aynı kural; vendor S04'teyken rolü couple olunca S05'in açılması; /dugunler/yeni veya /dugunler/:id açıkken rol değişince yalnız yeni başlangıç sayfasının kalması; açılışta önbellekten gelen rolün ardından sunucudan farklı rol gelince yeni başlangıç sayfasının açılması; active → inactive → farklı rolle active geçişi; ad değişikliği gibi rol dışı profil değişikliklerinde yığının değişmemesi;
  - S04'te couple ve organizer için geri düğmesi bulunması, vendor ve admin için bulunmaması;
  - kayıt sürerken S02'nin açık kalması (P03 davranışı korunur).
- Ekran testleri (test/events/events_screen_test.dart, event_form_test.dart, event_screen_test.dart, event_settings_test.dart, organizer_panel_test.dart, event_info_test.dart):
  - öğe sırası ve metinler;
  - öne çıkan düğün ve küçük kart sırası; büyük kart olmayan liste;
  - "Bugün" ve "Geçti" gösterimi; binlik ayraçsız sayı;
  - organizatör etiketi, büyük ve küçük kartta bekleme etiketi;
  - arşiv satırının sayısı, açılıp kapanması, sırası ve %60 opaklık;
  - boş durum, yer tutucu, önbellekten boş listenin yükleniyor kalması, 10 saniyelik süre aşımı, sonradan gelen sunucu görüntüsünün hatanın yerini alması, üç hata metni ve Tekrar dene;
  - önizlemenin canlı güncellenmesi ve dört tarih satırı biçimi;
  - tarih seçicinin firstDate, lastDate ve currentDate değerleri; vazgeçmenin değeri değiştirmemesi;
  - alan hatalarının ilk gönderimde çıkması;
  - oluşturmada onay ve 10 saniye sonunda S05'e dönülmesi, hata kutusu ve girilenlerin korunması;
  - düğün sayfasında yer tutucu, ilk belgeye göre görünüm seçimi ve bu geçişte giriş animasyonunun tekrar başlamaması, önbellekten gelen belgenin süre kuralı olmadan gösterilmesi, belge gelmeden 10 saniye sonunda kapanma, permission-denied ve sunucudan "belge yok" ile kapanma, network hatasında hata görünümü ve Tekrar dene;
  - Kaydet'in yalnız değişiklikte etkin olması, onay, süre aşımı ve geç onay notu;
  - kilitli tarih kutusunun dokunulamaması;
  - kodun kendiliğinden kontrolü, bulunan organizatör satırı, bulunamayan kod, kendi uid'sine ait kod, 9 karakterlik geçersiz giriş, paylaşım metninin yapıştırılınca koda dönüşmesi, lookup network ve permissionDenied hatası, alan değişince eski sonucun yok sayılması, permissionDenied alan hatası, atama ve kaldırma notları;
  - arşiv iletişim kutusu: Vazgeç'te değişiklik yok, Arşivle'de archive çağrısı ve sayfanın kapanması;
  - S21 selamlama ve özet cümleleri; liste yüklenirken kod kartının görünmemesi;
  - kodun kendiliğinden oluşturulması, önbellekten boş kod listesinin kod oluşturmaması, "Kod hazırlanıyor", 10 saniye ve akış hatasında "Kod alınamadı" ve Tekrar dene, sonradan gelen kodun hatanın yerini alması, create sürerken Tekrar dene'nin ikinci create başlatmaması;
  - Kopyala'nın panoya "7K3Q-9XMP" yazması (SystemChannels.platform üzerindeki Clipboard.setData çağrısı yakalanır) ve 2 saniye "Kopyalandı" göstermesi;
  - Paylaş'ın shareTextProvider ikamesini organizerShareText metniyle çağırması;
  - Yeni kod al iletişim kutusu, regenerate çağrısı, "Hazırlanıyor" ve hata kutusu;
  - koddaki ad farklıyken ve kesinleşmiş ad değişince syncName'in bir kez çağrılması;
  - düğün bilgileri görünümünün iki notu ve düzenleme düğmesi olmaması;
  - işlem sürerken bütün düğmelerin devre dışı olması ve iki hızlı dokunuşta deponun bir kez çağrılması;
  - hiçbir ekranda SnackBar bulunmaması.
- test/events/layout_test.dart: S05 (dolu, boş, arşiv açık, yükleniyor, hata), S06 yeni, S06 ayarları (organizatörlü ve organizatörsüz), S21 (dolu ve boş), düğün bilgileri ve iki iletişim kutusu 360×800 ve 412×915 boyutunda, 1,0 ve 1,3 metin ölçeğinde taşmadan açılır; düğmeler, alanlar, kartlar ve arşiv satırı en az 48 dp; alanların ve baş harf düğmesinin anlamsal etiketi vardır; süs simgeleri ve kapaklar anlamsal ağaçta yoktur.
- test/events/motion_test.dart: animasyon açıkken ekranlar 650 ms içinde son hâline gelir; yükleniyordan veriye geçişte giriş animasyonu tekrar başlamaz; disableAnimations true iken ilk karede içerik tam opaktır ve bekleyen animasyon yoktur.
- P-4.2'deki model testi değişiklikleri.
- Kural testleri (firebase/tests/, demo-dugunplan emülatörü):
  - events.test.mjs:
    - çiftin geçerli düğün oluşturması; başkası adına, ek alanla, archived true ile, organizatör alanıyla, 1 ve 81 karakter başlıkla, kırpılmamış başlıkla, 2027-13-01 ve 2027-6-1 günüyle oluşturmanın reddi;
    - doğrulanmamış, etkin olmayan, organizatör rolündeki ve oturumsuz kullanıcının oluşturamaması;
    - sahibin get ve ownerUid koşullu list okuması; başka çiftin get, koşulsuz list ve başkasının uid'siyle list okumasının reddi;
    - atanmış organizatörün get ve organizerUid koşullu list okuması; atanmamış, rolü couple'a dönmüş ve etkin olmayan organizatörün reddi; tedarikçi ve yöneticinin get reddi;
    - sahibin başlık ve şehir güncellemesi; dateKey, ownerUid ve geçersiz başlık değişikliğinin reddi;
    - arşivleme; arşivli belgede başlık değişikliğinin ve arşivden çıkarmanın reddi; silmenin reddi;
    - geçerli kodla atama; koddakinden farklı ad, başka organizatörün kodu, olmayan kod, etkin olmayan organizatör, rolü couple olan kod sahibi, sahibin kendisi ve eksik alanla atamanın reddi;
    - üç alanın birlikte kaldırılması; tek alan kaldırmanın reddi;
    - organizatör kodunu yeniledikten sonra eski kodla atamanın reddi ve atama değişmeden başlık güncellemesinin kabulü;
    - organizatörün düğünü güncelleyememesi; kaldırıldıktan sonra organizatörün get okumasının reddi.
  - organizer_codes.test.mjs:
    - organizatörün geçerli kod oluşturması; yanlış ad, başka uid, küçük harfli, 7 karakterli, O içeren kimlik ve ek alanla oluşturmanın reddi; çiftin ve etkin olmayan organizatörün oluşturamaması;
    - etkin ve doğrulanmış kullanıcının get okuması; doğrulanmamış, etkin olmayan ve oturumsuz kullanıcının get reddi;
    - uid koşullu kendi list okuması; koşulsuz list ve başkasının uid'siyle list reddi;
    - sahibin adı güncel adına eşitlemesi; başka ada, başka uid'e ve başkasının kodunu güncellemenin reddi;
    - sahibin silmesi; başkasının ve etkin olmayan sahibin silememesi.
  - closed.test.mjs: events kapalı listeden çıkar; dosya başındaki açıklama ve test adı "13 koleksiyon" olur.
  - users.test.mjs değişmez.
- P01'in 18 testi, altın görüntüleri ve test/offline_test.dart değişmeden geçer. P03 testlerinde yalnız yukarıda sayılan değişiklikler yapılır. Başka değişiklik gerekirse önce yeni numaralı görevle planlanır.
```

<a id="p-413"></a>

### P-4.13 — Doğrulama ve kayıt

```text
- dart format lib test, flutter analyze ve flutter test çalıştır (proje yolu Türkçe karakter içerdiği için gerekirse Türkçe karakter içermeyen geçici kopyada).
- firebase klasöründe npm ci ve npm test çalıştır; analiz firebase/node_modules varken de temiz olmalı.
- google-services.json ve proje anahtarıyla flutter build apk --debug --dart-define=DUGUNPLAN_EMULATOR=true derle, apksigner ile imzayı denetle.
- Kullanıcı izin verirse APK'yı telefona kur, P-3.3'teki gibi emülatörleri başlat ve adb reverse ile bağla.
- Emülatörde iki test hesabı kullanılır (gerçek e-posta gerekmez): çift ve organizatör. Doğrulama P-3.13'teki oobCodes yoluyla yapılır.
- Organizatör hesabı organizatör talebiyle kaydolur. Rol, P-3.13'teki 7. senaryonun REST biçimiyle verilir: users/<uid> belgesine updateMask.fieldPaths=role ve updateMask.fieldPaths=requestedRole ile, gövdede yalnız role=organizer gönderilir; böylece talep silinir. Bu, P14'teki yönetici onayını taklit eder.
- Şu senaryoları dene:
- 1. Çift: S05 boş durum → Düğün oluştur → başlık, gelecekte bir gün, şehir → S05'te büyük kart, doğru mevsim kapağı ve kalan gün.
- 2. Tarih seçicide geçmiş gün seçilemez.
- 3. Organizatör: S21 boş durum, kod kendiliğinden oluşur; Kopyala → "Kopyalandı".
- 4. Paylaş → Android paylaşım penceresi kod metniyle açılır; hiçbir uygulamaya gönderilmeden kapatılır.
- 5. Çift: S06 ayarları → kodu küçük harfle ve tiresiz yaz → organizatörün adı görünür → ekle → S05'te "Organizatör: {ad}".
- 6. Organizatör: S21'de düğün görünür; açınca salt okunur düğün bilgileri.
- 7. Organizatör: Yeni kod al → çift eski kodu yazar → "Bu kod etkin bir organizatöre ait değil. Kodu kontrol et."
- 8. Çift organizatörü kaldırır → organizatörün listesi kendiliğinden boşalır.
- 9. Çift başlığı değiştirir → "Değişiklikler kaydedildi."
- 10. adb reverse --remove-all ile bağlantıyı kes → düğün oluştur → 10 saniye sonra S05'te bekleme etiketi; yönlendirme yeniden kurulunca etiket kalkar. Bağlantı bu yolla kesilemezse senaryo "yapılmadı" yazılır; uçak modu veya emülatör bayraksız APK kullanılmaz, çünkü bekleyen düğün sonradan canlı projeye gidebilir.
- 11. Arşivle → "Arşivlenen düğünler (1)"; arşivli düğün salt okunur açılır.
- 12. Kullanıcı "Animasyonları kaldır" ayarını açarsa ekranlar hareketsiz açılır; ayarı kullanıcı açar ve kapatır. Kullanıcı ayarı değiştirmek istemezse "yapılmadı" yazılır.
- S05 (dolu), S06 yeni, S06 ayarları ve S21 ekran görüntülerini durum çubuğu kırpılmış olarak docs/ekranlar/P04-S05.png, P04-S06-yeni.png, P04-S06.png ve P04-S21.png adıyla kaydet. Görüntülerde gerçek kişisel bilgi bulunmaz.
- Görüntüleri onaylanan taslakla karşılaştır; her farkı listele ve nedenini yaz.
- Komutları (proje kimliği yer tutucuyla), sürümleri, paket gerekçesini, sonuçları ve yapılmayan kontrolleri çalışma kaydına, durumu rehbere yaz.
```

<a id="p-414"></a>

### P-4.14 — Canlı kurallar ve kullanıcının kendi hesaplarıyla denemesi (onaya bağlı)

```text
- Bu adım canlı dağıtımdır ve kullanıcının açık onayı olmadan yapılmaz.
- Onay yoksa çalışma kaydına "yapılmadı" yazılır; canlı projede düğün oluşturma ve kod işlemleri kurallar yüklenene kadar reddedilir.
- Onay verilirse yalnız Firestore kuralları npx firebase deploy --only firestore:rules --project <proje-kimliği> ile yüklenir; indeks, başka hizmet veya veri yüklenmez.
- Ardından emülatör bayrağı olmadan derlenen APK ile kullanıcı kendi çift hesabıyla düğün oluşturur.
- Organizatör denemesi isterse kullanıcı başka bir e-posta adresiyle organizatör talebiyle kayıt olur. Rolü, P14 gelene kadar Firebase konsolunda o users belgesinde role alanını organizer yapıp requestedRole alanını silerek kendisi verir. Asistan canlı veritabanına yazmaz.
- Asistan kullanıcının şifresini girmez veya görmez.
- Sonuç ve yüklenen kural dosyasının Git kaydı çalışma kaydına yazılır; asistanın görmediği adımlar kullanıcının bildirdiği olarak yazılır.
```

## Teknik gereksinimler ve iş kuralları

- Her düğünün tek sahibi ve en fazla bir organizatörü vardır. Düğün sahibi ve günü değişmez. Arşiv tek yönlüdür ve arşivli düğün güncellenemez. Düğün silinmez.
- Organizatör yalnız kendisinin paylaştığı güncel kodla atanır. Kurallar kodun güncel olduğunu, organizatörün rolünü ve etkinliğini, düğüne yazılan adın koddaki adla aynı olduğunu denetler. Yeni kod alınınca eski kod çalışmaz. Önceki atamalar kalır.
- Organizatör atandığı düğünü yalnız okur. Ataması kaldırılırsa veya rolü değişirse okuma reddedilir ve ekranda önceki düğün kalmaz.
- Rol değişince önceki rolün sayfaları yığında kalmaz.
- Sunucu onayı gelmeyen düğün ve değişiklik kesinleşmiş gösterilmez. Önbellekten gelen boş liste "düğün yok" sayılmaz.
- Firebase türleri presentation ve domain katmanına girmez. Günlüğe uid, kod, ad veya e-posta yazılmaz.
- Kapaklar ve kemerli çizim süstür; kodla çizilir, internet veya dosya kullanmaz. Animasyonlar döngü yapmaz ve animasyon azaltma tercihinde oynamaz.
- Firebase proje kimliği belgelere ve kayda yazılmaz. Testlerde gerçek Firebase'e bağlanılmaz. Canlı projeye yalnız P-4.14 ile, onayla dokunulur.

## Kabul Kriterleri

- **AC-4.1** (P-4.1 · pubspec ve kilit dosyasını incele): Yalnız share_plus eklenmiş; çözülen sürüm ve gerekçe kayıtlı; varsa Android ayar değişikliği gerekçeli; tarih, resim, SVG, animasyon veya test paketi yok.
- **AC-4.2** (P-4.2 · test/models/ testlerini çalıştır): 16 koleksiyon adı tanımlı; organizatör alanları üçü birlikte bulunur veya bulunmaz; kod biçimi ve ad sınırı denetlenir; OrganizerCode modeli diğer modellerle aynı kalıpta; P02 testlerinde yalnız P-4.2'de sayılan değişiklikler var.
- **AC-4.3** (P-4.3 · npm test): events ve organizer_codes için olumlu ve olumsuz bütün durumlar beklenen sonucu verir; eski kodla atama ve başkasının kodlarını listeleme reddedilir; arşivli düğün güncellenemez; 13 koleksiyon kapalı; users testleri değişmeden geçer.
- **AC-4.4** (P-4.4 · event_rules_test'i çalıştır): Türkiye günü, kalan gün, mevsim, tarih biçimleri, sıralama, doğrulayıcı sınırları ve kod işlevleri beklenen sonucu verir.
- **AC-4.5** (P-4.5 · failure_mapping_test ve test/account/source_rules_test'i çalıştır, depo kodunu incele): Her hata kodu tablodaki değere çevrilir; güncellemeler yalnız belirtilen alanları yazar; kod sorgusu sunucudan yapılır; dört sağlayıcı lib/app/session.dart içindedir; presentation ve domain katmanında Firebase içe aktarması yoktur.
- **AC-4.6** (P-4.6 · router_test'leri ve event_screen_test'i çalıştır): Dört rolün her yolu tablodaki yere gider; sayfa türleri ve geri tuşu kuralları sağlanır; rol değişiminde yığında eski sayfa kalmaz; S04'teki geri düğmesi role göre doğrudur; düğün sayfası görünümü ilk belgeye göre seçer ve erişim kaybı, süre aşımı ve hata kurallarına uyar.
- **AC-4.7** (P-4.7 · cover_test, layout_test ve motion_test'i çalıştır, P-4.13 karşılaştırmasını incele): Kapaklar dört mevsim ve dört pencerede çizilir ve altın görüntülerle eşleşir; üreteç beklenen diziyi verir; P03 parçalarına yalnız sayılan isteğe bağlı parametreler eklenmiş; süs öğeleri anlamsal ağaçta yoktur; animasyon azaltmada ilk kare son hâldir; taslakla karşılaştırmada yazı tipi, sistem bileşenleri, promptlarda büyütülen ölçüler ve kabul edilen iki çizim farkı dışında fark kalmaz.
- **AC-4.8** (P-4.8 · events_screen_test'i çalıştır): Öne çıkan düğün ve sıralama doğru; Bugün ve Geçti gösterimi, etiketler, arşiv satırı, boş durum, yükleniyor, süre aşımı ve hata metinleri doğru yerde görünür.
- **AC-4.9** (P-4.9 · event_form_test'i çalıştır): Önizleme canlı güncellenir; geçmiş gün seçilemez; alan hataları ilk gönderimde çıkar; oluşturma onayda veya 10 saniyede S05'e döner; hata girilenleri korur.
- **AC-4.10** (P-4.10 · event_settings_test'i çalıştır): Tarih düzenlenemez; Kaydet yalnız değişiklikte etkin; kod kendiliğinden kontrol edilir, organizatörün adı görünür; eski sonuç yok sayılır; bulunamayan kod ve reddedilen atama alan hatası, lookup ağ hatası hata kutusu verir; kaldırma ve arşivleme çalışır.
- **AC-4.11** (P-4.11 · organizer_panel_test ve event_info_test'i çalıştır): Selamlama ve özet cümleleri doğru; kod kendiliğinden oluşur, önbellekten boş liste kod oluşturmaz, hazırlanıyor ve alınamadı durumları doğru; Kopyala, Paylaş, Yeni kod al ve ad eşitleme çalışır; düğün bilgileri salt okunurdur ve doğru notu gösterir.
- **AC-4.12** (P-4.12 · flutter test ve npm test): Bütün testler geçer; P01 testleri, altın görüntüleri ve offline_test değişmemiştir; P03 testlerinde yalnız P-4.12'de sayılan değişiklikler vardır.
- **AC-4.13** (P-4.13 · Kaydı ve ekran görüntülerini incele): Analiz temiz, APK imzası projedeki anahtarla aynı, on iki telefon senaryosunun sonucu ayrı yazılmış, taslakla farklar listelenmiş, yapılmayanlar belirtilmiş, kayıtta proje kimliği yok.
- **AC-4.14** (P-4.14 · Kaydı incele): Onay varsa yalnız Firestore kuralları yüklenmiş ve kullanıcı denemesi yazılmış; onay yoksa "yapılmadı" yazılmış.

## Kapsam Dışı

- S07 plan özeti ve planlama ekranları (P05 ve sonrası); düğün kartının S07'ye bağlanması.
- Düğünü silme, arşivden çıkarma, düğün gününü değiştirme.
- Bir düğüne birden çok organizatör; organizatörün kendini düğünden çıkarması; organizatörün çiftin adını görmesi.
- Organizatör adını değiştirdiğinde önceden atandığı düğünlerdeki organizerName alanının güncellenmesi; kod belgesindeki ad P-4.11'deki gibi eşitlenir, düğünlerdeki ad atama anındaki hâliyle kalır.
- Organizatörü e-postayla veya listeden seçme; organizatöre bildirim gönderme.
- Rol talebini onaylama (P14). Bu aşamada organizatör rolü emülatörde REST isteğiyle, canlıda kullanıcı tarafından Firebase konsolundan verilir.
- Açık sayfada gece yarısı gün değişiminin kendiliğinden yansıması; gün, ekran açıldığında ve uygulama ön plana döndüğünde hesaplanır.
- Kapak fotoğrafı yükleme, Firebase Storage, gerçek fotoğraf veya internetten görsel.
- Android uygulama bağlantıları (deep link), karanlık tema, iOS ve web.

## Çıktılar

Planlanan yollar: `pubspec.yaml`, `pubspec.lock`, `lib/core/firebase/collections.dart`, `lib/core/model/values.dart`, `lib/core/theme.dart`, `lib/app/router.dart`, `lib/app/session.dart`, `lib/features/account/presentation/profile_screen.dart`, `lib/features/account/presentation/widgets/account_widgets.dart`, `lib/features/events/domain/wedding_event.dart`, `lib/features/events/domain/organizer_code.dart`, `lib/features/events/domain/event_rules.dart`, `lib/features/events/domain/event_repository.dart`, `lib/features/events/domain/organizer_code_repository.dart`, `lib/features/events/data/`, `lib/features/events/presentation/`, `lib/features/events/presentation/widgets/`, `firebase/firestore.rules`, `firebase/tests/events.test.mjs`, `firebase/tests/organizer_codes.test.mjs`, `firebase/tests/closed.test.mjs`, `test/models/`, `test/account/fakes.dart`, `test/account/profile_test.dart`, `test/account/motion_test.dart`, `test/account/layout_test.dart`, `test/account/account_status_test.dart`, `test/account/router_test.dart`, `test/events/`, `test/goldens/cover_*.png`, `docs/ekranlar/P04-S05.png`, `docs/ekranlar/P04-S06-yeni.png`, `docs/ekranlar/P04-S06.png`, `docs/ekranlar/P04-S21.png`.

Planla birlikte kaydedilenler: `docs/ekranlar/P04-taslak.png`, `docs/ekranlar/P04-taslak.html`, `docs/ekranlar/P04-kapak.js`.

Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.
