# DüğünPlan · PDD rehberi

Önce [çalışma kurallarını](../AGENTS.md) oku. Aşağıdaki bağlantılardan görevi aç. Kabul kriterlerini kontrol etmeden bir sonraki modüle geçme.

P03'ten itibaren modül dosyaları dersin örnek projesindeki şablonla yazılır: başta **Amaç** ve **Bağlam**, prompt metinlerinde her satırda bir kural, maddeli **Kabul Kriterleri**, **Kapsam Dışı** ve **Çıktılar**. P01 ve P02 kaydedildikleri biçimde kalır; içerikleri aynı bölümleri taşır.

| Prompt | Amaç | Dosya | Koleksiyon | Kriter | Test | Durum |
|---|---|---|---|---|---|---|
| [P-1.1](01-kurulum.md#p-11) | Ortam kontrolü | [docs/calisma-kaydi.md](../docs/calisma-kaydi.md) | Yok | AC-1.1 | Araç denetimi | Kontrol edildi |
| [P-1.2](01-kurulum.md#p-12) | Android iskeleti | [android/app/build.gradle.kts](../android/app/build.gradle.kts), [pubspec.yaml](../pubspec.yaml) | Yok | AC-1.2 | Paket ve bağımlılık kontrolü | Doğrulandı |
| [P-1.3](01-kurulum.md#p-13) | Türkçe açılış ekranı | [lib/main.dart](../lib/main.dart), [lib/app/app.dart](../lib/app/app.dart) | Yok | AC-1.3 | [test/widget_test.dart](../test/widget_test.dart) | Önizlendi |
| [P-1.4](01-kurulum.md#p-14) | Widget testi | [test/widget_test.dart](../test/widget_test.dart) | Yok | AC-1.4 | Dört ekran ayarı | 4/4 geçti |
| [P-1.5](01-kurulum.md#p-15) | Derleme ve doğrulama | [docs/calisma-kaydi.md](../docs/calisma-kaydi.md) | Yok | AC-1.5 | Analiz, widget ve cihaz | APK doğrulandı. A32 çevrimdışı açılış testi geçti (manuel) |
| [P-1.6](01-kurulum.md#p-16) | Kıyı çizimi ve tipografi | [lib/app/coast.dart](../lib/app/coast.dart) | Yok | AC-1.6 | [Önizleme](../docs/ekranlar/P01.png) | Dört görünüm incelendi |
| [P-1.7](01-kurulum.md#p-17) | Çizim geometrisi | [Çizici](../lib/app/coast.dart) ve [yerleşim](../lib/app/app.dart) | Yok | AC-1.7 | [Referans](../test/goldens/coast.png) | İki projede eşleşti |
| [P-1.8](01-kurulum.md#p-18) | Android simgesi ve ilk kare | [Simge](../android/app/src/main/res/drawable/dugunplan.xml) ve [zemin](../android/app/src/main/res/drawable/launch_background.xml) | Yok | AC-1.8 | [Kaynak testi](../test/visual_test.dart) | Geçti |
| [P-1.9](01-kurulum.md#p-19) | Erişilebilirlik ve görünüm | [Ekran](../lib/app/app.dart) | Yok | AC-1.9 | [Görsel testler](../test/visual_test.dart) | Geçti |
| [P-1.10](01-kurulum.md#p-110) | Cihaz ve ikinci uygulama | [Giriş noktası](../lib/main.dart) | Yok | AC-1.10 | [Kayıt](../docs/calisma-kaydi.md#yeniden-uretim) | A32 manuel çevrimdışı açılış testi geçti. İkinci projede ilk 12 test geçti |
| [P-1.10.1](01-kurulum.md#ag-kontrolu) | Yerel bağlantı denetimi | [Giriş noktası](../lib/main.dart) | Yok | AC-1.10.1 | [Ağ testi](../test/offline_test.dart) | Geçti |
| [P-1.11](01-kurulum.md#p-111) | Ekran sınırları | [Açılış](../lib/app/app.dart) | Yok | AC-1.11 | [Yerleşim](../test/visual_test.dart) | 5/5 geçti |
| [P-1.12](01-kurulum.md#p-112) | Simge karşılaştırması | [Simge](../android/app/src/main/res/drawable/dugunplan.xml) | Yok | AC-1.12 | [Simge](../test/launcher_test.dart) | Referans eşleşti, renk farkı yakalandı |
| [P-1.13](01-kurulum.md#p-113) | Temiz kurulum | [Akış](../docs/02-functional-requirements.md), [veri](../docs/04-database-design.md) | Yok | AC-1.13 | [Kayıt](../docs/calisma-kaydi.md) | Analiz temiz, 18/18, APK başarılı |
| [P-1.14](01-kurulum.md#p-114) | Kör yeniden üretim | Geçici kopya | Yok | AC-1.14 | [Sonuç](../docs/calisma-kaydi.md#p-114-sonuc) | Asıl 18/18 geçti, referanslar birebir |
| [P-2.1](02-firebase-veri.md#p-21) | Ortam ve konsol adımları | Çalışma kaydı | Yok | AC-2.1 | Araç ve konsol denetimi | Sürümler ve konsol adımları kayıtlı |
| [P-2.2](02-firebase-veri.md#p-22) | Firebase paketleri | pubspec.yaml, Gradle | Yok | AC-2.2 | Paket ve kilit kontrolü | Paketler ve Gradle eklentisi eklendi |
| [P-2.3](02-firebase-veri.md#p-23) | Firebase başlatma | lib/app/bootstrap.dart | Yok | AC-2.4 | Açılış testleri | Açılış beklemiyor, testler geçti |
| [P-2.4](02-firebase-veri.md#p-24) | Klasör yapısı | lib/core, lib/features, firebase/ | Yok | AC-2.3 | Temiz kopya | Temiz kopya analizi temiz |
| [P-2.5](02-firebase-veri.md#p-25) | Ortak değer kuralları | lib/core/model/ | Tümü | AC-2.5 | test/models/ | Değer testleri geçti |
| [P-2.6](02-firebase-veri.md#p-26) | 15 model | lib/features/*/domain/ | 15 koleksiyon | AC-2.6 | test/models/ | 15 model, testler geçti |
| [P-2.7](02-firebase-veri.md#p-27) | Temel güvenlik kuralları | firebase/firestore.rules | users, diğerleri kapalı | AC-2.7 | firebase/tests/ | Kural testleri 53/53 |
| [P-2.8](02-firebase-veri.md#p-28) | Model ve kural testleri | test/models/, firebase/tests/ | 15 koleksiyon | AC-2.5, AC-2.6, AC-2.7 | Dart ve emülatör | Dart 414/414, kural 53/53 |
| [P-2.9](02-firebase-veri.md#p-29) | Doğrulama ve kayıt | Çalışma kaydı | Yok | AC-2.8, AC-2.9 | Analiz, test, APK, cihaz | APK başarılı, A32 çevrimiçi açıldı, çevrimdışını kullanıcı doğruladı |
| [P-2.10](02-firebase-veri.md#p-210) | Kendi profili ve rol talebi | firebase/firestore.rules | users | AC-2.10 | firebase/tests/ | Kural testleri geçti |
| [P-2.11](02-firebase-veri.md#p-211) | Tutar sınırı ve bekleyen yazma | lib/core/model/, docs/03 | Tutarlı koleksiyonlar | AC-2.11 | test/models/ | Tutar sınırı testleri geçti |
| [P-2.12](02-firebase-veri.md#p-212) | Ek ortam ve kural testleri | firebase/tests/, test/models/ | users | AC-2.12 | Dart ve emülatör | Emülatör ve ek testler geçti |
| [P-2.13](02-firebase-veri.md#p-213) | Projeye özel hata ayıklama imzası | android/app/build.gradle.kts, android/keystore/ (Git dışı) | Yok | AC-2.13 | İmza parmak izi ve cihaz kurulumu | İmza eşleşti, A32 üzerine kurulum başarılı |
| [P-2.14](02-firebase-veri.md#p-214) | Araç sürümü, test komutu ve kayıt düzeltmesi | firebase/package.json, prompts/README.md, çalışma kaydı | Yok | AC-2.14 | npm test, rehber ve kayıt karşılaştırması | Kural 53/53, rehber ve kayıt düzeltildi |
| [P-2.15](02-firebase-veri.md#p-215) | P02 kör yeniden üretimi | Geçici kopya | Yok | AC-2.15 | [Sonuç](../docs/calisma-kaydi.md#p-215-sonuc) | Kural 52/53 ve 53/53; asıl Dart testleri adlar yüzünden derlenmedi; 9 eksik bulundu |
| [P-2.16](02-firebase-veri.md#p-216) | Kör denemenin gösterdiği belirsizlikler | docs/04, analysis_options.yaml, test/android_signing_test.dart | Tümü | AC-2.16 | node_modules ile analiz, testler | node_modules ile analiz temiz, 420/420, kural 53/53 |
| [P-2.17](02-firebase-veri.md#p-217) | İlan kimliği biçiminin denetlenmesi | lib/core/model/values.dart, catalog, quotes, bookings | venues, vendor_services, quotes, bookings | AC-2.17 | test/models/ | İlan kimliği testleri geçti |
| [P-3.1](03-hesap.md#p-31) | Hesap paketleri | [pubspec.yaml](../pubspec.yaml), [pubspec.lock](../pubspec.lock) | Yok | AC-3.1 | Paket ve kilit kontrolü | firebase_auth 7.2.0, flutter_riverpod 3.5.0, go_router 18.2.1 |
| [P-3.2](03-hesap.md#p-32) | Uygulama kabuğu ve açılış durumları | [lib/app/app.dart](../lib/app/app.dart), [lib/app/bootstrap.dart](../lib/app/bootstrap.dart) | Yok | AC-3.2 | [app_shell_test](../test/account/app_shell_test.dart), P01 testleri | Geçti |
| [P-3.3](03-hesap.md#p-33) | Emülatöre bağlanan hata ayıklama derlemesi | [lib/app/bootstrap.dart](../lib/app/bootstrap.dart), [ağ ayarı](../android/app/src/debug/res/xml/network_security_config.xml), [firebase/firebase.json](../firebase/firebase.json) | Yok | AC-3.3 | Ayar incelemesi, telefon | A32 emülatöre bağlandı |
| [P-3.4](03-hesap.md#p-34) | Depo arayüzleri ve Firebase uygulamaları | [auth_repository](../lib/features/account/domain/auth_repository.dart), [Firebase depoları](../lib/features/account/data/firebase_auth_repository.dart) | users | AC-3.4 | [failure_mapping_test](../test/account/failure_mapping_test.dart), [source_rules_test](../test/account/source_rules_test.dart) | Geçti |
| [P-3.5](03-hesap.md#p-35) | Oturum durumu, hesap işlemleri ve yönlendirme | [lib/app/session.dart](../lib/app/session.dart), [lib/app/router.dart](../lib/app/router.dart), [account_controller](../lib/features/account/presentation/account_controller.dart) | users | AC-3.5 | [session_test](../test/account/session_test.dart), [router_test](../test/account/router_test.dart) | Geçti |
| [P-3.6](03-hesap.md#p-36) | Form kuralları, ortak düzen ve mesajlar | [account_rules](../lib/features/account/domain/account_rules.dart) | Yok | AC-3.6 | [account_rules_test](../test/account/account_rules_test.dart), ekran testleri | Geçti |
| [P-3.7](03-hesap.md#p-37) | Görsel tasarım ve animasyon ([taslak](../docs/ekranlar/P03-taslak.png)) | [lib/core/theme.dart](../lib/core/theme.dart), [lib/app/coast.dart](../lib/app/coast.dart), [ortak parçalar](../lib/features/account/presentation/widgets/account_widgets.dart) | Yok | AC-3.7 | [motion_test](../test/account/motion_test.dart), [layout_test](../test/account/layout_test.dart) | Geçti; telefonda video ile doğrulandı |
| [P-3.8](03-hesap.md#p-38) | S01 Giriş | [login_screen](../lib/features/account/presentation/login_screen.dart) | Yok | AC-3.8 | [login_test](../test/account/login_test.dart) | Geçti ([görüntü](../docs/ekranlar/P03-S01.png)) |
| [P-3.9](03-hesap.md#p-39) | S02 Kayıt ve profil tamamlama | [register_screen](../lib/features/account/presentation/register_screen.dart) | users | AC-3.9 | [register_test](../test/account/register_test.dart) | Geçti ([görüntü](../docs/ekranlar/P03-S02.png)) |
| [P-3.10](03-hesap.md#p-310) | S03 E-posta doğrulama | [verify_email_screen](../lib/features/account/presentation/verify_email_screen.dart) | Yok | AC-3.10 | [verify_email_test](../test/account/verify_email_test.dart) | Geçti ([görüntü](../docs/ekranlar/P03-S03.png)) |
| [P-3.11](03-hesap.md#p-311) | S04 Profil ve durum görünümleri | [profile_screen](../lib/features/account/presentation/profile_screen.dart), [account_status_view](../lib/features/account/presentation/account_status_view.dart) | users | AC-3.11 | [profile_test](../test/account/profile_test.dart), [account_status_test](../test/account/account_status_test.dart) | Geçti ([görüntü](../docs/ekranlar/P03-S04.png)) |
| [P-3.12](03-hesap.md#p-312) | Testler | [test/account/](../test/account/fakes.dart) | users | AC-3.12 | flutter test, npm test | 559/559 ve 53/53 geçti |
| [P-3.13](03-hesap.md#p-313) | Doğrulama ve kayıt | [Çalışma kaydı](../docs/calisma-kaydi.md#p03-sonuc), docs/ekranlar/ | Yok | AC-3.13 | Analiz, test, APK, telefon | Senaryolar geçti; 6. senaryo uçak moduyla doğrulandı, 8'deki animasyon kapalı denemeyi kullanıcı bildirdi; 3 cihaz hatası düzeltildi |
| [P-3.14](03-hesap.md#p-314) | Canlı kurallar ve kendi hesabıyla deneme (onaya bağlı) | [firebase/firestore.rules](../firebase/firestore.rules) | users | AC-3.14 | Kullanıcı denemesi | [Kurallar yüklendi](../docs/calisma-kaydi.md#p-314-sonuc); kullanıcı kendi hesabıyla kayıt oldu, doğruladı, S04 açıldı |
| [P-4.1](04-dugun.md#p-41) | Paylaşım paketi | pubspec.yaml, pubspec.lock | Yok | AC-4.1 | Paket ve kilit kontrolü | share_plus 13.3.1 |
| [P-4.2](04-dugun.md#p-42) | Organizatör alanları ve 16. koleksiyon | lib/core/firebase/collections.dart, lib/core/model/values.dart, lib/features/events/domain/ | events, organizer_codes | AC-4.2 | test/models/ | Model testleri geçti; 16 koleksiyon |
| [P-4.3](04-dugun.md#p-43) | events ve organizer_codes kuralları | firebase/firestore.rules | events, organizer_codes | AC-4.3 | firebase/tests/ | Kural testleri 101/101 |
| [P-4.4](04-dugun.md#p-44) | Tarih, mevsim, kod ve form kuralları | lib/features/events/domain/event_rules.dart | Yok | AC-4.4 | test/events/event_rules_test.dart | Geçti |
| [P-4.5](04-dugun.md#p-45) | Depo arayüzleri, sağlayıcılar ve Firestore uygulamaları | lib/features/events/domain/, lib/features/events/data/, lib/app/session.dart | events, organizer_codes | AC-4.5 | test/events/failure_mapping_test.dart, test/account/source_rules_test.dart | Geçti |
| [P-4.6](04-dugun.md#p-46) | Role göre yönlendirme, başlangıç sayfaları ve düğün sayfası | lib/app/router.dart, lib/features/account/presentation/profile_screen.dart, lib/features/events/presentation/event_screen.dart | events | AC-4.6 | test/events/router_test.dart, test/account/router_test.dart, test/events/event_screen_test.dart | Geçti; rol değişimi telefonda da görüldü |
| [P-4.7](04-dugun.md#p-47) | Görsel tasarım ve kapak çizimi ([taslak](../docs/ekranlar/P04-taslak.png), [kapak](../docs/ekranlar/P04-kapak.js)) | lib/core/theme.dart, lib/features/account/presentation/widgets/account_widgets.dart, lib/features/events/presentation/widgets/ | Yok | AC-4.7 | test/events/cover_test.dart, layout_test.dart, motion_test.dart | Geçti; kapak altın görüntüleri eşleşti, kesik çizgi hatası telefonda bulundu ve düzeltildi |
| [P-4.8](04-dugun.md#p-48) | S05 Düğünlerim | lib/features/events/presentation/events_screen.dart | events | AC-4.8 | test/events/events_screen_test.dart | Geçti ([görüntü](../docs/ekranlar/P04-S05.png)) |
| [P-4.9](04-dugun.md#p-49) | S06 Yeni düğün | lib/features/events/presentation/event_form_screen.dart | events | AC-4.9 | test/events/event_form_test.dart | Geçti ([görüntü](../docs/ekranlar/P04-S06-yeni.png)) |
| [P-4.10](04-dugun.md#p-410) | S06 Düğün ayarları ve organizatör ataması | lib/features/events/presentation/event_settings_view.dart | events, organizer_codes | AC-4.10 | test/events/event_settings_test.dart | Geçti ([görüntü](../docs/ekranlar/P04-S06.png)) |
| [P-4.11](04-dugun.md#p-411) | S21 Organizatör paneli ve düğün bilgileri | lib/features/events/presentation/organizer_panel_screen.dart, event_info_view.dart | events, organizer_codes | AC-4.11 | test/events/organizer_panel_test.dart, event_info_test.dart | Geçti ([görüntü](../docs/ekranlar/P04-S21.png)) |
| [P-4.12](04-dugun.md#p-412) | Testler | test/events/, test/models/, test/account/ (P-4.12'de sayılanlar), firebase/tests/ | events, organizer_codes | AC-4.12 | flutter test, npm test | 821/821 ve 101/101 geçti |
| [P-4.13](04-dugun.md#p-413) | Doğrulama ve kayıt | Çalışma kaydı, docs/ekranlar/ | Yok | AC-4.13 | Analiz, test, APK, telefon | [Sonuç](../docs/calisma-kaydi.md#p04-sonuc): 11 senaryo telefonda geçti (8 tek telefonla REST isteğiyle, 10 uygulama yeniden açılarak); 12'yi kullanıcı bildirdi; 1 görünüm hatası düzeltildi |
| [P-4.14](04-dugun.md#p-414) | Canlı kurallar ve kendi hesaplarıyla deneme (onaya bağlı) | firebase/firestore.rules | events, organizer_codes | AC-4.14 | Kullanıcı denemesi | [Kurallar yüklendi](../docs/calisma-kaydi.md#p-414-sonuc); kullanıcı kendi çift hesabıyla düğün oluşturdu ve onayladı |

## Yöntem

Önce [gereksinimleri](../docs/02-functional-requirements.md) ve [veri ilişkilerini](../docs/04-database-design.md) incele. Modülün amacı ve bağlamıyla birlikte bir seferde tek numaralı promptu uygula. Kapsamı değiştirirken önce kriteri ve promptu güncelle. Planı yerelde ayrı kaydet. GitHub gönderimi inceleme ve açık kullanıcı onayından sonra yapılır. Ardından uygulama, kod incelemesi, analiz ve testleri tamamla. [Çalışma kaydına](../docs/calisma-kaydi.md) kullanılan promptu, gerçek çıktıyı, açık sorunları ve dayanak commit’i işle.

## Sonraki modüller

P02 yeni Firebase ve veri modeli, P03 hesap, P04 düğün ve organizatör, P05 özet, P06 bütçe, P07 davetliler, P08 masa, P09 görevler, P10 katalog, P11 teklif, P12 rezervasyon, P13 ödeme ve yorum, P14 yönetim, P15 bütünleşik test ve teslim. Her modülün ayrıntılı promptu o modül başlamadan yazılır.

[Android bildirimi](../android/app/src/main/AndroidManifest.xml) · [Bağımlılık kilidi](../pubspec.lock)
