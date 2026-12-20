# P01 — Temel proje
## Kod geliştirme promptu
DüğünPlan'ın P01 modülünü geliştir. Önce AGENTS.md, docs/prompts/00-master-contract.md ve docs/01-project-overview.md, 02-functional-requirements.md, 03-technical-architecture.md, 04-database-design.md, 05-ui-ux-guidelines.md, 06-authentication-authorization.md dosyalarının tamamını oku; içerikleri bağlayıcıdır. Önkoşul P00: tamamlanma kanıtı execution log ve mevcut testlerle doğrulanmalı. 
## Uygulama işi ve iş kuralları
Mevcut repo korunarak Flutter Android scaffold. Paketler ve klasörler teknik mimariyle aynı. AGENTS.md, README, app bootstrap, theme, reusable DP widgets ve GoRouter shell. Placeholder routes açıkça geliştirme aşaması olarak işaretli. Test: theme, navigation shell, flutter analyze/test, debug APK.
## Sınırlar
Sadece bu modül ve gerekli ortak DI/route/rules/index düzenlemeleri. Yeni veri alanı veya mimari icat etme. UI -> ViewModel -> domain repository -> data/service -> Firestore. Role/ownership backend doğrulaması. Türkçe UI ve ortak theme; loading/error/empty, validasyon, retry ve submit lock. Modülün gerçek backend entegrasyonu; mock yalnız testte.
## Kabul kriteri
Belirtilen testlerin her biri yazılmış ve çalıştırılmış olmalı. Yetkisiz direct Firestore writes reddedilmeli; başarılı işlem UI stream'e yansımalı. dart format, flutter analyze, flutter test, ilgili emulator rules testleri. Başarısız/çalıştırılamayan test varsa açıkça belirt.
## Teslim
Kod dosyaları + testler + ilgili docs/modules/01-project-setup.md (amaç, model, ekran davranışı, CRUD, RBAC, validasyon, veri akışı, bağımlılık, test sonuçları). docs/traceability.md ve execution-log.md güncelle; commit öner, otomatik push/deploy veya sonraki aşama yok.
