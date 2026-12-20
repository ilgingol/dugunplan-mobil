# P03 — Kimlik Doğrulama ve Profil

[FR01](../02-functional-requirements.md) · [Promptlar](../../prompts/03-authentication.md) · [Doğrulama günlüğü](../execution-log.md)

## Ekranlar ve veri akışı

S01 giriş ve parola sıfırlama, S02 kayıt, S17 doğrulama ve S16 profil işlemlerini kapsar. Firebase Authentication oturumu Riverpod üzerinden GoRouter yönlendirmesini belirler. Doğrulanmış oturum kendi UID’siyle profil akışını izler. Bekleyen yerel değişiklikler sunucu onayı sayılmaz.

## Kullanıcı işlemleri

| İşlem | Yerel Firestore kuralı ve ekran davranışı |
|---|---|
| Oluşturma | Kendi UID’si ve oturum e-postasıyla, aktif çift olarak kayıt. Doğrulama öncesinde de oluşturulabilir. Eksik kayıt doğrulamadan sonra tamamlanabilir. |
| Okuma | Doğrulanmış kullanıcı kendi aktif profilini okuyabilir. Eksik belge formu açar. Erişim kaybında profil gizlenir, tekrar deneme ve çıkış sunulur. |
| Düzenleme | Yalnızca ad ve sunucu güncelleme zamanı değişebilir. Ad kırpılır ve 1–120 karakter olmalıdır. |
| Listeleme ve silme | Kapalı. Diğer kullanıcıların belgelerine erişim kapalı. |

[Model](../../lib/features/auth/domain/users.dart) içindeki role etkin yetkiyi, desiredRole talebi belirtir. Organizatör ve tedarikçi talepleri yetki vermez. Yönetici talep edilemez. Çıkışta oturuma bağlı dinleyiciler kapatılır.

## Bağımlılıklar ve doğrulama

P01 yönlendirmesi, P02 veri dönüşümleri ve mevcut Firebase bağlantısı kullanılır. Yeni paket, rota veya koleksiyon yoktur. [Flutter testleri](../../test/auth_test.dart) sahte hesap ve depo ile çalışır. [Erişim testleri](../../rules-tests/deny.test.mjs) yalnızca yerel Firestore emülatörüne bağlanır. Canlı kurallar bu aşamada yayımlanmaz.
