# P03 — Hesap: giriş, kayıt, doğrulama ve profil

**Amaç:** E-posta ve şifreyle hesap açmayı, e-posta doğrulamayı, oturum açmayı ve profili yönetmeyi ekle. [S01–S04](../docs/02-functional-requirements.md) ekranlarını, oturum durumuna göre yönlendirmeyi ve etkin olmayan hesap durumunu yap. Bu aşamadan sonra korumalı sayfaya yalnız doğrulanmış ve etkin hesap girer.

**Bağlam:**

- P02 tamamlandı: Firebase başlatması, 15 model, users güvenlik kuralları ve 53 kural testi hazır. Önce [çalışma kurallarını](../AGENTS.md), [ekran akışlarını](../docs/02-functional-requirements.md), [mimariyi](../docs/03-technical-architecture.md), [arayüz kurallarını](../docs/05-ui-ux-guidelines.md) ve [yetki belgesini](../docs/06-authentication-authorization.md) oku. P02'deki [AppUser](02-firebase-veri.md#p-26) modeli ve [users kuralları](02-firebase-veri.md#p-210) değişmeden kullanılır.
- Ekranların görünümü kod yazılmadan önce taslakla belirlendi ve kullanıcı tarafından onaylandı: [P03 ekran taslağı](../docs/ekranlar/P03-taslak.png) (animasyonlu hâli [P03-taslak.html](../docs/ekranlar/P03-taslak.html), tarayıcıda açılır). Taslak ile bu promptlar çelişirse promptlardaki metin ve ölçüler geçerlidir. Taslaktaki çizim temsilidir; uygulamada P01'in kıyı çizimi kullanılır. Taslaktaki simgeler internetten yüklenir; uygulama yalnız Flutter'ın yerleşik Material simgelerini kullanır.
- Plan, koddan önce konuşmayı görmeyen bağımsız bir ajana yalnız belgeler, taslak ve mevcut kodla incelettirildi; bulunan belirsizlikler kayıttan önce bu metne işlendi (ayrıntı çalışma kaydında).
- Firebase konsolunda e-posta/şifre girişi P02'de açıldı. Bu aşamada konsolda yeni ayar gerekmez. Otomatik testler Firebase'e bağlanmaz. Telefon denemesi bilgisayardaki Auth ve Firestore emülatörlerine bağlanan hata ayıklama derlemesiyle yapılır; canlı projeye test verisi yazılmaz. Canlı kuralların yüklenmesi yalnız [P-3.14](#p-314) ile ve kullanıcının açık onayıyla yapılır. Firebase proje kimliği hiçbir belgeye, komut örneğine veya kayda yazılmaz; komutlarda `<proje-kimliği>` yer tutucusu kullanılır ve değer çalıştırma anında Git dışındaki google-services.json dosyasındaki project_id'den alınır.
- Bu aşamada düğün, katalog ve yönetim ekranları yoktur. Bu yüzden etkin hesabın başlangıç sayfası geçici olarak S04'tür. P04 (S05, S21), P10 (S16) ve P14 (S22) kendi başlangıç sayfalarını eklerken [yönlendirme tablosunu](#p-35) yeni numaralı görevle günceller.

## Promptlar

<a id="p-31"></a>

### P-3.1 — Paketler

```text
- flutter pub add ile firebase_auth, flutter_riverpod ve go_router ekle.
- pubspec.yaml dosyasına SDK paketi olarak flutter_localizations ekle.
- Sürümleri bu ortamda çöz, pubspec.lock dosyasını kaydet.
- Yerel paket önbelleğinde firebase_core 5.3.0 ile uyumlu firebase_auth bulunmadığı için bu adım pub.dev erişimi ister.
- flutter_riverpod 3.x sürümü kullanılır.
- Gerekçeler:
  - firebase_auth e-posta/şifre oturumu;
  - flutter_riverpod bağımlılıklar ve oturum durumu;
  - go_router korumalı sayfa yönlendirmesi;
  - flutter_localizations Türkçe sistem metinleri (kopyala/yapıştır menüsü, ileride tarih seçici).
- Kod üretimi kullanma: riverpod_generator, build_runner, freezed ve test için sahte Firebase paketleri eklenmez.
- Animasyon ve simge için paket eklenmez; Flutter'ın kendi animasyon araçları ve Material simgeleri yeterlidir.
- Çözülen sürümleri ve paket gerekçelerini çalışma kaydına yaz.
```

<a id="p-32"></a>

### P-3.2 — Uygulama kabuğu ve açılış durumları

```text
- DugunPlanApp kendi ProviderScope'unu kursun: DugunPlanApp({FirebaseBootstrap?
- bootstrap, List<Override> overrides = const []}) (Override, Riverpod 3'te package:flutter_riverpod/misc.dart içindedir).
- const DugunPlanApp() tek başına açıldığında başlatılmamış bir bootstrap kullanır ve P01 açılış sayfasını (OpeningPage) gösterir; böylece P01 testleri değişmeden geçer.
- main() P02'deki FirebaseBootstrap'ı DugunPlanApp'e verir ve başlatmayı arka planda sürdürür.
- ProviderScope'ta otomatik yeniden deneme kapalıdır (retry: (_, _) => null).
- Sağlayıcılar hata fırlatmaz; akış hataları durum değerine çevrilir.
- Yeniden deneme yalnız kullanıcının "Tekrar dene" düğmesiyle olur.
- MaterialApp.router kullan.
- Renk çekirdeği, zemin rengi ve hata ayıklama bandı P01'deki gibi kalır; P-3.7'deki bileşen temaları eklenir.
- locale Locale('tr', 'TR'), supportedLocales [Locale('tr', 'TR')], flutter_localizations temsilcileri (GlobalMaterialLocalizations, GlobalWidgetsLocalizations, GlobalCupertinoLocalizations) eklenir.
- Firebase durumu starting iken, Firebase hazır olup ilk oturum olayı henüz gelmemişken veya profil henüz okunmamışken yalnız OpeningPage görünür.
- Bu durumlarda dönen yükleme göstergesi veya başka animasyon kullanma; özel içerik gösterme.
- Firebase durumu failed ise OpeningPage içeriği aynen kalır, açıklamanın altına 24 dp boşlukla "Bağlantı kurulamadı."
- metni (16 sp, #282428), 12 dp altına "Tekrar dene" çerçeveli düğmesi eklenir; düğme içeriği kadar geniş, en az 160 dp, ortadadır.
- Bu görünümde animasyon yoktur.
- FirebaseBootstrap'a retry() ekle: yalnız failed durumunda başlatmayı yeniden dener; deneme sürerken durum starting olur ve yalnız OpeningPage görünür.
- Başlık, açıklama ve çizim bu görünümde de birer kez bulunur.
- Firebase'e özgü bütün başlangıç işleri varsayılan initializeFirebase() içinde, Firebase.initializeApp() bittikten sonra yapılır: FirebaseAuth dil kodu "tr" yapılır (doğrulama ve şifre yenileme e-postaları Türkçe gider) ve P-3.3'teki emülatör bağlantısı kurulur.
- FirebaseAuth.instance ve FirebaseFirestore.instance yalnız depo sağlayıcılarında, Firebase durumu ready olduktan sonra ve ilk kullanımda oluşturulur.
- Testler bu sağlayıcıları overrides ile sahte depolara çevirir; testte gerçek Firebase çağrısı olmaz.
```

<a id="p-33"></a>

### P-3.3 — Emülatöre bağlanan hata ayıklama derlemesi

```text
- Uygulama --dart-define=DUGUNPLAN_EMULATOR=true ile ve yalnız hata ayıklama kipinde (kDebugMode) çalışıyorsa initializeFirebase() içinde Auth emülatörüne 127.0.0.1:9099 ve Firestore emülatörüne 127.0.0.1:8085 üzerinden bağlansın.
- Başka sunucu adresi desteklenmez.
- Telefon USB ile bağlıyken adb reverse tcp:9099 tcp:9099 ve adb reverse tcp:8085 tcp:8085 ile bilgisayara yönlenir.
- Bayrak yoksa veya derleme release ise uygulama yalnız gerçek Firebase'i kullanır.
- firebase/firebase.json içine auth emülatörünü "host": "127.0.0.1" ve "port": 9099 ile ekle.
- Mevcut ayarlar (Firestore 8085, arayüz kapalı, singleProjectMode) değişmez.
- Mevcut npm test betiği yalnız Firestore emülatörünü başlatmaya devam eder.
- Auth emülatörü şifresiz HTTP kullanır.
- android/app/src/debug altında yalnız 127.0.0.1 ve localhost için şifresiz trafiğe izin veren ağ güvenliği ayarı ekle ve debug AndroidManifest.xml dosyasından bağla.
- main ve release ayarlarına dokunma.
- Telefon denemesinde emülatörler firebase klasöründe npx firebase emulators:start --only auth,firestore --project <proje-kimliği> ile başlatılır.
- singleProjectMode açık olduğu için kimlik, uygulamanın google-services.json'daki project_id değeriyle aynı olmalıdır; emülatörler canlı projeye yazmaz ve uygulama başka Firebase hizmeti kullanmaz.
- Kural testleri demo-dugunplan kimliğiyle çalışmaya devam eder.
```

<a id="p-34"></a>

### P-3.4 — Depo arayüzleri ve Firebase uygulamaları

```text
- lib/features/account/domain/auth_repository.dart:
  - AuthUser: uid, email, emailVerified, displayName?
    - (değişmez değer nesnesi).
  - AuthRepository arayüzü:
    - Stream<AuthUser?> userChanges();
    - Future<void> signIn(email, password);
    - Future<void> register(email, password, displayName);
    - Future<void> sendEmailVerification();
    - Future<void> reloadUser() (kullanıcıyı yeniler ve kimlik jetonunu zorla tazeler);
    - Future<void> sendPasswordReset(email);
    - Future<void> signOut().
  - AuthFailure enum: invalidCredentials, invalidEmail, emailInUse, weakPassword, tooManyRequests, network, userDisabled, operationNotAllowed, unknown.
    - Hatalar AuthException(AuthFailure failure) fırlatılarak bildirilir.
  - Saf işlev AuthFailure authFailureOf(String code, {required bool registering}):
    - invalid-credential, wrong-password, user-not-found → invalidCredentials;
    - invalid-email → girişte invalidCredentials, kayıtta invalidEmail;
    - email-already-in-use → emailInUse;
    - weak-password → weakPassword;
    - too-many-requests → tooManyRequests;
    - network-request-failed → network;
    - user-disabled → userDisabled;
    - operation-not-allowed → operationNotAllowed;
    - diğer her kod → unknown.
- lib/features/account/domain/profile_repository.dart:
  - ProfileSnapshot: AppUser?
    - profile (belge yoksa null), hasPendingWrites, isFromCache.
  - ProfileRepository arayüzü: Stream<ProfileSnapshot> watch(uid); Future<void> create(AppUser profile); Future<void> updateDisplayName(uid, name).
  - ProfileFailure enum: network, permissionDenied, unknown.
    - Hatalar ProfileException(ProfileFailure failure) fırlatılarak, akışta ise hata olayı olarak bildirilir.
  - Saf işlev ProfileFailure profileFailureOf(String code): unavailable, deadline-exceeded → network; permission-denied → permissionDenied; diğer her kod → unknown.
    - AppUser.fromMap'in fırlattığı ModelException → unknown.
- lib/features/account/data/ altında FirebaseAuthRepository ve FirestoreProfileRepository yaz.
- userChanges() FirebaseAuth.userChanges() akışını AuthUser'a çevirir.
  - reloadUser() önce reload(), sonra getIdToken(true) çağırır.
  - Firebase, reload() bitince yeni kullanıcıyı jeton tazelenmeden yayar; bu yüzden reloadUser sürerken gelen olaylar tutulur ve getIdToken(true) bittikten sonra son hâliyle yayılır.
  - Böylece emailVerified true, güvenlik kuralları email_verified değerini jetonda görmeden yayılmaz.
- watch() kendi users belgesini dinler (includeMetadataChanges: true) ve AppUser.fromMap ile okur.
- create() belgeyi set(profile.toMap()) ile yazar (birleştirme yok).
  - updateDisplayName() yalnız update({'displayName': kırpılmış ad}) yazar; ad önce P-3.6 ad kuralıyla denetlenir.
  - Başka alan yazılmaz; böylece yöneticinin aynı anda değiştirdiği rol veya etkinlik ezilmez.
- Firebase hata kodları depoda authFailureOf ve profileFailureOf ile çevrilir; arayüz Firebase türü görmez.
- Günlüğe e-posta, şifre, uid veya jeton yazma; yalnız hata türünü yaz.
```

<a id="p-35"></a>

### P-3.5 — Oturum durumu, hesap işlemleri ve yönlendirme

```text
- lib/app/session.dart içinde SessionState tanımla: starting, firebaseFailed, signedOut, unverified, profileLoading, profileMissing, inactive, profileError, active.
- active ve inactive durumları profil bilgisiyle, profileError ise ProfileFailure ile birlikte tutulur.
- Durum Firebase durumu, userChanges() ve kendi profil akışından türetilir:
  - Firebase starting veya ready olup ilk oturum olayı gelmemiş → starting; failed → firebaseFailed.
  - Kullanıcı yok → signedOut.
  - emailVerified false → unverified.
    - Profil okunmaz.
  - Doğrulanmış kullanıcı için profil ilk kez okunurken → profileLoading.
    - Önbellekten gelen "belge yok" (isFromCache true) profileLoading'i değiştirmez.
    - profileLoading 10 saniyeden uzun sürerse → profileError(network).
  - Sunucudan gelen "belge yok" → profileMissing.
    - Belge yalnız yerel bekleyen yazmadan geliyorsa (hasPendingWrites true ve bu oturumda sunucu onaylı sürüm görülmemiş) durum değişmez.
    - active false → inactive.
    - Akış hatası → profileError.
    - Aksi halde active.
  - Profil akışı permission-denied ile biterse ve bu sırada kimlik jetonu tazelenmişse bir kez yeniden abone olunur; ikinci hata profileError olur.
- active durumu iki değer taşır: kesinleşmiş profil (bu oturumda hasPendingWrites false olarak gelen son anlık görüntü) ve güncel profil ile hasPendingWrites.
- Kesinleşmiş profil henüz yoksa güncel profil kullanılır ve bekleme etiketi görünür.
- Profil akışı canlı dinlenir: yönetici hesabı pasif yaparsa veya rolü değiştirirse durum hemen değişir.
- Güncel uid'ye ait olmayan profil olayları ve hataları yok sayılır.
- Kullanıcı çıkış yapınca veya uid değişince önceki kullanıcıya ait durum ve form verileri bırakılır.
- Hesap işlemleri ekrandan bağımsız, uygulama ömürlü (autoDispose olmayan) AccountController içinde yürür (lib/features/account/presentation/account_controller.dart; mimarideki ViewModel katmanında): giriş, kayıt, doğrulama e-postası gönderme, doğrulama denetimi, şifre yenileme, profil oluşturma, ad güncelleme ve çıkış.
- Ekranların ViewModel'leri yalnız bu denetleyiciyi çağırır ve onun durumunu gösterir; ekran kapandıktan sonra durum yazmaz.
- Son doğrulama e-postası gönderim zamanı ve kayıt işleminin sürüp sürmediği bu denetleyicide tutulur; çıkışta ve uid değişiminde silinir.
- Çıkışta önce profil aboneliği iptal edilir, sonra signOut çağrılır.
- lib/app/router.dart içinde GoRouter kur.
- Yollar: / (açılış), /giris (S01), /kayit (S02), /dogrulama (S03), /durum (profil tamamlama, etkin olmayan hesap, profil hatası), /profil (S04).
- Yönlendirme tablosu:
| Durum | İzinli yollar | Diğer her yol → |
| starting, profileLoading, firebaseFailed | / | / |
| signedOut | /giris, /kayit | /giris |
| unverified ve kayıt işlemi sürüyor | /kayit | /kayit |
| unverified | /dogrulama | /dogrulama |
| profileMissing, inactive, profileError | /durum | /durum |
| active | /profil | /profil |
- Kayıt işlemi P-3.9'daki 2–4. adımlar bitene kadar sürer; bu sırada S02 açık kalır ve düğmede "Hesap oluşturuluyor" görünür.
- Durum değişince yeni sayfa yığının yerine geçer (go).
- Yalnız S01'den S02 açılışı yığına eklenir (push); geri tuşu S02'den S01'e döner.
- Girişten sonra geri tuşu S01'e dönmez.
- Bilinmeyen yol tabloya göre yönlendirilir.
- Sayfa geçişleri: durum kaynaklı bütün yönlendirmeler geçişsiz sayfa (NoTransitionPage) kullanır; S01'den S02'ye push varsayılan MaterialPage geçişiyle açılır.
- MediaQuery.disableAnimationsOf true ise bütün sayfalar geçişsizdir.
```

<a id="p-36"></a>

### P-3.6 — Form kuralları, ortak düzen ve mesajlar

```text
- lib/features/account/domain/account_rules.dart içinde saf Dart doğrulayıcılar yaz.
- Her biri geçerliyse null, değilse aşağıdaki Türkçe metni döner.
- E-posta: baştaki ve sondaki boşluk kırpılır.
  - Boşsa "E-posta adresini yaz."
  - En çok 254 karakter ve ^[^\s@]+@[^\s@]+\.[^\s@]+$ biçimi değilse "Geçerli bir e-posta adresi yaz."
- Giriş şifresi: boşsa "Şifreni yaz."
  - Girişte uzunluk denetlenmez.
- Yeni şifre: 8–128 karakter, en az bir harf (Unicode harf, \p{L}; Türkçe harfler dahil) ve en az bir rakam (0–9).
  - Değilse "Şifre en az 8 karakter olmalı, harf ve rakam içermeli."
- Şifre tekrarı: yeni şifreyle aynı değilse "Şifreler aynı değil."
- Ad: AppUser kuralıyla aynı; kırpılmış 2–60 karakter.
  - Değilse "Ad 2 ile 60 karakter arasında olmalı."
- Aynı dosyada initialsOf(name) yaz: ad kırpılır, boşluklardan bölünür.
- Her kelimeden ilk Unicode harf alınır; harf içermeyen kelime atlanır.
- Tek kelimede bir harf, birden çok kelimede ilk ve son kelimenin harfi alınır.
- Sonuç boşsa "?"
- döner.
- Büyük harfe çevirme Türkçe kuralla yapılır: i → İ, ı → I, diğer harfler toUpperCase.
- Örnekler: "ilgın gol" → "İG", "Işıl" → "I", "çağrı ünal" → "ÇÜ", "  ayşe   yılmaz kaya " → "AK", "123" → "?".
- Şifre kırpılmaz ve hiçbir yerde saklanmaz.
- Ortak düzen: Scaffold, SafeArea, dikey kaydırma, içerik en çok 480 dp genişlikte yatayda ortalanır ve üstten başlar, 24 dp kenar boşluğu, klavye açıkken alanlara kaydırarak ulaşılır.
- S01 dışındaki hesap ekranlarında başlık çubuğu bulunur.
- Otomatik odak yoktur.
- Alanlar: etiket dolgulu kutunun dışında, üstünde ayrı bir metindir (12 sp #652E42, alanla arası 4 dp) ve her zaman görünür; TextField'ın anlamsal etiketi aynı metindir.
- Alan 48 dp yüksekliğindedir; alanlar arası 12 dp.
- Yardım ve hata metni alanın altında 4 dp boşlukla 12 sp; hata çıkınca yardım metninin yerini alır.
- Alan hataları ilk gönderme denemesinde görünür; o andan sonra alan değiştikçe yeniden denetlenir.
- E-posta ve şifre alanlarında otomatik doldurma ipuçları ve klavye eylemleri (sonraki; son alanda bitti).
- "Bitti" formu gönderir.
- Şifre, şifre tekrarı ve giriş şifresi alanlarının her birinde kendi göster/gizle düğmesi bulunur; anlamsal etiketi "Şifreyi göster" veya "Şifreyi gizle".
- Düğmeler en az 48 dp yüksekliğindedir.
- Bir işlem sürerken o işlemi başlatan düğmede metnin solunda 20 dp ilerleme göstergesi (çizgi 2 dp, düğme metin renginde) ve işlem metni çıkar: "Giriş yapılıyor", "Hesap oluşturuluyor", "Kaydediliyor", "Denetleniyor", "Gönderiliyor", "Oluşturuluyor".
- İşlem sürerken ekrandaki bütün düğmeler devre dışıdır, alanlar düzenlenebilir kalır ve ikinci dokunuş işlem başlatmaz.
- Mesajlar ekranın içinde gösterilir; alttan kayan bildirim (SnackBar) kullanılmaz.
- Tek iletişim kutusu S01'deki şifre yenileme kutusudur.
- İki mesaj biçimi vardır (renkler P-3.7'de):
  - Hata kutusu: işlem hatası (AuthFailure, ProfileFailure).
    - Form kartının içinde, alanlardan önce; S04'teki yeri P-3.11'de.
  - Bilgi notu: başarı ve bilgi metinleri ("Adın güncellendi.", "Doğrulama bağlantısı gönderildi.", "E-posta adresin henüz doğrulanmadı.", onay süresi aşımı, şifre yenileme sonucu, rol talebi durumu).
    - Yerleri ilgili ekranın promptunda yazar.
- İkisi de ekran okuyucuya duyurulur (liveRegion).
- Kullanıcı bir alanı değiştirince veya yeni işlem başlatınca önceki işlem mesajı kalkar; rol talebi notu kalıcıdır.
```

<a id="p-37"></a>

### P-3.7 — Görsel tasarım ve animasyon

```text
- Onaylanan taslaktaki görünümü uygula.
- Bileşen temaları lib/core/theme.dart, hesap ekranlarının ortak parçaları lib/features/account/presentation/widgets/ altında olur.
- P01'in renk çekirdeği (#652E42), zemini (#FCF9F6) ve OpeningPage görünümü değişmez.
- Renkler: metin #282428, ikincil metin #6B6266, bordo #652E42, altın #B88B4C, kart #FFFFFF, kart çizgisi #ECE3E6, alan dolgusu #F6F1EF, alan simgesi #8A6F78, hata #A32D2D, hata kutusu zemini #FBEEEE ve metni #791F1F, bilgi notu zemini #F7EFE3 ve metni #6E5226, rol etiketi zemini #F3E7D4 ve metni #6E5226.
- Bileşenler:
  - Başlık çubuğu: zemin #FCF9F6, gölge ve kaydırma rengi yok, başlık 18 sp orta kalınlık #282428.
  - Form kartı: beyaz, köşe 16 dp, 1 dp #ECE3E6 çizgi, gölgesiz, iç boşluk 16 dp.
  - Alan kutusu: dolgulu, dolgu #F6F1EF, köşe 12 dp, dururken çizgisiz; odakta 2 dp #652E42, hatada 1,5 dp #A32D2D çizgi.
    - Solunda 20 dp simge #8A6F78. Metin 14 sp #282428.
  - Birincil düğme FilledButton: #652E42 zemin, beyaz 14 sp orta kalınlık metin, tam yuvarlak uçlu, tam genişlik.
    - Devre dışıyken zemin #652E42'nin %50 opaklığı, metin beyaz; işlem sürerken zemin %85 opak.
    - Çerçeveli düğme OutlinedButton: 1 dp #652E42 çizgi ve metin, tam yuvarlak uçlu, tam genişlik (P-3.2'deki "Tekrar dene" hariç).
    - Metin düğmesi TextButton: #652E42. Devre dışı çerçeveli ve metin düğmeleri kendi renklerinin %50 opaklığındadır.
  - Hata kutusu ve bilgi notu: köşe 12 dp, iç boşluk 12 dp, metin 14 sp; hata kutusunda solda 18 dp error_outline simgesi, metin renginde.
  - Durum simgesi: 64 dp beyaz daire, 1,5 dp #B88B4C çizgi, ortada 28 dp #652E42 simge.
  - Rol seçeneği: en az 48 dp yüksek satır, köşe 12 dp, yatay iç boşluk 12 dp, solda 20 dp #B88B4C simge, metin 14 sp.
    - Seçili satır 1,5 dp #652E42 çizgi ve #FBF4F6 zemin, seçili olmayan 1 dp #ECE3E6 çizgi ve beyaz zemin.
    - Üçü RadioGroup ile tek seçimli radyo grubu olarak duyurulur.
  - Baş harf dairesi: 72 dp #652E42 daire, ortada initialsOf ile baş harfler, Android serif 26 sp #FCF9F6.
  - Rol etiketi: köşe 12 dp, iç boşluk 4×12 dp, 12 sp.
  - İletişim kutusu: beyaz, köşe 24 dp, başlık 18 sp orta kalınlık.
- Belirtilmeyen dikey aralık 12 dp, alt alta düğmeler arası 8 dp; belirtilmeyen metin 14 sp #282428, ikincil metin 14 sp #6B6266.
- Simgeler (Material, dış görünümlü): e-posta mail_outline, şifre lock_outline, ad person_outline, göster/gizle visibility_outlined ve visibility_off_outlined, rol seçenekleri favorite_border (çift), assignment_outlined (organizatör), storefront_outlined (tedarikçi), S03 mark_email_read_outlined, etkin olmayan hesap lock_outline, profil hatası error_outline, bekleyen yazma schedule.
- Göster/gizle dışındaki simgeler süstür ve anlamsal ağaçtan çıkarılır.
- Kıyı çizimi: lib/app/coast.dart içindeki Coast'a const Coast({this.sunrise = 1}) eklenir (0 ile 1 arası).
- sunrise 1 iken çizim P01 ile birebir aynıdır; OpeningPage const Coast() kullanmaya devam eder.
- Değer t iken:
  - güneş merkezi 40×(1−a) birim aşağıdadır, a = easeOut(t'nin 0–0,75 aralığı);
  - su üzerindeki 90 parıltı çizgisinin (65 + 25) opaklığı t'nin 0,35–1 aralığında doğrusal olarak 0'dan tam değerine çıkar;
  - dört yıldız (madalyondaki yıldız dahil) kendi merkezlerinden, ilk yıldızın arkasındaki fildişi disk (130,24) merkezinden t'nin 0,6–1 aralığında easeOutBack ile 0'dan 1'e büyür.
- Gökyüzü, dağlar, su, serviler, kıyılar, kemer çizgisi, madalyon diski ve halkaları her zaman tam görünür.
- shouldRepaint yalnız sunrise değişince true döner; sunrise sabitken P01 tarifindeki "sabit çizici" kuralı geçerlidir.
- S01 animasyonu, S01 her oluşturulduğunda bir kez oynar; S02'den geri dönüşte tekrar oynamaz.
- Süreler başlangıçtan itibaren: çizim sunrise 0 → 1, 0–1100 ms; "DüğünPlan" 550–1150 ms ve alt başlık 700–1300 ms, opaklık 0 → 1 ile 8 dp aşağıdan yerine gelir; form kartı ve altındaki "Hesabın yok mu?"
- satırı 800–1400 ms, opaklık 0 → 1 ile 16 dp aşağıdan gelir.
- Eğri easeOut.
- Diğer ekranlar (S02, S03, S04 ve durum görünümleri) açılınca içerik 300 ms'de opaklık 0 → 1 ile 8 dp aşağıdan gelir (easeOut).
- S03'teki ve durum görünümlerindeki durum simgesi ile S04'teki baş harf dairesi 150 ms sonra başlayıp 500 ms'de easeOutBack ile ölçek 0,6 → 1 ve opaklık 0 → 1 olarak belirir.
- Animasyonlar döngü yapmaz ve en geç 1500 ms'de biter.
- Yalnız işlem süren düğmedeki ilerleme göstergesi işlem bitene kadar döner, çünkü işlemin sürdüğünü bildirir.
- MediaQuery.disableAnimationsOf(context) true ise (Android "Animasyonları kaldır") bu bölümdeki bütün animasyonlar ve sayfa geçişleri hiç başlatılmaz: ekran ilk karede son hâliyle görünür, Coast sunrise 1 ile çizilir.
- S03 sayacı bir animasyon değildir; bu ayarda da saniyede bir güncellenir.
```

<a id="p-38"></a>

### P-3.8 — S01 Giriş

```text
- lib/features/account/presentation/login_screen.dart ve login_view_model.dart.
- S01'de başlık çubuğu yoktur.
- Sırasıyla:
  - 24 dp üst boşluk, kıyı çizimi: genişlik ekran yüksekliğinin %18'i, alt sınır 110, üst sınır 170 dp, yükseklik genişliğin 300/260 katı, ortada.
    - Süstür, anlamsal ağaçtan çıkarılır.
  - 16 dp altında "DüğünPlan": Android serif, 28 sp, #652E42, ortada, başlık olarak işaretlenir.
    - 4 dp altında "Hesabına giriş yap": 16 sp, #6B6266, ortada.
  - 20 dp altında form kartı: varsa hata kutusu, E-posta alanı, Şifre alanı, 8 dp altında sağa yaslı "Şifremi unuttum" metin düğmesi, 8 dp altında "Giriş yap" birincil düğmesi.
  - 12 dp altında ortada tek satır: "Hesabın yok mu?"
    - metni (#6B6266) ve hemen yanında "Hesap oluştur" metin düğmesi (S02'yi push ile açar).
    - Satır dar ekranda alt alta kırılabilir.
- Giriş başarılı olunca ekran kendisi yönlendirmez; oturum durumu yönlendirir.
- Hata metinleri kartın içinde, alanlardan önceki hata kutusunda gösterilir:
| AuthFailure | Metin |
| invalidCredentials | E-posta veya şifre hatalı. |
| tooManyRequests | Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene. |
| network | İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene. |
| userDisabled | Bu hesapla giriş yapılamıyor. |
| operationNotAllowed | E-posta ile giriş şu anda kapalı. |
| unknown ve diğerleri | Bir sorun oluştu. Tekrar dene. |
- Yalnız invalidCredentials sonucunda şifre alanı temizlenir; e-posta her durumda korunur.
- Temizlenen alanda hata metni gösterilmez.
- "Şifremi unuttum" bir iletişim kutusu açar (ayrı ekran sayılmaz): başlık "Şifreni yenile", E-posta alanı S01'deki adresle dolu gelir, sağa yaslı "Vazgeç" ve "Bağlantı gönder" metin düğmeleri.
- E-posta biçimi geçersizse hata alanın altında görünür ve istek gönderilmez.
- Biçim geçerliyse sonuç ne olursa olsun kutunun içeriği bilgi notuna dönüşür: "Bu adres kayıtlıysa şifre yenileme bağlantısı gönderildi."
- ve düğmelerin yerine tek "Tamam" düğmesi gelir; adresin kayıtlı olup olmadığı belli edilmez.
- Yalnız network ve tooManyRequests kutu içinde, alandan önce hata kutusuyla gösterilir ve düğmeler kalır.
```

<a id="p-39"></a>

### P-3.9 — S02 Kayıt ve profil tamamlama

```text
- lib/features/account/presentation/register_screen.dart ve register_view_model.dart.
- Başlık çubuğunda "Hesap oluştur" ve geri düğmesi.
- Sırasıyla:
  - Form kartı: varsa hata kutusu, Ad, E-posta, Şifre (yardım metni "En az 8 karakter, bir harf ve bir rakam"), Şifre tekrarı.
  - 16 dp altında "Rol talebi" başlığı (16 sp orta kalınlık), 8 dp altında P-3.7'deki üç rol seçeneği, aralarında 6 dp.
  - 8 dp altında ikincil metin: "Hesabın çift olarak açılır.
    - Rol talebi yönetici onaylayana kadar ek yetki vermez."
  - 16 dp altında "Hesap oluştur" birincil düğmesi.
- Rol talebi seçenekleri: "Yalnız çift olarak kullanacağım" (talep yok, varsayılan), "Organizatör olmak istiyorum" (organizer), "Tedarikçi olmak istiyorum" (vendor).
- Kayıt sırası AccountController'da yürür: 1) alanları doğrula; 2) AuthRepository.register (hesap açılır ve oturum açılır, ardından Firebase kullanıcı adına displayName yazılır; ad yazımı başarısız olursa yok sayılır); 3) users/{uid} belgesini displayName, role: couple, active: true ve seçildiyse requestedRole ile oluştur, en çok 10 saniye bekle; 4) doğrulama e-postasını gönder ve başarılıysa gönderim zamanını denetleyicide tut.
- 2–4. adımlar boyunca P-3.5'teki "kayıt işlemi sürüyor" durumu geçerlidir.
- Hesap açma (2. adımın ilk kısmı) hata verirse S02'de kalınır: invalidEmail → E-posta alanının altında "Geçerli bir e-posta adresi yaz."; emailInUse → hata kutusunda "Bu e-posta adresiyle zaten bir hesap var.
- Giriş yapmayı dene."; weakPassword → Şifre alanının altında yeni şifre kuralı metni; diğerleri hata kutusunda P-3.8 tablosundaki metinler.
- 3. veya 4. adım başarısız olsa da kayıt işlemi biter ve oturum durumu kullanıcıyı S03'e götürür; eksik profil sonra tamamlanır, e-posta S03'ten yeniden gönderilir.
- Profil tamamlama hali (/durum, profileMissing): başlık çubuğunda "Profilini tamamla" (geri düğmesi yok).
- Sırasıyla ikincil metin "Hesabını kullanmak için profilini tamamla.", yalnız Ad alanını içeren form kartı (varsa hata kutusu ve bilgi notu da kartın içinde, alandan önce; Ad alanı Firebase kullanıcı adıyla dolu gelir), "Rol talebi" bölümü, "Profili oluştur" birincil düğmesi ve ortada "Çıkış yap" metin düğmesi.
- Düğme belgeyi 3. adımdaki kurallarla oluşturur.
- Hatalar P-3.11'deki ad güncelleme metinleriyle hata kutusunda gösterilir.
- 10 saniyede sunucu onayı gelmezse bilgi notunda "Değişiklik henüz sunucuya ulaşmadı.
- İnternet gelince gönderilecek."
- görünür ve düğme yeniden kullanılabilir.
- Belge sunucuda zaten varsa yazma güncelleme sayılır; sonuç ne olursa olsun görünen durum profil akışından türetilir.
```

<a id="p-310"></a>

### P-3.10 — S03 E-posta doğrulama

```text
- lib/features/account/presentation/verify_email_screen.dart ve verify_email_view_model.dart.
- Başlık çubuğunda "E-postanı doğrula", geri düğmesi yok.
- İçerik ortalanmış metinlerle, sırasıyla:
  - 16 dp üst boşluk, durum simgesi (mark_email_read_outlined).
  - 16 dp altında "{e-posta} adresine bir doğrulama bağlantısı gönderdik.
    - Bağlantıyı açtıktan sonra Doğruladım düğmesine dokun."
    - (16 sp, #282428).
  - 8 dp altında "Gelen kutunda yoksa istenmeyen e-posta klasörüne bak."
    - (14 sp, #6B6266).
  - Varsa 12 dp altında hata kutusu veya bilgi notu.
  - 20 dp altında "Doğruladım" birincil düğmesi, "Bağlantıyı tekrar gönder" çerçeveli düğmesi, 8 dp altında "Çıkış yap" metin düğmesi.
- Metin, kayıttan gelinmese de (S01'den doğrulanmamış hesapla giriş) aynıdır; bu durumda e-posta kendiliğinden gönderilmez ve tekrar gönderme hemen kullanılabilir.
- "Doğruladım" reloadUser() çağırır.
- Doğrulanmışsa oturum durumu yönlendirir.
- Doğrulanmamışsa bilgi notunda "E-posta adresin henüz doğrulanmadı."
- gösterilir.
- Uygulama ön plana dönünce (AppLifecycleState.resumed) aynı denetim kendiliğinden bir kez yapılır; bu kendiliğinden denetim doğrulanmamış sonucunda not ve hata göstermez, düğmeleri devre dışı bırakmaz.
- Tekrar gönderme: denetleyicideki son başarılı gönderimden sonra 60 saniye devre dışıdır ve düğme metni kalan saniyeyi yukarı yuvarlayarak gösterir: gönderimden hemen sonra "Tekrar gönder (60)", sonra (59) …
- (1).
- Süre dolunca metin "Bağlantıyı tekrar gönder" olur.
- Sayaç ekran okuyucuya her saniye duyurulmaz.
- Başarıda bilgi notunda "Doğrulama bağlantısı gönderildi."
- Hata metinleri P-3.8 tablosundaki gibidir ve hata kutusunda gösterilir.
```

<a id="p-311"></a>

### P-3.11 — S04 Profil ve hesap durum görünümleri

```text
- lib/features/account/presentation/profile_screen.dart ve profile_view_model.dart.
- Başlık çubuğunda "Profil", geri düğmesi yok.
- Sırasıyla:
  - 8 dp üst boşluk, ortada baş harf dairesi, 8 dp altında ad (18 sp orta kalınlık), 6 dp altında rol etiketi.
    - Daire ve ad P-3.5'teki kesinleşmiş profilden gelir.
    - Etiket metni rolün Türkçe karşılığıdır: couple Çift, organizer Organizatör, vendor Tedarikçi, admin Yönetici.
    - Etiketin anlamsal etiketi "Rol: Çift" biçimindedir.
    - Daire süstür; ad metni okunur.
  - 16 dp altında form kartı: Ad alanı, hasPendingWrites true ise 8 dp altında bekleme etiketi, "Kaydet" birincil düğmesi, varsa hata kutusu veya bilgi notu (S04'te bu mesajlar Kaydet'in altındadır), ince ayraç (1 dp #F0E8EA, üstte 12 dp altta 8 dp), "E-posta" ikincil etiketi (12 sp) ve adres (salt okunur metin, 14 sp).
  - requestedRole varsa kartın 12 dp altında bilgi notu: "Organizatör rolü talebin yönetici incelemesini bekliyor."
    - veya "Tedarikçi rolü talebin yönetici incelemesini bekliyor."
    - Rol couple ise aynı nota boşlukla "Onaylanana kadar çift olarak devam edersin."
    - eklenir.
  - 12 dp altında "Çıkış yap" çerçeveli düğmesi.
    - Onay sorulmaz; çıkışta S01 açılır ve geri tuşu S04'e dönmez.
- Ad alanı ekran ilk açıldığında güncel profildeki adla dolar; kullanıcı alanı değiştirdikten sonra profil akışı alanı ezmez.
- Ad güncelleme: "Kaydet" yalnız alandaki kırpılmış ad, son kaydedilen değerden (bekleyen yazma dahil) farklı ve geçerliyse etkindir.
- Sunucu onayı gelince bilgi notunda "Adın güncellendi."
- 10 saniyede onay gelmezse işlem göstergesi biter, düğme normal kurala döner ve bilgi notunda "Değişiklik henüz sunucuya ulaşmadı.
- İnternet gelince gönderilecek."
- görünür; onay sonradan gelirse not "Adın güncellendi."
- olur.
- Bekleme etiketi, rol etiketi biçiminde schedule simgeli "Sunucuya gönderilmeyi bekliyor" metnidir.
- Bekleyen değer, kesinleşmiş profil varken daire ve başlıkta gösterilmez.
- Ad güncelleme hataları hata kutusunda: network → P-3.8'deki metin, permissionDenied → "Bu işlem için yetkin yok.", unknown → "Bir sorun oluştu.
- Tekrar dene."
- lib/features/account/presentation/account_status_view.dart, /durum yolunda duruma göre; geri düğmesi yok, içerik ortalanmış metinlerle:
  - inactive: başlık "Hesap etkin değil".
    - 16 dp üst boşluk, durum simgesi (lock_outline), 16 dp altında "Hesabın şu anda etkin değil.
    - Yöneticiyle iletişime geç."
    - ve 20 dp altında "Çıkış yap" çerçeveli düğmesi.
    - Başka bilgi veya bağlantı yok.
  - profileError: başlık "Profil okunamadı".
    - Durum simgesi (error_outline), 16 dp altında durumdaki ProfileFailure'a göre ad güncelleme hata metni, 20 dp altında "Tekrar dene" birincil ve "Çıkış yap" çerçeveli düğmesi.
    - "Tekrar dene" profil aboneliğini yeniden başlatır; durum profileLoading olur ve açılış sayfası görünür.
  - profileMissing: P-3.9'daki profil tamamlama hali.
- Bu görünümler ayrı ekran sayılmaz.
```

<a id="p-312"></a>

### P-3.12 — Testler

```text
- Firebase'e bağlanmayan testler yaz.
- Sahte AuthRepository ve ProfileRepository yalnız test/account/fakes.dart içinde bulunur; uygulama koduna girmez.
- Test adlarına AC kodunu yaz.
- Testler otomatik odak, gerçek zaman veya ağ kullanmaz; zaman gerektiren testler sahte zamanla yürür.
- test/account/account_rules_test.dart:
  - her doğrulayıcının kabul ve ret sınırları;
  - Türkçe harfli şifre;
  - 254 ve 255 karakter e-posta;
  - 7, 8, 128 ve 129 karakter şifre;
  - initialsOf örnekleri, tek harfli, çok boşluklu ve harfsiz adlar.
- test/account/failure_mapping_test.dart: authFailureOf ve profileFailureOf için P-3.4'teki her kod, girişte ve kayıtta invalid-email farkı, bilinmeyen kod.
- test/account/source_rules_test.dart:
  - lib/features/*/presentation ve lib/features/*/domain altındaki dosyalarda package:firebase_ ve package:cloud_firestore içe aktarması yoktur;
  - lib altındaki print, debugPrint ve log çağrılarında email, password, uid veya token adlı değişken geçmez.
- test/account/session_test.dart:
  - yönlendirme tablosundaki her durum;
  - doğrulanmamış kullanıcıda profil okunmaması;
  - reloadUser sırasında emailVerified true'nun jeton tazelenmeden yayılmaması;
  - jeton tazelendikten sonra gelen permission-denied'de bir kez yeniden abonelik;
  - önbellekten gelen "belge yok"un profileMissing yapmaması;
  - 10 saniyelik profileLoading süre aşımı;
  - yalnız yerel bekleyen belgenin active yapmaması;
  - kesinleşmiş profilin tutulması;
  - active false olunca inactive'e, rol değişince yeni role geçiş;
  - çıkışta profil aboneliğinin önce iptal edilmesi ve eski uid olaylarının yok sayılması;
  - uid değişiminde önceki verinin bırakılması;
  - kayıt işlemi sürerken unverified'ın /kayit'ta kalması.
- test/account/router_test.dart:
  - her durumda her yolun tablodaki yere gitmesi;
  - oturumsuzken /profil → /giris;
  - S02'den geri tuşuyla S01;
  - girişten ve çıkıştan sonra geri tuşunun önceki sayfaya dönmemesi;
  - durum kaynaklı geçişlerin geçişsiz sayfa kullanması.
- Ekran testleri (test/account/login_test.dart, register_test.dart, verify_email_test.dart, profile_test.dart, account_status_test.dart):
  - ekranların öğe sırası;
  - alan hatalarının ilk gönderimde çıkması ve sonra canlı denetlenmesi;
  - S02 şifre yardım metni;
  - AuthFailure ve ProfileFailure metinlerinin doğru yerde görünmesi;
  - kayıtta invalidEmail ve weakPassword'ün alan altında görünmesi;
  - hiçbir ekranda SnackBar bulunmaması;
  - şifre yenileme kutusunun her sonuçta aynı bilgi notunu ve "Tamam" düğmesini göstermesi;
  - yalnız invalidCredentials'ta şifrenin temizlenmesi;
  - tekrar gönderme sayacının (60)'tan başlaması ve 60 saniyede açılması;
  - "henüz doğrulanmadı" notunun yalnız düğmeyle yapılan denetimde çıkması;
  - ad güncellemede onay, 10 saniyelik süre aşımı ve geç gelen onay;
  - bekleme etiketi ve başlıktaki adın kesinleşmiş değeri göstermesi;
  - işlem sürerken bütün düğmelerin devre dışı olması ve iki hızlı dokunuşta denetleyicinin bir kez çağrılması;
  - rol etiketi metinleri;
  - profil tamamlama hataları ve süre aşımı.
- test/account/motion_test.dart:
  - animasyon açıkken S01 açılışında Coast sunrise 0'dan başlar, 1500 ms sonunda bekleyen animasyon kalmaz ve sunrise 1'dir;
  - disableAnimations true iken ilk karede bütün içerik tam opak, Coast sunrise 1 ve bekleyen animasyon yoktur;
  - S02'den geri dönüşte S01 animasyonu tekrar başlamaz;
  - S04 ve durum görünümlerinde animasyon 650 ms içinde biter.
  - Coast(sunrise: 1) mevcut test/goldens/coast.png altın görüntüsüyle eşleşir; Coast(sunrise: 0) farklı bir görüntü üretir.
- test/account/layout_test.dart:
  - S01–S04, üç durum görünümü ve şifre yenileme kutusu 360×800 ve 412×915 boyutunda, 1,0 ve 1,3 metin ölçeğinde taşmadan açılır;
  - S01 çizimi sınırlar içinde kalır;
  - düğmeler, alanlar ve rol seçenekleri en az 48 dp;
  - alanların ve göster/gizle düğmelerinin anlamsal etiketi vardır;
  - süs simgeleri anlamsal ağaçta yoktur.
- test/account/app_shell_test.dart:
  - const DugunPlanApp() OpeningPage gösterir;
  - failed durumunda başlık, açıklama ve çizim birer kez, "Tekrar dene" retry() çağırır ve deneme sırasında yalnız OpeningPage görünür;
  - OpeningPage'de animasyon yoktur;
  - yerel ayar tr_TR'dir.
- P01'in 18 testi, altın görüntüleri ve test/offline_test.dart değişmeden geçer.
- Değişmesi gerekirse önce yeni numaralı görevle planlanır.
- firestore.rules bu aşamada değişmez; mevcut 53 kural testi geçmeye devam eder.
```

<a id="p-313"></a>

### P-3.13 — Doğrulama ve kayıt

```text
- dart format lib test, flutter analyze ve flutter test çalıştır (proje yolu Türkçe karakter içerdiği için gerekirse Türkçe karakter içermeyen geçici kopyada).
- firebase klasöründe npm ci ve npm test çalıştır; analiz firebase/node_modules varken de temiz olmalı.
- google-services.json ve proje anahtarıyla flutter build apk --debug --dart-define=DUGUNPLAN_EMULATOR=true derle, apksigner ile imzayı denetle.
- Kullanıcı izin verirse APK'yı telefona kur, P-3.3'teki gibi emülatörleri başlat ve adb reverse ile bağla.
- Şu senaryoları dene:
- 1. Kayıt → S03. Doğrulama bağlantısını GET http://127.0.0.1:9099/emulator/v1/projects/<proje-kimliği>/oobCodes yanıtındaki oobLink'ten bilgisayarda aç → telefonda Doğruladım → S04.
- 2. Adı değiştir → "Adın güncellendi."
- 3. Çıkış → S01; geri tuşu S04'e dönmez.
- 4. Yanlış şifre → "E-posta veya şifre hatalı."
- 5. Şifremi unuttum → ortak metin.
- 6. adb reverse --remove-all ile bağlantıyı kes → giriş → internet metni; ardından yönlendirmeyi yeniden kur.
- (Uçak modu USB üzerinden yönlendirmeyi kesmediği için kullanılmaz.)
- 7. Firestore emülatöründe kullanıcının belgesini "Authorization: Bearer owner" başlığıyla PATCH http://127.0.0.1:8085/v1/projects/<proje-kimliği>/databases/(default)/documents/users/<uid>?updateMask.fieldPaths=active isteğiyle active=false yap → uygulama kendiliğinden "Hesap etkin değil" görünümüne geçer.
- 8. S01 açılış animasyonu oynar ve durur.
- Kullanıcı "Animasyonları kaldır" ayarını açarsa S01 hareketsiz açılır; ayarı kullanıcı açar ve kapatır.
- Kullanıcı ayarı değiştirmek istemezse "yapılmadı" yazılır.
- S01–S04 ekran görüntülerini durum çubuğu kırpılmış olarak docs/ekranlar/P03-S01.png …
- P03-S04.png adıyla kaydet.
- Görüntülerde gerçek kişisel bilgi bulunmaz; test hesabı kullanılır.
- Görüntüleri onaylanan taslakla karşılaştır; her farkı listele ve nedenini yaz.
- Komutları (proje kimliği yer tutucuyla), sürümleri, paket gerekçelerini, sonuçları ve yapılmayan kontrolleri çalışma kaydına, durumu rehbere yaz.
```

<a id="p-314"></a>

### P-3.14 — Canlı kurallar ve kullanıcının kendi hesabıyla denemesi (onaya bağlı)

```text
- Bu adım canlı dağıtımdır ve kullanıcının açık onayı olmadan yapılmaz.
- Onay yoksa çalışma kaydına "yapılmadı" yazılır; canlı projede profil oluşturma, kurallar yüklenene kadar reddedilir.
- Onay verilirse: kullanıcı firebase klasöründe npx firebase login ile kendi hesabına girer.
- Yalnız Firestore kuralları npx firebase deploy --only firestore:rules --project <proje-kimliği> ile yüklenir; indeks, başka hizmet veya veri yüklenmez.
- Ardından emülatör bayrağı olmadan derlenen APK ile kullanıcı kendi e-postasıyla kayıt olur, doğrular ve S04'ü açar.
- Asistan kullanıcının şifresini girmez veya görmez.
- Sonuç ve yüklenen kural dosyasının Git kaydı çalışma kaydına yazılır.
```

## Teknik gereksinimler ve iş kuralları

- Oturum ve profil okunana kadar özel içerik görünmez. Şifre Firestore'a, günlüğe veya belleğe kalıcı olarak yazılmaz.
- Giriş ve şifre yenileme metinleri e-postanın kayıtlı olup olmadığını belli etmez.
- Rol talebi yetki vermez; kayıtla oluşan profil her zaman role: couple ve active: true'dur. Kural bunu ayrıca zorlar.
- Doğrulanmamış hesap yalnız S03 ve çıkışa, etkin olmayan hesap yalnız durum açıklamasına ve çıkışa erişir.
- Sunucu onayı gelmeyen ad değişikliği ve profil kesinleşmiş gösterilmez.
- Firebase'e ait türler presentation ve domain katmanına girmez; ViewModel'ler yalnız AccountController ve depo arayüzlerini kullanır.
- Animasyonlar süstür: bilgi taşımaz, döngü yapmaz, animasyon azaltma tercihinde oynamaz. Uygulama internetten görsel, yazı tipi veya simge yüklemez.
- Firebase proje kimliği belgelere ve kayda yazılmaz.
- Testlerde gerçek Firebase'e bağlanılmaz. Telefon denemesi emülatörlere bağlanır. Canlı projeye yalnız P-3.14 ile, onayla dokunulur.

## Kabul Kriterleri

- **AC-3.1** (P-3.1 · pubspec ve kilit dosyasını incele): Yalnız firebase_auth, flutter_riverpod 3.x, go_router ve flutter_localizations eklenmiş; çözülen sürümler ve gerekçeler kayıtlı; kod üretimi, animasyon veya simge paketi yok.
- **AC-3.2** (P-3.2 · test/account/app_shell_test.dart ve P01 testlerini çalıştır): const DugunPlanApp() OpeningPage gösterir; starting ve failed durumunda animasyon yoktur; failed durumunda içerik birer kez ve Tekrar dene çalışır; yerel ayar tr_TR; P01 testleri değişmeden geçer.
- **AC-3.3** (P-3.3 · Ayar dosyalarını ve derlemeyi incele): Emülatör bağlantısı yalnız bayrak ve hata ayıklama kipinde ve yalnız 127.0.0.1 ile açılır; şifresiz trafik izni yalnız debug kaynaklarında ve yalnız 127.0.0.1/localhost içindir; firebase.json auth 127.0.0.1:9099 içerir; belgelerde proje kimliği yoktur.
- **AC-3.4** (P-3.4 · failure_mapping_test ve source_rules_test'i çalıştır): Her hata kodu tablodaki değere çevrilir; presentation ve domain katmanında Firebase içe aktarması yoktur; günlükte kişisel bilgi yoktur; ad güncellemesi yalnız displayName yazar.
- **AC-3.5** (P-3.5 · session_test ve router_test'i çalıştır): Tablodaki her durum ve yol beklenen yere gider; jeton tazelenmeden emailVerified yayılmaz; önbellek ve bekleyen yazma yanlış durum üretmez; çıkışta eski uid olayları yok sayılır; geri tuşu ve geçiş kuralları sağlanır.
- **AC-3.6** (P-3.6 · account_rules_test ve ekran testlerini çalıştır): Sınır değerleri beklenen metni verir; initialsOf Türkçe büyük harf kuralına uyar; alan hataları ilk gönderimde çıkar; işlem sürerken düğmeler devre dışıdır ve çift dokunuş tek istek üretir; hiçbir ekranda SnackBar yoktur.
- **AC-3.7** (P-3.7 · motion_test ve layout_test'i çalıştır, P-3.13 karşılaştırmasını incele): Coast(sunrise: 1) coast.png ile eşleşir, sunrise 0 farklıdır; S01 animasyonu 1500 ms'de biter ve geri dönüşte tekrar oynamaz; animasyon azaltma açıkken ilk kare son hâldir; süs simgeleri anlamsal ağaçta yoktur; taslakla karşılaştırmada yazı tipi ve sistem bileşeni dışında fark kalmaz.
- **AC-3.8** (P-3.8 · login_test'i çalıştır): Öğeler sırasıyla görünür; her AuthFailure tablodaki metni hata kutusunda gösterir; şifre yalnız invalidCredentials'ta temizlenir; şifre yenileme her sonuçta aynı bilgi notunu ve Tamam düğmesini verir.
- **AC-3.9** (P-3.9 · register_test ve account_status_test'i çalıştır): Kayıt sırası uygulanır ve işlem bitene kadar S02 açık kalır; şifre yardım metni görünür; rol talebi seçenekleri doğru değeri yazar; profil yazılamazsa da S03'e geçilir; tamamlama hali belgeyi oluşturur, hata ve süre aşımını gösterir.
- **AC-3.10** (P-3.10 · verify_email_test'i çalıştır): Doğruladım jetonu tazeler; "henüz doğrulanmadı" notu yalnız düğmeyle yapılan denetimde çıkar; sayaç (60)'tan başlar ve 60 saniyede açılır.
- **AC-3.11** (P-3.11 · profile_test ve account_status_test'i çalıştır): Rol etiketi ve baş harfler kesinleşmiş değeri gösterir; ad güncelleme onay, süre aşımı, geç onay ve bekleyen yazma metinleri doğrudur; etkin olmayan hesap yalnız açıklama ve çıkış görür; profil hatası Tekrar dene ile yeniden abone olur.
- **AC-3.12** (P-3.12 · flutter test ve npm test): Bütün testler geçer; P01 testleri, altın görüntüleri ve offline_test değişmemiştir; 53 kural testi geçer.
- **AC-3.13** (P-3.13 · Kaydı ve ekran görüntülerini incele): Analiz temiz, APK imzası projedeki anahtarla aynı, sekiz telefon senaryosunun sonucu ayrı yazılmış, taslakla farklar listelenmiş, yapılmayanlar belirtilmiş, kayıtta proje kimliği yok.
- **AC-3.14** (P-3.14 · Kaydı incele): Onay varsa yalnız Firestore kuralları yüklenmiş ve kullanıcı denemesi yazılmış; onay yoksa "yapılmadı" yazılmış.

## Kapsam Dışı

- Düğün, katalog, yönetim ve diğer başlangıç sayfaları (P04, P10, P14).
- Rol talebini onaylama ve ilk yöneticinin atanması (P14; ilk yönetici Firebase konsolundan elle atanır).
- E-posta adresini veya şifreyi uygulama içinden değiştirme, hesabı silme, Google veya telefonla giriş, çok aşamalı doğrulama.
- Android uygulama bağlantıları (deep link).
- Karanlık tema.
- Fotoğraf veya yapay zekâyla üretilmiş görsel. iOS ve web. firestore.rules değişikliği.

## Çıktılar

Planlanan yollar: `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `lib/app/app.dart`, `lib/app/bootstrap.dart`, `lib/app/coast.dart`, `lib/app/session.dart`, `lib/app/router.dart`, `lib/core/theme.dart`, `lib/features/account/domain/auth_repository.dart`, `lib/features/account/domain/profile_repository.dart`, `lib/features/account/domain/account_rules.dart`, `lib/features/account/data/`, `lib/features/account/presentation/account_controller.dart`, `lib/features/account/presentation/`, `lib/features/account/presentation/widgets/`, `android/app/src/debug/AndroidManifest.xml`, `android/app/src/debug/res/xml/network_security_config.xml`, `firebase/firebase.json`, `test/account/`, `docs/ekranlar/P03-S01.png … P03-S04.png`.

Planla birlikte kaydedilenler: `docs/ekranlar/P03-taslak.png`, `docs/ekranlar/P03-taslak.html`.

Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.
