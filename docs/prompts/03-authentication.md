# P03 — FR01 S01 S02 S16 S17
## Kod geliştirme promptu
DüğünPlan'ın P03 modülünü geliştir. Önce AGENTS.md, docs/prompts/00-master-contract.md ve docs/01-project-overview.md, 02-functional-requirements.md, 03-technical-architecture.md, 04-database-design.md, 05-ui-ux-guidelines.md, 06-authentication-authorization.md dosyalarının tamamını oku; içerikleri bağlayıcıdır. Önkoşul P02: tamamlanma kanıtı execution log ve mevcut testlerle doğrulanmalı. 
## Uygulama işi ve iş kuralları
Login/register/reset/verify/logout, recovery for missing users doc, desiredRole separate actual couple. ViewModel and repositories, session state and route guards. User field whitelists, self-only minimal create, self displayName update. Tests invalid credentials, unverified, inactive, role escalation, restore, logout.
## Sınırlar
Sadece bu modül ve gerekli ortak DI/route/rules/index düzenlemeleri. Yeni veri alanı veya mimari icat etme. UI -> ViewModel -> domain repository -> data/service -> Firestore. Role/ownership backend doğrulaması. Türkçe UI ve ortak theme; loading/error/empty, validasyon, retry ve submit lock. Modülün gerçek backend entegrasyonu; mock yalnız testte.
## Kabul kriteri
Belirtilen testlerin her biri yazılmış ve çalıştırılmış olmalı. Yetkisiz direct Firestore writes reddedilmeli; başarılı işlem UI stream'e yansımalı. dart format, flutter analyze, flutter test, ilgili emulator rules testleri. Başarısız/çalıştırılamayan test varsa açıkça belirt.
## Teslim
Kod dosyaları + testler + ilgili docs/modules/03-authentication.md (amaç, model, ekran davranışı, CRUD, RBAC, validasyon, veri akışı, bağımlılık, test sonuçları). docs/traceability.md ve execution-log.md güncelle; commit öner, otomatik push/deploy veya sonraki aşama yok.
