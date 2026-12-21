# P01 — Android projesinin kurulumu

## Amaç

Boş bir uygulama dizininden, internet bağlantısı olmadan açılabilen Türkçe bir DüğünPlan başlangıç ekranı oluştur. Bu aşamanın sonunda kullanıcı uygulamanın adını ve amacını görsün.

## Bağlam ve bağımlılıklar

Hedef Android. Flutter, Dart, Android SDK ve uyumlu JDK gereklidir. Önce [çalışma kurallarını](../AGENTS.md) ve [prompt rehberini](README.md) oku. İlk aşama için harici hizmete ihtiyaç yoktur.

## Promptlar

<a id="p-11"></a>

### P-1.1 — Ortam denetimi

```text
Windows üzerinde Flutter ve Dart sürümlerini, JDK yolunu, Android SDK durumunu ve kullanılabilir cihazları kontrol et. flutter doctor -v ve flutter devices çıktılarındaki Android engellerini kişisel yolları ve cihaz seri numaralarını paylaşmadan özetle. Hazır olmayan bir bağımlılığı tamamlandı sayma.
```

<a id="p-12"></a>

### P-1.2 — Android iskeleti

```text
Flutter CLI ile Android hedefli, dugunplan adlı yeni bir proje üret. Uygulama kimliğini önce kontrol et. Önceki uygulamanın cihazdaki verileriyle karışmayacak ayrı bir kimlik kullan. flutter create --platforms=android --org com.ilgingol.yeni --project-name dugunplan dugunplan komutunu kullan. Beklenen Android kimliği com.ilgingol.yeni.dugunplan. Namespace, applicationId ve MainActivity paketinin eşleştiğini doğrula. Şablonu boş geçici bir dizinde üret. Kök README, AGENTS ve PDD belgelerini koru. Paketleri yeni pubspec.yaml üzerinden çöz. Oluşan pubspec.lock dosyasını kaydet. Android adını DüğünPlan olarak ayarla.
```

<a id="p-13"></a>

### P-1.3 — Başlangıç ekranı

```text
docs/05-ui-ux-guidelines.md belgesindeki ölçü ve renkleri uygula. Sayaç örneğini ve ona ait testi kaldır. lib/main.dart giriş noktasından lib/app/app.dart içindeki DugunPlanApp bileşenini başlat. Açık renkli Material 3 temasında DüğünPlan başlığını ve “Düğün hazırlıklarını tek yerden planla.” metnini göster. SafeArea kullan. Yazı büyüdüğünde metinler satır kırabilsin. İşlevsiz düğme veya örnek hesap ekleme.
```

<a id="p-14"></a>

### P-1.4 — Widget testi

```text
test/widget_test.dart içinde 360×800 ve 412×915 boyutlarının her birini 1,0 ve 1,3 metin ölçeğinde dene. Her durumda başlık ve açıklamayı tam metinle birer kez bul. Taşma ve framework hatası olmadığını doğrula. Her testten sonra ekran ayarlarını geri yükle.
```

<a id="p-15"></a>

### P-1.5 — Derleme ve doğrulama

```text
Dart dosyalarını biçimlendir. flutter analyze, flutter test ve flutter build apk --debug çalıştır. Üretilen APK’nın paket kimliğini kontrol et. Uygun emülatörde çevrimdışı açılışı dene. Cihaza yükleme yapılmadıysa bunu açıkça belirt. Sonuçları ve varsa sorunları çalışma kaydına yaz.
```

## Teknik gereksinimler ve iş kuralları

Başlangıç ekranı oturum veya ağ gerektirmez. Ana işlevler sonraki modüllere aittir. Şablonun ürettiği bağımlılıkları gözden geçir. Bu aşamada Firebase SDK veya eski bir uygulamaya ait yapılandırma ekleme.

## Kabul kriterleri ve test senaryoları

| Kriter | İşlem | Beklenen sonuç |
|---|---|---|
| AC-1.1 | Ortamı kontrol et | Araç sürümleri ve Android engelleri kayıtlıdır. |
| AC-1.2 | Paket kimliğini ve kilit dosyasını incele | Kimlik önceki uygulamadan ayrıdır. pub get başarılıdır. Eski PDD dosyaları aktarılmamıştır. |
| AC-1.3 | Başlangıç ekranını incele | Sayaç, yanıltıcı eylem veya ağ isteği yoktur. Belirlenen başlık ve açıklama görünür. |
| AC-1.4 | 360×800 ve 412×915 ekranlarda 1,0 ve 1,3 metin ölçeklerini dene | Dört durumda da başlık ve açıklama birer kez görünür. Taşma veya widget hatası oluşmaz. |
| AC-1.5 | Analiz, test, APK ve çevrimdışı açılışı denetle | Analiz temizdir, testler geçer, APK üretilir ve başlangıç ekranı ağsız açılır. Her sonuç ayrı belgelenir. |

## Kapsam dışı

Firebase projesi, kayıt ve giriş, roller, veritabanı, düğün işlemleri, harici görseller ve canlı yayın bu aşamada yoktur.

## Çıktılar

Planlanan yollar lib/main.dart, lib/app/app.dart, android/app/src/main/AndroidManifest.xml, android/app/build.gradle.kts, pubspec.yaml, pubspec.lock ve test/widget_test.dart. Oluşturulduklarında [rehberde](README.md) bağlantılarını ekle.
