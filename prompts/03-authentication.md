# 03 — Kimlik Doğrulama ve Profil

[Modül promptu](../docs/prompts/03-authentication.md) · [Uygulama kaydı](../docs/modules/03-authentication.md)

## Amaç

Hesap doğrulamasını ve profile göre erişimi yönet.

## Bağlam

FR01 S01 S02 S16 S17 · P01, P02 ve yetki matrisi. Firestore kapsamı — users. [Ortak kurallar](README.md#ortak-bağlam) geçerlidir.

## Promptlar

### P-3.1 — Oturum

```text
E-posta ve şifreyle giriş, sıfırlama ve doğrulama ekranlarını bağla. Hatalı girişte formu açık tut.
```

### P-3.2 — Profil

```text
Yeni profili couple olarak kaydet. desiredRole talebini ayrı tut. Eksik profili tamamlat ve ad düzenlemeyi sınırla.
```

### P-3.3 — Çıkış

```text
Profil ve oturum akışlarını izle. Çıkışta özel verileri ekrandan kaldır. Organizatörden çıkıp başka hesapla girişi cihazda denetle.
```

### P-3.4 — Çıkış sırasında veri akışlarını kapatma

20.12.2026 · Uygulama öncesi düzeltme talimatı

```text
Firestore sorgu ve belge dinleyicilerini Firebase uygulamasına göre ayır. Çıkıştan önce bekleyen iptalleri tamamla. Geçişte yeni okumaları başlatma. Çıkış başarısızsa etkin oturumun okumalarını geri getir. Geçerli oturumdaki izin hatalarını gizleme.
```

### P-3.5 — Hesap ekranları (uygulama öncesi)

```text
Fotoğraflı giriş, kayıt ve doğrulama ile profil baş harflerini tasarla. Firebase, erişim ve veri modelini koru.
```

### P-3.6 — Giriş

```text
Formu fotoğrafla birleştir. Şifreyi gösterme ve gizleme düğmesini ekle. Onaylı üç ekranı esas al. Veri modelini, rotaları ve yetkileri koru.
```

### P-3.7 — Rol talebi

```text
Kayıtta çift, organizatör ve tedarikçi kartları sun. Onaylı üç ekranı esas al. Veri modelini, rotaları ve yetkileri koru.
```

### P-3.8 — Profil gizliliği ve erişilebilirlik

```text
Profil ekranını doğrulanmış oturuma bağla. Kimlik uyuşmazlığında ve pasif hesapta ad, baş harf ve düzenleme alanını gizle. Erişim hatasında tekrar deneme ve çıkış sun. Büyük yazı ve klavyede formu kaydırılabilir tut. Dört gerçek rolü göster, yeni panel açma.
```

## Kabul Kriterleri

- **AC-3.1** Hatalı giriş oturum oluşturmaz, doğrulanmamış kullanıcı doğrulama ekranına gider.
  - Kontrol — [auth_test.dart](../test/auth_test.dart), [widget_test.dart](../test/widget_test.dart).
- **AC-3.2** Admin talep edilemez ve tedarikçi talebi otomatik yetki sağlamaz.
  - Kontrol — [auth_test.dart](../test/auth_test.dart), “Sahte e-posta, fazladan alan, rol yükseltme ve başka kullanıcı”, “İstenen rol aktif yetki vermez / ”.
- **AC-3.3** Giriş ekranına dönülür, eski oturumdan yakalanmamış izin hatası gelmez.
  - Kontrol — [auth_test.dart](../test/auth_test.dart), [cihaz test durumu](../docs/execution-log.md).

- **AC-3.4** Dinleyici iptali bitmeden signOut çalışmaz. Başarısız çıkışta veri akışı geri gelir. Başarılı çıkışta eski dinleyici yeni hesaba veri taşımaz.

- **AC-3.5** Klavye açıkken giriş kaydırılır, doğrulama, kayıt ve çıkış işlemleri korunur.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).

- **AC-3.6** Şifre başlangıçta gizli kalır. Görünürlük geçişinde değer kaybolmaz.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).

- **AC-3.7** İlk seçim çift olur. Diğer kartlar yalnız talebi değiştirir. Yönetici seçilemez.
  - Kontrol — [widget_test.dart](../test/widget_test.dart).

- **AC-3.8** Pasif veya farklı hesaba ait bilgiler görünmez. Dört rol doğru etiketlenir. 360×800 ve 412×915 boyutlarında büyük yazı ve klavyede kaydet düğmesine erişilir. Hata sonrası yeniden okuma çalışır.

## Kapsam Dışı

Kayıt formundan yönetici yetkisi verme.

## Çıktılar

- [`lib/app/router.dart`](../lib/app/router.dart)
- [`lib/app/session.dart`](../lib/app/session.dart)
- [`lib/features/auth/data/firebase_account.dart`](../lib/features/auth/data/firebase_account.dart)
- [`lib/features/auth/data/firebase_profiles.dart`](../lib/features/auth/data/firebase_profiles.dart)
- [`lib/features/auth/data/users_dto.dart`](../lib/features/auth/data/users_dto.dart)
- [`lib/features/auth/domain/account.dart`](../lib/features/auth/domain/account.dart)
- [`lib/features/auth/domain/users.dart`](../lib/features/auth/domain/users.dart)
- [`lib/features/auth/presentation/account_page.dart`](../lib/features/auth/presentation/account_page.dart)
- [`lib/features/profile/presentation/profile_page.dart`](../lib/features/profile/presentation/profile_page.dart)

Doğrulama araçları — [auth_test.dart](../test/auth_test.dart), [widget_test.dart](../test/widget_test.dart), [deny.test.mjs](../rules-tests/deny.test.mjs).

[Oturum akışları](../lib/core/data/session_streams.dart) · [Firestore okuma katmanı](../lib/core/data/firestore_records.dart) · [Birim testleri](../test/session_streams_test.dart)
