# P05 — Plan özeti: S07 ve kapak ışıkları

**Amaç:** Düğüne dokununca açılan [S07 Plan özetini](../docs/02-functional-requirements.md) ekle. S07 kalan günü, sıradaki işi, bütçeyi, katılımı ve masa düzenini bir arada gösterir. Düğün ayarlarını S07'deki dişli simgesine taşı. budgets, expenses, guests, rsvps, tables ve tasks koleksiyonları için okuma kurallarını, okuma depolarını ve özet hesaplarını yaz. Kapaklara sabah ve gece ışıklarını ekle.

**Bağlam:**

- P04 tamamlandı. S05, S06, S21, events ve organizer_codes kuralları hazır. 821 Dart ve 101 kural testi geçiyor. Önce şu belgeleri oku:
  - [çalışma kuralları](../AGENTS.md);
  - [ekran akışları](../docs/02-functional-requirements.md);
  - [mimari](../docs/03-technical-architecture.md);
  - [veri modeli](../docs/04-database-design.md);
  - [arayüz kuralları](../docs/05-ui-ux-guidelines.md);
  - [yetki belgesi](../docs/06-authentication-authorization.md);
  - [P04](04-dugun.md).

  P02'deki Budget, Expense, Guest, Rsvp, SeatingTable ve PlanTask modelleri değişmeden kullanılır.
- **Taslak:**
  - Ekranın görünümü kod yazılmadan önce kullanıcıyla birkaç sürümde belirlendi ve onaylandı: [P05 ekran taslağı](../docs/ekranlar/P05-taslak.png). Tarayıcıda açılan hâli [P05-taslak.html](../docs/ekranlar/P05-taslak.html).
  - Taslak ile bu promptlar çelişirse promptlardaki metin ve ölçüler geçerlidir.
  - Taslaktaki telefon çerçevesi yaklaşık 270 px genişliğindedir. Bu yüzden promptlarda bazı ölçüler P04'teki karşılıklarıyla aynı tutulmuştur; ör. büyük kart S05'teki büyük karttır.
  - Taslaktaki simgeler internetten yüklenir. Uygulama yalnız Flutter'ın yerleşik Material simgelerini kullanır.
  - Taslakla bilinen farklar; P-5.11 karşılaştırmasında beklenen farklar olarak yazılır:
    - yükleniyor örneğinde tarih satırı kısa ve üç yer tutucu vardır; uygulamada uzun tarih ve dört yer tutucu bulunur;
    - "bir bölüm yüklenemedi" örneğinde açık görevli Sıradaki iş kartı vurgusuzdur; uygulamada P-5.6'daki vurgu vardır;
    - arşivli örnekteki bütçe kartında yüzde satırı yoktur; uygulamada P-5.9'daki satır vardır;
    - "Yakında" kartlarındaki ve arşivli kartlardaki opaklık uygulanmaz (P-5.6, P-5.8).
- **Bölümlerin açılış sırası:** S07'nin dört bölümü (Sıradaki iş, Bütçe, Katılım, Masa düzeni) kendi ekranlarını açar: S13, S08, S10 ve S12. Bu ekranlar sonraki modüllerdedir:
  - Bütçe P06'da;
  - Davetliler P07'de;
  - Masa düzeni P08'de;
  - Görevler P09'da.

  P05 bittiğinde dört bölüm "Yakında" etiketiyle durur, dokunulamaz ve veri okumaz.
- **P05'in şimdi yaptıkları:**
  - okuma kurallarını, okuma depolarını, özet hesaplarını ve kartların dolu, boş, yükleniyor ve hata durumlarını yazar;
  - bu durumları otomatik testlerle doğrular.

  Sonraki modül S07'nin ekran kodunu değiştirmez; [P-5.4](#p-54)'teki bölüm haritasına kendi ekranının açıcısını ekler. Böylece o bölümün okuması ve kartı kendiliğinden çalışır. Yazma kuralları ve yazma işlemleri kendi modüllerindedir.
- **Kapak ışıkları:** Aynı mevsimdeki düğünler P04'te aynı kapağı alıyordu. P05 her mevsime üç ışık verir: sabah, akşamüstü ve gece. Akşamüstü P04'te onaylanan kapağın kendisidir. Işık düğünün kimliğinden kendiliğinden ve hep aynı seçilir; çift seçmez. Taslaktaki ışıkları çizen [P05-kapak.js](../docs/ekranlar/P05-kapak.js) bu planın parçasıdır. P04-kapak.js değişmez.
- P04'ün bağlamında şu kural yazılıydı: "P05 kart dokunuşunu S07'ye bağlarken bu kuralı yeni numaralı görevle değiştirir." Bu değişiklik [P-5.5](#p-55) ile yapılır:
  - S05 ve S21'deki kartlar S07'yi açar;
  - P-4.11'deki salt okunur düğün bilgileri görünümü kaldırılır, çünkü S07 aynı bilgiyi (gün, şehir, kalan gün) gösterir.
- Plan, koddan önce konuşmayı görmeyen bağımsız bir ajana yalnız belgeler, taslak ve mevcut kodla incelettirildi. Ajan 13 bulgu bildirdi (1 engelleyici, 7 önemli, 5 küçük). Koda ilişkin iddiaları mevcut kodla doğrulandı ve hepsi bu metne işlendi. Bekleyen düzenlemeyle ilgili bulguda kullanıcının onayladığı "onaylanmamış kayıt toplamlara eklenmez" kuralı korundu; sonucu P-5.3'te açıkça yazıldı. Ayrıntı çalışma kaydındadır.
- Otomatik testler Firebase'e bağlanmaz. Telefon denemesi P-3.3'teki gibi emülatörlere bağlanan hata ayıklama derlemesiyle yapılır; canlı projeye test verisi yazılmaz. Canlı kuralların yüklenmesi yalnız [P-5.12](#p-512) ile ve kullanıcının açık onayıyla yapılır. Firebase proje kimliği hiçbir belgeye, komut örneğine veya kayda yazılmaz.

## Promptlar

<a id="p-51"></a>

### P-5.1 — Okuma türleri ve depo arayüzleri

```text
- Paket eklenmez; P05 mevcut paketlerle yapılır.
- lib/core/model/synced.dart (Firebase içermez):
  - Synced<T>: value, hasPendingWrites;
  - SyncedList<T>: items (List<Synced<T>>), isFromCache;
  - SyncedDoc<T>: item (Synced<T>?; belge yoksa null), isFromCache;
  - DataFailure enum: network, permissionDenied, unknown;
  - DataException(DataFailure failure);
  - dataFailureOf(String code), eventFailureOf ile aynı eşleme: unavailable ve deadline-exceeded → network, permission-denied → permissionDenied, diğerleri → unknown.
- Yalnız okuma yöntemleri olan depo arayüzleri (yazma yöntemleri kendi modüllerinde eklenir):
  - lib/features/budget/domain/budget_repository.dart: BudgetRepository
    - Stream<SyncedDoc<Budget>> watchBudget(String eventId);
    - Stream<SyncedList<Expense>> watchExpenses(String eventId);
  - lib/features/guests/domain/guest_repository.dart: GuestRepository
    - Stream<SyncedList<Guest>> watchGuests(String eventId);
    - Stream<SyncedList<Rsvp>> watchRsvps(String eventId);
  - lib/features/seating/domain/table_repository.dart: TableRepository
    - Stream<SyncedList<SeatingTable>> watchTables(String eventId);
  - lib/features/tasks/domain/task_repository.dart: TaskRepository
    - Stream<SyncedList<PlanTask>> watchTasks(String eventId).
- Hatalar akışta DataException olarak bildirilir.
- events modülündeki EventItem, EventListSnapshot, EventSnapshot ve EventFailure değişmez.
```

<a id="p-52"></a>

### P-5.2 — Okuma kuralları

```text
- firebase/firestore.rules dosyasına P05 bölümü eklenir; P02–P04 kuralları değişmez.
- Dosya başındaki açıklama güncellenir. Eklenecek metin: "P05: budgets, expenses, guests, rsvps, tables ve tasks için sahibin ve atanmış organizatörün okuması (P-5.2). Yazma kuralları P06–P09'da eklenir. Diğer 7 koleksiyonun kuralları kendi modülünde eklenir."
- eventPath(eventId) ve canReadEvent(eventId) işlevleri yazılır. canReadEvent şunların hepsini ister:
  - activeProfile();
  - events/{eventId} belgesinin bulunması;
  - belgede ownerUid'in kendi uid'si olması ya da organizerUid'in kendi uid'si olması ve rolünün organizer olması.
- Arşivli düğünün verisi de okunur.
- budgets/{eventId}:
  - get: canReadEvent(eventId);
  - list, create, update ve delete kapalı;
  - belgede eventId alanı yoktur, belge kimliği düğün kimliğidir;
  - kural resource'a değil yol değişkenine baktığı için belge yokken de çalışır: sahip ve atanmış organizatör olmayan bütçe belgesini okur ve "belge yok" sonucunu alır. S07'deki "hedef belirlenmedi" durumu buna dayanır.
- expenses, guests, rsvps, tables ve tasks koleksiyonlarında ({id}):
  - get ve list: canReadEvent(resource.data.eventId);
  - create, update ve delete kapalı.
- Diğer beş koleksiyonda olmayan belgeye get okuması resource boş olduğu için reddedilir. S07 bu koleksiyonları yalnız liste sorgusuyla okuduğu için sorun değildir.
- Liste sorguları where('eventId', '==', X) ile yapılır.
- Koşulsuz liste ve başka düğünün kimliğiyle yapılan liste reddedilir.
- Sorgularda orderBy yoktur; sıralama istemcide yapılır. Bu yüzden indeks gerekmez.
```

<a id="p-53"></a>

### P-5.3 — Özet kuralları

```text
- Saf işlevler; Firebase ve Flutter içermez. Bugün P-4.4'teki turkeyToday(nowProvider()) ile verilir.
- lib/core/model/money.dart: formatMoney(int kurus).
  - Binlik ayraç nokta, ondalık ayraç virgüldür.
  - Kuruş kısmı 0 ise ondalık yazılmaz, değilse iki basamak yazılır.
  - Sayı ile ₺ arasında bölünmez boşluk (U+00A0) bulunur.
  - Örnekler: 18600000 → "186.000 ₺", 4250000 → "42.500 ₺", 123450 → "1.234,50 ₺", 0 → "0 ₺".
- lib/features/plan/domain/plan_rules.dart:
- Bekleyen yazma kuralı yeni belgeye de var olan belgedeki düzenlemeye de uygulanır. Firestore yerel görüntüde onaylı eski değeri vermez. Bu yüzden düzenlenen belge onay gelene kadar toplamlara ve sayılara katılmaz:
  - düzenlenen gider toplamdan düşer;
  - düzenlenen davetli sayılmaz;
  - yanıtı değişen davetli bekliyor sayılır.
  - Kart bunu bekleme etiketiyle belirtir. Bu, kullanıcının onayladığı "onaylanmamış kayıt toplamlara eklenmez" kuralının bilinen sonucudur.
- budgetSummaryOf(SyncedDoc<Budget>? budget, List<Synced<Expense>> expenses) şunları döner:
  - spent: bekleyen yazması olmayan giderlerin amountKurus toplamı. Bekleyen gider toplama eklenmez.
  - target: bütçe belgesi varsa targetKurus, yoksa null. Bekleyen yazmalı hedef de gösterilir, çünkü toplam değildir.
  - percent: hedef varsa spent × 100 ~/ target (aşağı yuvarlanır; %99,8 "%99" olur); hedef yoksa null.
  - remaining: target − spent (spent ≤ target ise).
  - over: spent − target (spent > target ise).
  - noTarget: hedef yok ve spent = 0.
  - hasPending: bütçe belgesinde veya bir giderde bekleyen yazma var.
- attendanceOf(List<Synced<Guest>> guests, List<Synced<Rsvp>> rsvps) şunları döner:
  - Bekleyen yazması olan davetli sayılmaz.
  - Her davetlinin durumu, kimliği davetlinin kimliğine eşit ve bekleyen yazması olmayan yanıtın durumudur. Böyle yanıt yoksa bekliyor sayılır (docs/04).
  - Davetlisi olmayan yanıt yok sayılır.
  - total, attending, pending, declined;
  - hasPending: bir davetlide veya yanıtta bekleyen yazma var.
- seatingOf(List<Synced<SeatingTable>> tables, guests, rsvps) şunları döner:
  - tableCount: bekleyen yazması olmayan masa sayısı;
  - attending: attendanceOf ile aynı;
  - seated: geliyor durumundaki, bekleyen yazması olmayan ve tableId'si dolu davetli sayısı;
  - hasPending: masada, davetlide veya yanıtta bekleyen yazma var.
- tasksOf(List<Synced<PlanTask>> tasks) şunları döner:
  - Görev listesi para veya katılım toplamı değildir. Bu yüzden bekleyen görev sıralamaya ve sayıya katılır.
  - open: done false olan görevler. Sıra:
    - tarihliler dueDate'e göre artan; böylece en eski geciken görev en başa çıkar;
    - ardından tarihsizler;
    - eşitlikte title, sonra id (String.compareTo).
  - total: bütün görevlerin sayısı;
  - next: open'ın ilki;
  - following: open'ın sonraki en çok iki görevi;
  - empty: total = 0;
  - allDone: total > 0 ve open boş;
  - hasPending: bir görevde bekleyen yazma var.
- shortDate(dateKey, today):
  - |daysUntil| < 183 ise "26 Aralık" biçimi;
  - değilse P-4.4'teki formatDate biçimi ("12 Haziran 2027").
- dueText(dateKey, today), d = daysUntil(dateKey, today):
  - d < 0 → "{−d} gün gecikti · {shortDate}";
  - d = 0 → "Bugün · {shortDate}";
  - d = 1 → "Yarın · {shortDate}";
  - 2 ≤ d ≤ 13 → "{d} gün sonra · {shortDate}";
  - 14 ≤ d ≤ 59 → "{d ~/ 7} hafta sonra · {shortDate}";
  - 60 ≤ d ≤ 364 → "{d ~/ 30} ay sonra · {shortDate}";
  - d ≥ 365 → "{d ~/ 365} yıl sonra · {shortDate}".
- possessive(int n): sayıya Türkçe iyelik eki ekler ("40'ı"). Ek, sayının okunuşundaki son kelimeye göre seçilir:
  - 0 sıfır → 'ı;
  - birler basamağı 0 değilse: 1 'i, 2 'si, 3 'ü, 4 'ü, 5 'i, 6 'sı, 7 'si, 8 'i, 9 'u;
  - yoksa onlar basamağı 0 değilse: 10 'u, 20 'si, 30 'u, 40 'ı, 50 'si, 60 'ı, 70 'i, 80 'i, 90 'ı;
  - yoksa yüzler basamağı 0 değilse 'ü (yüz);
  - yoksa binler kısmı 0 değilse 'i (bin);
  - diğerlerinde 'u (milyon).
  - Örnekler: 40'ı, 1'i, 26'sı, 100'ü, 140'ı, 2000'i.
- lib/features/events/domain/event_rules.dart'a eklenir:
  - enum CoverLight { morning, evening, night } (sabah, akşamüstü, gece);
  - coverLightOf(String eventId) şöyle hesaplanır:
    - kimliğin UTF-16 kod birimleri üzerinde 32 bit FNV-1a: h = 0x811C9DC5; her birim için h = h XOR birim, h = (h × 0x01000193) & 0xFFFFFFFF;
    - sonuç [morning, evening, night][h % 3];
    - String.hashCode kullanılmaz, çünkü çalıştırmalar arasında aynı kalacağı garanti değildir;
    - örnekler: '' → 0x811C9DC5 → evening; 'a' → 0xE40C292C → evening; 'd1' → 0x881D13E6 → morning; 'c' → 0xE60C2C52 → night.
```

<a id="p-54"></a>

### P-5.4 — Firestore uygulamaları, sağlayıcılar ve bölüm haritası

```text
- Her modülün data klasörüne yazılır: FirestoreBudgetRepository (budget), FirestoreGuestRepository (guests), FirestoreTableRepository (seating), FirestoreTaskRepository (tasks).
- watchBudget: budgets/{eventId} belgesini snapshots(includeMetadataChanges: true) ile dinler.
  - Belge yoksa item null olur.
  - Budget.fromMap'in reddettiği belge unknown hatasıdır (P-4.5'teki tek belge kuralı).
- Liste yöntemleri where('eventId', isEqualTo: eventId).snapshots(includeMetadataChanges: true) kullanır.
  - Modelin reddettiği belge atlanır ve akış hata vermez (P-4.5).
  - Günlüğe yalnız koleksiyon ve alan adı yazılır.
- Her belgenin metadata.hasPendingWrites değeri Synced'e, anlık görüntünün metadata.isFromCache değeri listeye veya belgeye taşınır.
- FirebaseException kodu dataFailureOf ile DataException'a çevrilir; diğer hatalar unknown olur.
- Sağlayıcılar lib/app/session.dart içinde, P04 sağlayıcılarının yanında tanımlanır: budgetRepositoryProvider, guestRepositoryProvider, tableRepositoryProvider, taskRepositoryProvider. Testler bunları ikameyle değiştirir.
- Bölüm haritası: lib/features/plan/presentation/plan_links.dart.
  - enum PlanSection { tasks, budget, guests, tables }: ekrandaki sıra.
  - typedef PlanOpener = void Function(BuildContext context, String eventId).
  - planLinksProvider = Provider<Map<PlanSection, PlanOpener>>. Varsayılan değeri P05'te boş haritadır.
  - Haritada bulunmayan bölüm "Yakında" görünür, dokunulamaz ve abonelik kurmaz; o bölüm için hiçbir okuma yapılmaz.
  - Sonraki modüller kendi satırını ekler: P06 budget, P07 guests, P08 tables, P09 tasks. Örnek: (context, id) => context.push(Paths.budget(id)). S07'nin ekran kodu bunun için değişmez.
- Firebase türleri data katmanında kalır. presentation ve domain katmanları Firebase'i görmez; P03'teki source_rules_test yeni klasörleri de kapsar.
- Günlüğe uid, düğün kimliği, ad veya e-posta yazılmaz.
```

<a id="p-55"></a>

### P-5.5 — Yönlendirme, düğün sayfası ve ayarlara geçiş

```text
- Paths'e eventSettings(id) eklenir: '/dugunler/$id/ayarlar', rota deseni '/dugunler/:id/ayarlar'. Üst düzey rotadır (iç içe değildir), MaterialPage olarak tanımlanır ve push ile açılır. Animasyon azaltmada P-4.6'daki gibi NoTransitionPage'dir.
- redirectFor'da couple için izinli yollara /dugunler/:id/ayarlar eklenir (:id boş değil ve / içermez).
- organizer için /organizator/:id/ayarlar izinli değildir; /organizator'a yönlenir.
- Tablonun diğer satırları değişmez:
| Durum | İzinli yollar | Diğer her yol → |
| active, couple | /dugunler, /dugunler/yeni, /dugunler/:id, /dugunler/:id/ayarlar, /profil | /dugunler |
| active, organizer | /organizator, /organizator/:id, /profil | /organizator |
- EventScreen'e settings parametresi (bool, varsayılan false) eklenir:
  - /dugunler/:id → EventScreen(owner: true): S07;
  - /organizator/:id → EventScreen(owner: false): S07;
  - /dugunler/:id/ayarlar → EventScreen(owner: true, settings: true): düğün ayarları.
- P-4.6'daki belge kuralları iki sayfada da aynıdır:
  - önbellekten gelen belge hemen gösterilir;
  - permission-denied, sunucudan "belge yok" veya 10 saniyede belge gelmemesi sayfayı kapatır ve rolün başlangıç sayfasına dönülür;
  - network ve unknown hatasında "Düğün yüklenemedi." hata görünümü ve "Tekrar dene" gösterilir.
- Tek AccountScaffold'u yine event_screen.dart kurar.
- S07 (settings false):
  - başlık her zaman "Plan özeti";
  - belge gelene kadar P-4.7'deki büyük kart yer tutucusu (200 dp, köşe 20) görünür;
  - belge gelince P-5.8'deki plan görünümü görünür;
  - belge canlı izlenir; arşiv, başlık, şehir ve organizatör değişiklikleri hemen yansır;
  - AccountScaffold animate: false ile kurulur; giriş P-5.6'daki sıralı belirmedir.
- Düğün ayarları (settings true):
  - başlık "Düğün ayarları"; belge gelene kadar P-4.7'deki önizleme yer tutucusu (160 dp) görünür;
  - ilk belge arşivli değilse P-4.10 görünümü açılır. Sayfa açıkken belge arşivlense de görünüm değişmez (P-4.6).
  - İlk belge arşivliyse sayfa aşağıdaki kuralla kapanır ve S07'ye dönülür.
- Ayarlar sayfasından S07'ye dönüş:
  - yığında ayarların altındaki sayfa Paths.event(id) ise pop yapılır;
  - değilse ayarlar sayfası Paths.event(id) ile değiştirilir (pushReplacement);
  - kural ilk belgenin arşivli gelmesinde ve arşivlemede geçerlidir;
  - EventScreen'deki P04 yedeği (geri dönülecek sayfa yoksa go(Paths.events)) kaldırılır.
- Arşivleme (P-4.10): sunucu onayında veya 10 saniye sonra ayarlar sayfası yukarıdaki kuralla kapanır ve S07'ye dönülür (P04'te S05'e dönülüyordu). S07'de arşiv notu görünür ve dişli kalkar. P-4.10'un diğer kuralları değişmez.
- Düğün bilgileri görünümü (P-4.11, event_info_view.dart) kaldırılır. Onunla birlikte EventView.info ile yalnız onun kullandığı EventTexts.info, EventTexts.infoNote ve EventTexts.archivedNote da kaldırılır. Organizatör ve arşivli düğün S07'yi görür.
- S05 ve S21'deki kart dokunuşları değişmez (Paths.event(id) ve Paths.organizerEvent(id) push edilir); artık S07 açılır.
- Yeni düğün formu (P-4.9):
  - form açılınca newId bir kez alınır;
  - önizlemenin kapak ışığı ve oluşturulan düğünün kimliği bu değerdir;
  - hata sonrası yeniden gönderimde aynı kimlik kullanılır;
  - P-4.9'un diğer kuralları değişmez.
- Rol veya etkinlik değişince açık düğünün ve bölümlerin verisi bırakılır, abonelikler kapanır (P-4.6).
```

<a id="p-56"></a>

### P-5.6 — Görsel tasarım ve animasyon

```text
- Onaylanan taslaktaki görünümü uygula. P-3.7 ve P-4.7 kuralları geçerlidir.
- Palette'e eklenen renkler (P-5.6):
  - softIcon #B9AEB2: ok simgesi, "Yakında" kartının simgesi, açık görev dairesi;
  - soonBox #EFEAEC: "Yakında" etiketinin zemini;
  - nextLine #E6D3B3 ve nextTint #FFFBF4: sıradaki iş kartının çizgisi ve zemin geçişi;
  - dueText #8A5A1E: görevin tarih satırı;
  - lateLine #EBC9C9 ve lateTint #FFF7F7: geciken görev kartının çizgisi ve zemin geçişi;
  - declined #C98A8A: "gelmiyor" çubuk parçası ve göstergesi.
- Çubuklarda var olan renkler kullanılır: zemin skeleton #F1EBE9, bütçe dolgusu #652E42, aşım error #A32D2D, geliyor success #3B6D11, bekliyor lockedLine #D9CFD2. Başka yeni renk yoktur.
- P03 ve P04 parçaları taşınmadan kullanılır: AccountScaffold (actions, animate), InfoNote (icon), SecondaryButton (icon), P-3.11'deki bekleme etiketi, EventHeroCard, SkeletonBox.
- Bu parçalarda yalnız şu değişiklikler yapılır:
  - EventHeroCard'ın onTap'i isteğe bağlı olur (VoidCallback?). Null iken dokunma, dalga efekti ve düğme anlamı yoktur. S05 ve S21 onTap vermeye devam eder.
  - Kapak ışığı P-5.7'deki gibi eklenir.
- Diğer P03 ve P04 parçaları değişmez.
- S07 parçaları lib/features/plan/presentation/widgets/ altında olur.
- Plan kartı (PlanCard):
  - beyaz, köşe 16 dp, 1 dp #ECE3E6 çizgi, gölgesiz, iç boşluk 12 dp;
  - başlık satırı:
    - solda 20 dp bölüm simgesi (#8A6F78; "Yakında"da softIcon);
    - 8 dp sonra başlık (14 sp orta kalınlık, #282428);
    - sağda "Yakında" etiketi veya, kart dokunulabiliyorsa, 20 dp chevron_right (softIcon);
  - içerik başlık satırının 6 dp altında başlar.
- Dokunulabilir kart:
  - kartın tamamı köşesi 16 dp olan InkWell'dir ve en az 48 dp yüksekliktedir;
  - anlamsal etiketi bölüm başlığı ve kartın özet metnidir, düğme olarak işaretlenir;
  - kartın içindeki ilk adım düğmesi ayrı düğmedir.
- "Yakında" kartı dokunulamaz; anlamsal etiketi "{başlık}, yakında". Taslaktaki %85 opaklık uygulanmaz, çünkü #6B6266 metnin karşıtlığını 4,5:1'in altına düşürür. Soluk görünüm yalnız simge rengiyle verilir.
- "Yakında" etiketi: zemin soonBox, köşe 12 dp, iç boşluk 3×10 dp, metin 12 sp #6B6266.
- Sıradaki iş vurgusu:
  - çizgi nextLine;
  - zemin yukarıdan aşağı nextTint'ten beyaza geçer;
  - solda 3 dp genişliğinde #B88B4C şerit vardır; şeridin üstte ve altta 12 dp boşluğu, sağ köşelerinde 3 dp yuvarlaklık bulunur.
  - Öne çıkan görev gecikmişse çizgi lateLine, zemin lateTint'ten beyaza, şerit #A32D2D olur.
- Çubuk:
  - 8 dp yükseklik, köşe 4 dp, zemin skeleton;
  - yığılmış çubukta parçalar sırasıyla geliyor, bekliyor, gelmiyor olarak, aralıksız dizilir;
  - çubuklar süstür ve anlamsal ağaçtan çıkarılır; sayılar ayrıca metin olarak yazılır (docs/05).
- Gösterge kutucuğu: 8×8 dp, köşe 2 dp; 5 dp sonra metin (12 sp, #282428).
- Büyük sayı: Android serif 22 sp #282428 (aşımda #A32D2D). Yanındaki ikincil metin 13 sp #6B6266'dır ve büyük sayıyla aynı taban çizgisindedir.
- İlk adım düğmesi: P-3.7'deki çerçeveli düğme (SecondaryButton, simgeli, içerik genişliğinde, 48 dp). Metnin 10 dp altındadır.
- Not: P-4.7'deki bilgi notu (InfoNote) simgesiyle.
- Dişli: AccountScaffold actions içinde IconButton (settings_outlined, 24 dp, #282428, dokunma alanı 48 dp, tooltip ve anlamsal etiket "Düğün ayarları"), sağında 4 dp boşluk.
- Simgeler (Material, dış görünümlü):
  - bölüm simgeleri: Sıradaki iş checklist_outlined, Bütçe account_balance_wallet_outlined, Katılım people_outline, Masa düzeni event_seat_outlined;
  - görev tarihi calendar_today_outlined, gecikme error_outline, açık görev radio_button_unchecked, bütün görevler bitti check_circle_outline (26 dp, #3B6D11);
  - bütçe aşımı warning_amber_rounded;
  - ilk adım düğmeleri: Görev ekle add, Hedef belirle track_changes, Davetli ekle person_add_alt_outlined;
  - bölüm hatası: wifi_off (network) veya error_outline (diğerleri); Tekrar dene refresh;
  - notlar: organizatör notu info_outline, arşiv notu archive_outlined.
- Düğme dışındaki simgeler süstür ve anlamsal ağaçtan çıkarılır.
- Animasyon:
  - Başlangıç anı, P-3.7'deki gibi ilk kareler çizildikten sonradır (afterFirstFrames). Aşağıdaki süreler bu andan sayılır.
  - S07'nin tek bir 600 ms'lik giriş denetleyicisi vardır ve sayfa açılışında bir kez oynar.
  - Her öğe 300 ms'de opaklık 0'dan 1'e çıkar ve 8 dp aşağıdan yerine gelir (easeOut).
  - Öğelerin yerleri sabittir: 0 büyük kart veya yer tutucusu, 1 not, 2–5 dört bölüm kartı. Not yoksa bölümlerin yeri kaymaz.
  - k. yerdeki öğe k × 60 ms'de başlar ve k × 60 + 300 ms'de biter; son öğe 600 ms'de biter.
  - Sıralı belirme yükleniyor, veri, boş, hata ve "Yakında" durumları arasındaki geçişlerde tekrar oynamaz.
  - Sonradan eklenen öğe (ör. belge gelince bölüm kartları, arşivlenince not) denetleyicinin o anki değerine göre kendi aralığındaki ilerlemeden devam eder; aralığı geçmişse hemen tam görünür.
  - Çubuk ilk kez göründüğünde 0'dan değerine 400 ms'de easeOut ile dolar. Dolma, çubuğun ilk göründüğü an ile başlangıçtan 250 ms sonrasından hangisi geçse o anda başlar.
  - Yığılmış çubukta parçalar oranlarını koruyarak birlikte dolar.
  - Sonraki değer değişikliklerinde çubuk yeni değere animasyonsuz geçer.
  - Döngü yoktur. MediaQuery.disableAnimationsOf true ise hiçbir animasyon başlamaz ve ilk kare son hâldir.
  - Başlangıçta görünen bütün öğeler ve çubuklar başlangıçtan en geç 650 ms sonra son hâline gelir.
```

<a id="p-57"></a>

### P-5.7 — Kapak ışıkları

```text
- wedding_cover.dart'ta paintCoverScene(canvas, season, [CoverLight light = CoverLight.evening]) docs/ekranlar/P05-kapak.js'teki inner(s, v) işlevini aynı sırayla çizer. Işık adları: morning sabah, evening aksam (P04), night gece.
- Palet, JS'teki pal(s, v) gibi kurulur:
  - evening P04 paletidir;
  - morning ve night, V tablosundaki alanları (sky, sun, sc, glow, far, mid, near, w; gecede ayrıca f0 ve f1) P04 paletinin üzerine yazar;
  - sun dizisi (x, y, yarıçap) sırasıyla Offset ve sunRadius olur.
- Sabahta yalnız palet değişir.
- Gecede eklenenler, P05-kapak.js ile aynı sayılarla:
  - 1. adımdan (gökyüzü ve ışıltı) sonra 55 yıldız çizilir:
    - üreteç CoverRandom((si + 1) × 211 + 5);
    - her yıldız için sırayla cx = f1(r × 600), cy = f1(r × 190), yarıçap f1(0,6 + r × 1,3);
    - beyaz, opaklık (0,45 + r × 0,5) iki basamağa yuvarlanır;
  - 2. adımda bulut grubunun opaklığı 0,14'tür (diğer ışıklarda P04'teki 0,55 ve 0,45);
  - 3. adımdan (güneş) sonra ayın üstüne iki leke çizilir: (sx − 5, sy − 4) yarıçap 4 ve (sx + 6, sy + 5) yarıçap 2,6; siyah, opaklık 0,06;
  - 12. adımdaki tepe çiçeklerinin opaklığı 0,45'tir (diğerlerinde 0,85);
  - 13. adımda yaz kuşları çizilmez; diğer mevsimlerin uçuşanları çizilir;
  - 13. adımdan sonra kemerde 13 ışık çizilir:
    - j = 0…12 için açı π × j / 12, merkez (f1(520 − 36 cos açı), f1(286 − 36 sin açı));
    - önce #FFE2A0 renginde, 2,6 yarıçaplı, 1,9 bulanıklıklı daireler;
    - sonra aynı merkezlerde #FFF6DA renginde, 1,3 yarıçaplı, bulanıksız daireler.
- P-4.7'deki SVG çeviri kuralları ve kabul edilen iki çizim farkı geçerlidir.
- evening P04 çizimini birebir verir; P04'ün dört altın görüntüsü değişmez.
- WeddingCover, CoverImage ve BannerCard'a light parametresi eklenir; varsayılanı evening'dir.
- EventHeroCard ve EventCard ışığı item.event.id'den coverLightOf ile kendisi hesaplar ve light parametresi almaz. Böylece S05 ve S21'deki çağrılar değişmez.
- EventPreview zorunlu eventId alır ve ışığı ondan hesaplar:
  - S06 yeni düğünde formun açılışta aldığı kimlik verilir (P-5.5, event_form_screen.dart);
  - S06 ayarlarında düğünün kimliği verilir (event_settings_view.dart).
- P04 testleri light parametresi olmadan derlenir. cover_test'teki shouldRepaint testinin adı ve beklentisi P-5.10'daki gibi değişir.
- shouldRepaint mevsim, pencere veya ışık değişince true döner.
- Işık, kapaklı bütün kartlarda düğünün kimliğinden coverLightOf ile seçilir:
  - S05 büyük ve küçük kartlar;
  - S21 kartları;
  - S06 önizlemeleri (yeni düğünde formun aldığı kimlik, ayarlarda düğünün kimliği);
  - S07 büyük kartı.
- Çift ışığı seçemez ve değiştiremez.
- Kemerli boş liste çizimi (EmptyArch) P04'teki gibi yaz akşamüstü kalır.
```

<a id="p-58"></a>

### P-5.8 — S07 Plan özeti: düzen ve durumlar

```text
- lib/features/plan/presentation/plan_view.dart, plan_view_model.dart ve plan_texts.dart.
- P-5.5'teki S07 sayfası belge gelince bu görünümü verir.
- Başlık çubuğunda "Plan özeti" ve geri düğmesi bulunur.
- Dişli yalnız owner true iken, belge gelmişken ve düğün arşivli değilken görünür; dokununca Paths.eventSettings(id) push ile açılır.
- Sırasıyla:
  - düğün arşivliyse: archive_outlined simgeli not "Bu düğün arşivlendi. Plan yalnız görüntülenebilir." ve 10 dp altında büyük kart;
  - değilse: büyük kart; organizatör görünümünde 10 dp altında info_outline simgeli not "Düğün bilgilerini yalnız çift değiştirebilir.";
  - 10 dp aralıklarla dört bölüm kartı: Sıradaki iş, Bütçe, Katılım, Masa düzeni.
- Büyük kart P-4.7'deki EventHeroCard'dır (S05'teki büyük kart):
  - onTap verilmez; dokunulamaz ve düğme olarak okunmaz;
  - tarih satırı "{uzun tarih} · {şehir}";
  - kalan gün, Bugün ve Geçti kuralı P-4.7'deki gibidir;
  - kapak ışığı coverLightOf(id) ile seçilir;
  - kapak etiketi yalnız owner true iken P-4.8'deki kuralla gösterilir: bekleyen yazma varsa "Sunucuya gönderilmeyi bekliyor", yoksa ve organizatör atanmışsa "Organizatör: {ad}"; organizatör görünümünde etiket yoktur;
  - anlamsal etiketi P-4.8'deki kart etiketi biçimindedir.
- Taslaktaki arşivli kartlarda görülen %75 opaklık uygulanmaz, çünkü ikincil metnin karşıtlığını düşürür. Arşiv durumu not ve dişlinin kalkmasıyla anlaşılır.
- Bugün turkeyToday(nowProvider()) ile hesaplanır. Ekran açıldığında ve uygulama ön plana döndüğünde (P-4.8'deki gibi) yeniden hesaplanır.
- Bölümlerin durumu:
  - Bölüm planLinksProvider haritasında yoksa "Yakında" kartı görünür (P-5.9) ve abonelik kurulmaz.
  - Haritadaysa her bölüm kendi aboneliklerini kurar. Aynı sorgu iki bölümde ayrı dinlenebilir.
  - Bölümlerin kullandığı akışlar:
    - Sıradaki iş: watchTasks;
    - Bütçe: watchBudget ve watchExpenses;
    - Katılım: watchGuests ve watchRsvps;
    - Masa düzeni: watchTables, watchGuests ve watchRsvps.
  - Bölümlerin ana akışları: Sıradaki iş görevler, Bütçe bütçe belgesi ile giderler (ikisinden biri), Katılım davetliler, Masa düzeni masalar.
  - Abonelikler sayfa açılınca kurulur; düğün belgesini beklemez.
- Bir bölüm, kullandığı her akıştan sunucu görüntüsü gelince gösterilir.
  - Ana akıştan önbellekten belge içeren görüntü gelirse bölüm beklemeden gösterilir. Henüz görüntü vermemiş diğer akışlar boş sayılır.
  - Önbellekten gelen boş görüntü bölümü göstermez (P-4.8'deki kural).
  - Gösterilen bölüm sonraki görüntülerle canlı güncellenir.
- Bölüm gösterilene kadar yer tutucusu görünür:
  - yükseklikler: Sıradaki iş 92 dp, Bütçe 84 dp, Katılım 84 dp, Masa düzeni 56 dp;
  - köşe 16 dp, düz #F1EBE9, parıltı yok;
  - anlamsal etiketi "{Bölüm} yükleniyor" (ör. "Bütçe yükleniyor").
- Belge gelmeden görünen büyük kart yer tutucusunun anlamsal etiketi "Plan yükleniyor"dur.
- Sayfa açıldıktan 10 saniye sonra bölüm hâlâ gösterilemiyorsa bölüm hatası (network) görünür. Sonradan gelen görüntü bu kurala göre hatanın yerini alır.
- Akış hatası yalnız o akışı kullanan bölümü etkiler. Diğer bölümler çalışmayı sürdürür.
- Bölüm hatası kartın içinde görünür:
  - başlık satırı (ok simgesi yok);
  - 6 dp altında simge (16 dp) ve metin (13 sp, #6B6266):
    - network "{Bölüm} yüklenemedi. Bağlantını kontrol edip tekrar dene.";
    - permissionDenied "{Bölüm} yüklenemedi. Bu bölümü görme yetkin yok.";
    - unknown "{Bölüm} yüklenemedi. Bir sorun oluştu.";
  - {Bölüm} adları: Görevler, Bütçe, Katılım, Masa düzeni;
  - 10 dp altında refresh simgeli "Tekrar dene" çerçeveli düğmesi. Düğme o bölümün aboneliklerini ve 10 saniyelik süresini yeniden başlatır; bölüm yer tutucuya döner.
  - Hata kartı dokunulamaz. Hata metni ve "Tekrar dene" düğmesi anlamsal ağaçta ayrı okunur.
- Düğün belgesi network veya unknown hatası verirse sayfa P-4.6'daki hata görünümünü gösterir ve bölüm abonelikleri kapanır. Sayfanın "Tekrar dene" düğmesi belge ve bölüm aboneliklerini 10 saniyelik süreleriyle birlikte yeniden başlatır.
- Düğün belgesi permission-denied verirse veya sunucudan "belge yok" gelirse sayfa P-4.6'daki gibi kapanır; bölüm abonelikleri kapanır ve verileri bırakılır.
- Bekleyen yazma:
  - bölümün kullandığı akışlardan birinde bekleyen yazmalı belge varsa kart içeriğinin 8 dp altında P-3.11'deki bekleme etiketi ("Sunucuya gönderilmeyi bekliyor") görünür;
  - bekleyen belgenin toplamlara katılıp katılmayacağı P-5.3'tedir.
- Mesajlar ekranın içindedir; SnackBar kullanılmaz.
```

<a id="p-59"></a>

### P-5.9 — S07 bölüm kartları

```text
- "Yakında" kartları (bölüm haritada yoksa). Başlık satırında "Yakında" etiketi bulunur, altında 4 dp boşlukla metin (13 sp, #6B6266):
  - Sıradaki iş: "Görev listesi yakında eklenecek.";
  - Bütçe: "Bütçe takibi yakında eklenecek.";
  - Katılım: "Davetli listesi yakında eklenecek.";
  - Masa düzeni: metin yok, yalnız başlık satırı.
- Bölüm haritadaysa kartın tamamı dokunulabilir ve PlanOpener(context, eventId) çağrılır. İlk adım düğmesi de aynı açıcıyı çağırır.
- Arşivli düğünde kartlar dokunulabilir kalır, çünkü ekranlar görüntülemek için açılır; ilk adım düğmeleri gösterilmez.
- İlk adım düğmeleri çiftte ve organizatörde görünür; ikisi de planlama verisini yönetir (docs/06).
- Sıradaki iş (tasksOf):
  - empty: "Henüz görev yok. İlk görevini ekleyerek başla." ve "Görev ekle" düğmesi; arşivli düğünde yalnız "Henüz görev yok.".
  - allDone: check_circle_outline, 10 dp sonra iki satır:
    - "Bütün görevler tamamlandı." (14 sp orta kalınlık);
    - "{total} görevin hepsi bitti." (12 sp, #6B6266); total 1 ise "1 görev bitti.".
  - Açık görev varsa kart vurgulu olur (P-5.6):
    - next'in başlığı 15 sp orta kalınlık, #282428, en çok 2 satır, taşan "…";
    - tarihi varsa 2 dp altında 14 dp simge ve 4 dp sonra dueText: gecikmişse error_outline ile 12 sp orta kalınlık #A32D2D, değilse calendar_today_outlined ile 12 sp dueText rengi;
    - tarihi yoksa tarih satırı yoktur;
    - following'deki her görev bir satırdır: üstünde 1 dp #F0E8EA çizgi, 6 dp üst boşluk; radio_button_unchecked (16 dp, softIcon), 8 dp sonra başlık (13 sp, tek satır, taşan "…"), sağda shortDate (13 sp, #6B6266; gecikmişse #A32D2D; tarihsizse boş);
    - açık görev dairesi süstür. S07'de görev tamamlanmaz, sıralanmaz veya düzenlenmez.
  - Kartın anlamsal etiketi: "Sıradaki iş, {başlık}, {dueText}" veya ilgili durum metni.
- Bütçe (budgetSummaryOf):
  - noTarget: "Bütçe hedefi belirlenmedi." ve "Hedef belirle" düğmesi.
  - Hedef yok ve spent > 0:
    - büyük sayı formatMoney(spent), yanında "harcandı";
    - 4 dp altında "Hedef belirlenmediği için oran gösterilmez." (13 sp, #6B6266);
    - çubuk ve yüzde yoktur; düğme yoktur.
  - Hedef var ve spent ≤ target:
    - büyük sayı formatMoney(spent), yanında "/ {formatMoney(target)}";
    - 8 dp altında çubuk (#652E42, oran spent / target);
    - 5 dp altında satırın solunda "%{percent} harcandı" (12 sp, #282428), sağında "{formatMoney(remaining)} kaldı" (12 sp, #6B6266).
  - Hedef var ve spent > target:
    - büyük sayı #A32D2D;
    - çubuk tam dolu, #A32D2D;
    - satırın solunda warning_amber_rounded (14 dp) ve "Bütçe {formatMoney(over)} aşıldı", sağında "%{percent}"; ikisi de 12 sp #A32D2D.
  - Anlamsal etiket sayıları metin olarak okur, ör. "Bütçe, 186.000 ₺ harcandı, hedef 300.000 ₺, yüzde 62, 114.000 ₺ kaldı".
- Katılım (attendanceOf):
  - total = 0: "Henüz davetli yok." ve "Davetli ekle" düğmesi.
  - Değilse:
    - büyük sayı total, yanında "davetli";
    - 8 dp altında yığılmış çubuk (parça genişlikleri sayılarla orantılı);
    - 7 dp altında göstergeler, satır kaydırmalı, aralar 12 dp yatay ve 4 dp dikey: "{attending} geliyor", "{pending} bekliyor", "{declined} gelmiyor";
    - sayısı 0 olan gösterge ve çubuk parçası gösterilmez.
  - Renkler yazıyla birlikte verilir; anlam yalnız renge bağlı değildir.
  - Anlamsal etiket örneği: "Katılım, 120 davetli, 64 geliyor, 44 bekliyor, 12 gelmiyor"; sayısı 0 olan durum söylenmez.
- Masa düzeni (seatingOf):
  - Tek satırlı kart: başlık ve altında alt metin (12 sp, #6B6266); sağda ok simgesi. İlk adım düğmesi yoktur.
  - Alt metin:
    - tableCount = 0 → "Henüz masa yok";
    - attending = 0 → "Henüz gelecek kişi yok";
    - seated = 0 → "{attending} kişiden henüz kimse masaya yerleşmedi";
    - seated = attending → "{attending} kişinin hepsi masaya yerleşti";
    - diğerleri → "{attending} kişiden {possessive(seated)} masaya yerleşti" (ör. "64 kişiden 40'ı masaya yerleşti").
  - Anlamsal etiket: "Masa düzeni, {alt metin}".
- Sayılar binlik ayraçsız yazılır; yalnız tutarlar formatMoney ile yazılır.
```

<a id="p-510"></a>

### P-5.10 — Testler

```text
- Firebase'e bağlanmayan Dart testleri yaz. Test adlarına AC kodunu yaz.
- Sahte depolar test/plan/fakes.dart içinde bulunur: BudgetRepository, GuestRepository, TableRepository ve TaskRepository.
  - Sunucu, önbellek, bekleyen yazma, hata ve geciken yanıt üretebilirler.
  - Aynı akışın birden çok abonesini destekler: her anahtar için açık abonelerin listesi tutulur, emit ve fail bütün açık abonelere gider. Katılım ve Masa düzeni aynı davetli ve yanıt akışlarını ayrı dinler.
  - Her akış için dinleme ve iptal sayısını kaydederler.
- test/events/fakes.dart'taki FakeEventRepository aynı kurala getirilir:
  - aynı anahtarın açık aboneleri liste olarak tutulur; emitOwned, emitAssigned, emitDoc ve fail yöntemleri bütün açık abonelere gider;
  - yeni abone P04'teki gibi docs ve listelerdeki başlangıç değerini alır;
  - watched listesi P04'teki gibi her dinlemeyi kaydeder; ek olarak iptaller sayılır;
  - tek aboneli P04 testlerinin davranışı değişmez.
  - Gerekçe: ayarlar sayfası S07'nin üstünde açıldığında aynı düğün belgesi iki sayfada dinlenir; arşivden sonra S07'nin güncellenmesi ancak böyle sınanır.
- Bölüm haritası testlerde planLinksProvider ikamesiyle verilir; çağrılan açıcı ve eventId kaydedilir.
- test/account/fakes.dart'taki pumpApp'e budgets, guests, tables, tasks ve links parametreleri eklenir.
  - Verilmezse sunucudan gelmiş boş veriler veren sahte depolar ve boş harita kullanılır.
  - Diğer davranışı değişmez.
- test/plan/plan_rules_test.dart:
  - formatMoney örnekleri, 0 ve kuruşlu tutar;
  - budgetSummaryOf: hedef yok, hedef yok ve gider var, %62, %99,8'in %99 olması, tam hedef, %108 aşım, bekleyen giderin toplama girmemesi, bekleyen hedefin gösterilmesi;
  - attendanceOf: yanıtsız davetlinin bekliyor sayılması, davetlisi olmayan yanıt, bekleyen davetli ve bekleyen yanıt;
  - seatingOf: masasız, gelecek kişi yok, kimse yerleşmemiş, hepsi yerleşmiş, kısmen yerleşmiş; tableId'si dolu ama gelmiyor durumundaki davetlinin sayılmaması;
  - tasksOf: tarih sırası, en eski gecikenin başa çıkması, tarihsizlerin sona kalması, eşitlikte başlık ve kimlik, empty, allDone, bekleyen görevin sayıya katılması;
  - shortDate'in 182 ve 183 gün sınırı;
  - dueText'in −2, 0, 1, 2, 13, 14, 16, 59, 60 gün sınırları;
  - bekleyen düzenleme: düzenlenen giderin toplamdan düşmesi, yanıtı değişen davetlinin bekliyor sayılması;
  - dueText'in 364 ve 365 gün sınırı;
  - possessive: 0–10, 20, 26, 30, 40, 50, 60, 70, 80, 90, 100, 140, 200, 1000, 2000, 1000000;
  - coverLightOf: P-5.3'teki dört örnek; aynı kimlikte hep aynı sonuç; 300 farklı kimlikte üç ışığın üçü de çıkar.
- test/plan/data_failure_test.dart: dataFailureOf için her kod ve bilinmeyen kod.
- test/plan/plan_screen_test.dart:
  - çiftte dişli, organizatörde dişli yok ve organizatör notu, arşivli düğünde arşiv notu ve dişli yok;
  - büyük karttaki etiket kuralları, Bugün ve Geçti;
  - S07 açıkken düğün arşivlenince notun gelmesi ve dişlinin kalkması;
  - boş haritada dört "Yakında" kartı, metinleri, dokunulamamaları ve hiçbir akışın dinlenmemesi;
  - her bölümde yer tutucu, sunucu görüntüsüyle gösterilme, önbellekten boş görüntünün yer tutucuyu değiştirmemesi, önbellekten dolu ana akışla hemen gösterilme;
  - 10 saniyede bölüm hatası ve sonradan gelen görüntünün hatanın yerini alması;
  - üç hata metni; Tekrar dene'nin yalnız o bölümün aboneliğini yeniden başlatması; bir bölümün hatasında diğerlerinin gösterilmesi;
  - bekleme etiketi;
  - P-5.9'daki her kart durumu ve metni; ilk adım düğmeleri ve arşivde gizlenmeleri;
  - karta ve ilk adım düğmesine dokununca açıcının eventId ile çağrılması;
  - dişlinin ayarları açması; ayarlardan arşivleyince S07'ye dönülmesi ve S07'nin arşiv notunu göstermesi;
  - ayarlar yolunda ilk belge arşivliyse S07'ye dönülmesi: ayarlar S07'den açıldıysa pop, S05'ten doğrudan açıldıysa yığının [/dugunler, /dugunler/d1] olması;
  - düğün belgesinde permission-denied gelince sayfanın kapanması ve bölüm aboneliklerinin iptal edilmesi;
  - düğün belgesinde network hatasında bölüm aboneliklerinin iptal edilmesi; sayfanın Tekrar dene'sinin belge ve bölüm aboneliklerini yeniden kurması;
  - uygulama ön plana dönünce bugünün yeniden hesaplanması (kalan gün ve görev tarih metni);
  - bölüm yer tutucularının ve hata kartının anlamsal etiketleri;
  - SnackBar bulunmaması.
- test/events/cover_test.dart'a eklenir:
  - dört mevsim, üç ışık ve dört pencerede hatasız çizim;
  - sabah ve gece için tam pencere altın görüntüleri: test/goldens/cover_{spring,summer,autumn,winter}_{morning,night}.png (600×400, 8 dosya);
  - ilk üretimde görüntüler taslaktaki kapaklarla gözle karşılaştırılır ve farklar çalışma kaydına yazılır;
  - P04'ün dört altın görüntüsü değişmez;
  - S05, S21, S06 ve S07 kartlarının ışığı coverLightOf(id) ile seçer;
  - "AC-4.7 shouldRepaint yalnız mevsim veya pencere değişince" testinin adı "AC-5.7 shouldRepaint yalnız mevsim, pencere veya ışık değişince" olur ve ışık değişikliği beklentisi eklenir.
- test/plan/layout_test.dart:
  - S07 durumları 360×800 ve 412×915 boyutunda, 1,0 ve 1,3 metin ölçeğinde taşmadan açılır:
    - "Yakında";
    - dolu bütün bölümler;
    - boş bölümler;
    - aşım;
    - geciken görev;
    - bütün görevler bitti;
    - bölüm hatası;
    - yükleniyor;
    - organizatör;
    - arşivli;
  - kartlar, düğmeler ve dişli en az 48 dp;
  - dişlinin ve dokunulabilir kartların anlamsal etiketi vardır;
  - çubuklar, süs simgeleri ve kapak anlamsal ağaçta yoktur;
  - ölçü ve renk beklentileri (AC-5.6):
    - plan kartının köşesi 16 dp, çizgisi 1 dp #ECE3E6, iç boşluğu 12 dp;
    - yer tutucular 92, 84, 84 ve 56 dp;
    - çubuk 8 dp; parça renkleri #652E42, #A32D2D, #3B6D11, #D9CFD2 ve #C98A8A;
    - sıradaki iş şeridi #B88B4C ve çizgisi #E6D3B3; gecikmede şerit #A32D2D ve çizgi #EBC9C9;
    - "Yakında" etiketinin zemini #EFEAEC, metni 12 sp #6B6266.
- test/plan/motion_test.dart:
  - S07 650 ms içinde son hâline gelir;
  - öğeler 60 ms arayla başlar;
  - yükleniyordan veriye geçişte sıralı belirme tekrar başlamaz;
  - açılıştan sonra gelen çubuk 400 ms'de dolar;
  - değer değişikliği animasyonsuzdur;
  - disableAnimations true iken ilk karede içerik tam opaktır ve çubuklar son değerindedir.
- test/events/router_test.dart'a eklenir (var olan testleri değişmez, çünkü kart yine EventScreen'i açar):
  - çift için /dugunler/abc/ayarlar izinli;
  - /dugunler/abc/ayarlar/x ve /dugunler//ayarlar → /dugunler;
  - organizatör için /organizator/abc/ayarlar → /organizator;
  - S05 → S07 → ayarlar yığını ve geri tuşuyla sırayla dönüş;
  - ayarlar açıkken rol değişince yalnız yeni başlangıç sayfasının kalması.
- P04 testlerinde yalnız şu değişiklikler yapılır; başka P04 testi değişmez:
  - test/events/fakes.dart: yukarıdaki çok aboneli akış.
  - test/events/event_screen_test.dart:
    - openEventPage'e settings parametresi eklenir. true ise kart yerine Paths.eventSettings('d1') yönlendiriciyle push edilir; belge gelmeden ayarlar sayfası açılır.
    - "AC-4.6 belge gelene kadar yer tutucu ve başlık": S07'yi bekler (başlık "Plan özeti", yer tutucu 200 dp). Aynı dosyaya ayarlar yolu için yeni test eklenir: "Düğün ayarları" ve 160 dp.
    - "AC-4.6 organizatörde yer tutucu başlığı Düğün bilgileri": adı ve beklentisi "Plan özeti" olur.
    - "AC-4.6 ilk belgeye göre görünüm; animasyon tekrar başlamaz": openEventPage(settings: true) ile açılır; beklentileri değişmez.
    - "AC-4.6 arşivli düğün çifte bilgiler görünümüyle açılır": "AC-5.5 ayarlar yolunda ilk belge arşivliyse S07 açılır" olur.
    - "AC-4.6 organizatör her zaman bilgiler görünümünü görür": "AC-5.5 organizatör S07'yi dişlisiz görür" olur.
    - "AC-4.6 önbellekten gelen belge süre kuralı olmadan görünür": beklenen görünüm plan görünümü olur.
    - "AC-4.6 {failure.name} hatasında hata görünümü ve Tekrar dene" (network ve unknown için iki test): son beklenti plan görünümü olur.
    - "belge gelmeden 10 saniye", "sunucudan belge yok" ve "permission-denied ile organizatör S21e döner" testleri değişmez.
  - test/events/event_settings_test.dart:
    - openSettings, karta dokunduktan sonra S07'deki dişliye dokunarak ayarları açar; ayarlarla ilgili beklentiler değişmez.
    - "Arşivle çağrılır ve sayfa S05e döner": adı "… S07'ye döner" olur. Archive'dan sonra test arşivli belgeyi yayar; S07'nin ve arşiv notunun görünmesi beklenir.
    - "onay 10 saniyede gelmezse de sayfa kapanır": EventScreen yerine ayarlar görünümünün kalkması ve S07'nin görünmesi beklenir.
  - test/events/organizer_panel_test.dart: "karta dokununca bilgiler görünümü açılır" testinin adı "karta dokununca plan özeti açılır" olur; plan görünümü ve dişlinin yokluğu beklenir.
  - test/events/layout_test.dart:
    - "S06 ayarları organizatörsüz", "S06 ayarları organizatörlü" ve "Arşiv iletişim kutusu" ayarları kartın ardından dişliye dokunarak açar;
    - "Düğün bilgileri" görünümü listeden çıkarılır; S07'nin organizatör görünümü test/plan/layout_test'te sınanır.
  - test/events/cover_test.dart: yukarıdaki shouldRepaint testi.
  - test/events/event_info_test.dart görünümle birlikte kaldırılır. Beklentileri (organizatörün düzenleme düğmesi görmemesi, arşiv notu) plan_screen_test'te S07 için sınanır.
  - events_screen_test, event_form_test, router_test, motion_test ve event_rules_test'teki P04 testleri değişmez.
  - Değişen her test çalışma kaydında dosya ve test adıyla listelenir.
- Kural testleri (firebase/tests/, demo-dugunplan emülatörü):
  - plan.test.mjs; her koleksiyon için:
    - sahibin get ve eventId koşullu list okuması;
    - atanmış organizatörün get ve eventId koşullu list okuması;
    - arşivli düğünde okuma;
    - başka çiftin, atanmamış organizatörün, rolü couple'a dönmüş organizatörün, etkin olmayan, doğrulanmamış ve oturumsuz kullanıcının, tedarikçinin ve yöneticinin reddi;
    - koşulsuz list ve başka düğünün kimliğiyle list reddi;
    - olmayan düğüne bağlı belgenin reddi; olmayan düğün kimliğiyle list reddi;
    - sahip ve organizatör için create, update ve delete reddi;
    - budgets'ta list reddi;
    - budgets'ta belge yokken sahibin ve atanmış organizatörün get okumasının kabulü ("belge yok" sonucu), başkasının reddi.
  - closed.test.mjs: kapalı liste vendors, venues, vendor_services, quotes, bookings, payments ve reviews olur; dosya başındaki açıklama ve test adı "7 koleksiyon" olur. Altı planlama koleksiyonunda yazmanın kapalı olduğu plan.test.mjs'tedir.
  - users, events ve organizer_codes testleri değişmez.
- P01'in 18 testi, altın görüntüleri ve test/offline_test.dart değişmeden geçer. P02 ve P03 testleri, yalnız pumpApp'e eklenen isteğe bağlı parametrelerle, değişmeden geçer.
```

<a id="p-511"></a>

### P-5.11 — Doğrulama ve kayıt

```text
- dart format lib test, flutter analyze ve flutter test çalıştır. Proje yolu Türkçe karakter içerdiği için gerekirse Türkçe karakter içermeyen geçici kopyada çalıştır.
- firebase klasöründe npm ci ve npm test çalıştır; analiz firebase/node_modules varken de temiz olmalı.
- google-services.json ve proje anahtarıyla flutter build apk --debug --dart-define=DUGUNPLAN_EMULATOR=true derle, apksigner ile imzayı denetle.
- Kullanıcı izin verirse telefona kur ve emülatörlere bağla (P-4.13).
  - Telefonda önceki kurulum canlı projeye bağlıysa, kurmadan önce kullanıcının onayıyla uygulama verisi temizlenir (pm clear). Aynı proje kimliği yüzünden önbellek karışabilir.
- Emülatörde P-4.13'teki iki test hesabı kullanılır. Şu senaryoları dene:
- 1. Çift: S05 → karta dokun → S07: büyük kart, dört "Yakında" kartı, dişli; kartlar bir kez sırayla belirir.
- 2. Yakında kartlarına dokunmak bir şey açmaz.
- 3. Dişli → Düğün ayarları; geri → S07; geri → S05.
- 4. Ayarlarda başlığı değiştir → geri dönünce S07'deki büyük kart yeni başlığı gösterir.
- 5. Organizatör: S21 → karta dokun → S07: dişli yok, "Düğün bilgilerini yalnız çift değiştirebilir." notu var.
- 6. Çift arşivler → S07'ye döner, arşiv notu görünür, dişli kalkar; S05'te "Arşivlenen düğünler (1)".
- 7. Çift farklı günlerle birkaç düğün oluşturur → S05'te kapakların ışıkları kayda yazılır. Aynı düğünün ışığı S06 önizlemesinde, S05'te, S21'de ve S07'de aynıdır.
- 8. Kullanıcı "Animasyonları kaldır" ayarını açarsa S07 hareketsiz açılır. Ayarı kullanıcı açar ve kapatır; istemezse "yapılmadı" yazılır.
- Bölümlerin dolu hâli bu aşamada telefonda görülemez, çünkü bölümler "Yakında"dır. Dolu, boş, hata ve bekleme hâlleri otomatik testlerle doğrulanır; kayıtta böyle yazılır.
- S07 (çift), S07 (organizatör) ve farklı ışıklı kartlarla S05 ekran görüntülerini docs/ekranlar/P05-S07.png, P05-S07-organizator.png ve P05-S05.png adıyla, durum çubuğu kırpılmış olarak kaydet. Görüntülerde gerçek kişisel bilgi bulunmaz.
- Görüntüleri onaylanan taslakla karşılaştır; her farkı nedeniyle listele.
- Komutları (proje kimliği yer tutucuyla), sonuçları, değişen P04 testlerini ve yapılmayan kontrolleri çalışma kaydına, durumu rehbere yaz.
```

<a id="p-512"></a>

### P-5.12 — Canlı kurallar (onaya bağlı)

```text
- Bu adım canlı dağıtımdır ve kullanıcının açık onayı olmadan yapılmaz.
- P05'te S07 bu altı koleksiyonu okumaz, çünkü bölümler "Yakında"dır. Bu yüzden kurallar yüklenmese de uygulama canlıda çalışır.
- Onay yoksa çalışma kaydına "yapılmadı" yazılır.
- Onay verilirse yalnız Firestore kuralları npx firebase deploy --only firestore:rules --project <proje-kimliği> ile yüklenir; indeks, başka hizmet veya veri yüklenmez.
- Emülatör bayrağı olmadan derlenen APK'ya geçilecekse, kurmadan önce kullanıcının onayıyla uygulama verisi temizlenir.
- Kullanıcı kendi hesabıyla S07'yi açar. Asistan canlı veritabanına yazmaz; kullanıcının şifresini girmez veya görmez.
- Sonuç ve yüklenen kural dosyasının Git kaydı çalışma kaydına yazılır. Asistanın görmediği adımlar kullanıcının bildirdiği olarak yazılır.
```

<a id="p-513"></a>

### P-5.13 — Düzeltme: yığılmış çubuğun parçaları

P07'nin telefon denemesinde görüldü: S07'deki Katılım kartında davetli varken yığılmış çubuk boş görünür, sayılar ve renk açıklamaları doğrudur. P-5.6'daki çubuk kuralı (8 dp yükseklik, parçalar sırasıyla ve aralıksız) değişmez; yalnız parçaların çizimi düzeltilir. P05'teki denemede davetli olmadığı için görülmemişti.

```text
- StackedBar'daki her parça çubuğun 8 dp yüksekliğini doldurur (Row'da CrossAxisAlignment.stretch); genişlikler sayılarla orantılıdır, aralık yoktur, sayısı 0 olan parça gösterilmez.
- Büyüme hareketi, renkler, köşe, zemin ve anlamsal kurallar P-5.6'daki gibidir.
- test/plan/layout_test.dart: S07 dolu görünümde yığılmış çubuğun her parçası 8 dp yüksektir ve parça genişlikleri sayılarla orantılıdır (ör. 3 geliyor, 1 bekliyor, 1 gelmiyor için 3:1:1); parçaların toplam genişliği çubuğun genişliğine eşittir.
- Kayıtta telefonda S07'nin Katılım kartı yeniden görülür ve görüntüsü kullanıcıya gönderilir.
```

## Teknik gereksinimler ve iş kuralları

- **Okuma:**
  - S07 düğünün sahibine ve atanmış organizatörüne açıktır.
  - Planlama verisini yalnız bu iki kişi okur; arşivli düğünün planı da okunur.
  - P05'te bu koleksiyonlara hiçbir yazma izni verilmez.
- **Bekleyen yazma ve hesaplar:**
  - Sunucu onayı gelmeyen gider, davetli, yanıt ve masa toplamlara ve sayılara katılmaz; bölümde bekleme etiketi görünür.
  - Boş bütçe hedefinde oran hesaplanmaz.
  - Yanıtı olmayan davetli bekliyor sayılır.
- **Önbellek ve bölümler:**
  - Önbellekten gelen boş görüntü "veri yok" sayılmaz.
  - Her bölüm bağımsız yüklenir, hata verir ve yeniden denenir.
  - Haritada olmayan bölüm veri okumaz.
- **Katmanlar:** Firebase türleri presentation ve domain katmanına girmez. Günlüğe uid, düğün kimliği, ad veya e-posta yazılmaz.
- **Kapak ve animasyon:**
  - Kapaklar kodla çizilir; internet veya dosya kullanmaz.
  - Işık düğün kimliğinden belirlenir.
  - Animasyonlar döngü yapmaz ve animasyon azaltma tercihinde oynamaz.
- Firebase proje kimliği belgelere ve kayda yazılmaz. Testlerde gerçek Firebase'e bağlanılmaz. Canlı projeye yalnız P-5.12 ile, onayla dokunulur.

## Kabul Kriterleri

- **AC-5.1** (P-5.1 · Kodu ve paket dosyalarını incele): Paket eklenmemiş. Synced türleri ve dört okuma deposu tanımlı. Domain katmanında Firebase yok.
- **AC-5.2** (P-5.2 · npm test): Altı koleksiyonda sahip ve atanmış organizatör okur, diğer herkes reddedilir. Koşulsuz ve başka düğünle liste reddedilir. Bütün yazmalar kapalı. 7 koleksiyon kapalı. P02–P04 kural testleri değişmeden geçer.
- **AC-5.3** (P-5.3 · plan_rules_test'i çalıştır): Tutar biçimi, bütçe, katılım, masa ve görev özetleri, tarih metinleri, iyelik eki ve ışık seçimi beklenen sonucu verir. Bekleyen yazma toplamlara girmez.
- **AC-5.4** (P-5.4 · data_failure_test, source_rules_test ve plan_screen_test'i çalıştır, depo kodunu incele): Hata kodları doğru çevrilir. Sorgular eventId koşulludur ve orderBy içermez. Dört sağlayıcı session.dart'tadır. Haritada olmayan bölüm akış dinlemez.
- **AC-5.5** (P-5.5 · router_test, event_screen_test ve plan_screen_test'i çalıştır): Kart S07'yi açar. Dişli yalnız çiftte ve arşivsiz düğünde ayarları açar. Ayarlar yolu yalnız çifte izinlidir. Arşivden sonra S07'ye dönülür. Belge kapanma kuralları S07'de de geçerlidir. Düğün bilgileri görünümü kaldırılmıştır.
- **AC-5.6** (P-5.6 · layout_test ve motion_test'i çalıştır): Ölçüler ve renkler promptlardaki gibidir. Bütün öğeler 650 ms içinde son hâline gelir. Geçişlerde animasyon tekrar başlamaz. Animasyon azaltmada ilk kare son hâldir. Süs öğeleri anlamsal ağaçta yoktur.
- **AC-5.7** (P-5.7 · cover_test'i çalıştır, P-5.11 karşılaştırmasını incele): Sekiz yeni altın görüntü eşleşir. P04'ün dört altın görüntüsü değişmemiştir. Bütün kapaklı kartlar ışığı kimlikten seçer. Taslakla P04'te kabul edilen çizim farkları dışında fark yoktur.
- **AC-5.8** (P-5.8 · plan_screen_test'i çalıştır): Notlar, dişli, yer tutucular, önbellek kuralları, 10 saniyelik bölüm hatası, bölüm bazında Tekrar dene ve bekleme etiketi doğru çalışır. Bir bölümün hatası diğerlerini durdurmaz.
- **AC-5.9** (P-5.9 · plan_screen_test'i çalıştır): "Yakında" ve bütün kart durumlarının metinleri doğrudur. İlk adım düğmeleri arşivde gizlidir. Karta ve düğmeye dokununca açıcı eventId ile çağrılır.
- **AC-5.10** (P-5.10 · flutter test ve npm test): Bütün testler geçer. P01 testleri, altın görüntüleri ve offline_test değişmemiştir. P04 testlerinde yalnız P-5.10'da adıyla sayılan değişiklikler vardır ve kayıtta tek tek listelenmiştir.
- **AC-5.11** (P-5.11 · Kaydı ve ekran görüntülerini incele): Analiz temiz. APK imzası projedeki anahtarla aynı. Sekiz senaryonun sonucu ayrı yazılmış. Taslakla farklar listelenmiş, yapılmayanlar belirtilmiş. Kayıtta proje kimliği yok.
- **AC-5.12** (P-5.12 · Kaydı incele): Onay varsa yalnız Firestore kuralları yüklenmiş ve kullanıcı denemesi yazılmış; onay yoksa "yapılmadı" yazılmış.
- **AC-5.13** (P-5.13 · layout_test'i çalıştır): Yığılmış çubuğun her parçası 8 dp yüksektir; genişlikleri sayılarla orantılıdır ve toplamları çubuğun genişliğine eşittir. Telefonda S07'nin Katılım kartında renkli parçalar görünür.

## Kapsam Dışı

- Bütçe, gider, davetli, yanıt, masa ve görev yazma işlemleri ve yazma kuralları (P06–P09).
- S08–S13 ekranları ve formları; bölüm haritasının doldurulması (her modül kendi satırını ekler).
- S07'den görev tamamlama, düzenleme veya sıralama.
- Sonraki modüllerin boş ekran çizimleri (P06–P09) ve P08'in görsel masa planı.
- Organizatörle iletişim bağlantısı (P10 Keşfet için not).
- Sunucuda tutulan toplam sayaçlar, Cloud Functions, bildirimler.
- Çiftin kapak ışığını seçmesi; kapak fotoğrafı, Firebase Storage veya internetten görsel.
- Açık sayfada gece yarısı gün değişiminin kendiliğinden yansıması (P-4.8'deki gibi).
- Android uygulama bağlantıları (deep link), karanlık tema, iOS ve web.

## Çıktılar

Planlanan yollar: `lib/core/model/synced.dart`, `lib/core/model/money.dart`, `lib/core/theme.dart`, `lib/app/router.dart`, `lib/app/session.dart`, `lib/features/budget/domain/budget_repository.dart`, `lib/features/budget/data/`, `lib/features/guests/domain/guest_repository.dart`, `lib/features/guests/data/`, `lib/features/seating/domain/table_repository.dart`, `lib/features/seating/data/`, `lib/features/tasks/domain/task_repository.dart`, `lib/features/tasks/data/`, `lib/features/plan/`, `lib/features/events/domain/event_rules.dart`, `lib/features/events/presentation/event_screen.dart`, `lib/features/events/presentation/event_view_model.dart`, `lib/features/events/presentation/event_form_screen.dart`, `lib/features/events/presentation/event_settings_view.dart`, `lib/features/events/presentation/event_texts.dart`, `lib/features/events/presentation/event_info_view.dart` (kaldırılır), `lib/features/events/presentation/widgets/`, `firebase/firestore.rules`, `firebase/tests/plan.test.mjs`, `firebase/tests/closed.test.mjs`, `test/account/fakes.dart`, `test/plan/`, `test/events/` (P-5.10'da sayılanlar, fakes.dart dahil), `test/goldens/cover_*_morning.png`, `test/goldens/cover_*_night.png`, `docs/ekranlar/P05-S07.png`, `docs/ekranlar/P05-S07-organizator.png`, `docs/ekranlar/P05-S05.png`.

Planla birlikte kaydedilenler: `docs/ekranlar/P05-taslak.png`, `docs/ekranlar/P05-taslak.html`, `docs/ekranlar/P05-kapak.js`.

Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.
