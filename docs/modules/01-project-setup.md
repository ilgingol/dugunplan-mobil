# P01 • Uygulama başlangıcı

**Amaç** Oturum kaynağına yeniden bağlanabilen, rol modülleri açılmadan güvenli gezinme sağlayan Android başlangıcı.

**Kaynaklar** P01 arşivinden main, bootstrap ve GoRouter iskeleti alındı. P15’ten hesap, profil deposu, mevcut oturum akışları, tema, yazı tipi ve fotoğraflar taşındı. Önceki prompt kimlikleri korunur.

**Davranış** Kimlik akışı yüklenirken işaret gösterilir. Hata durumunda ham istisna kullanıcıya gösterilmez. Tekrar deneme identityProvider'ı yeniler. Kayıt ve oturum işlemleri mevcut Firebase servislerini kullanır. Yeni koleksiyon, kural, rota veya yetki eklenmedi.

**Kontroller** [P-1.7 ve P-1.8](../../prompts/01-project-setup.md) · [Testler](../../test/widget_test.dart) · [Sonuçlar](../execution-log.md)
