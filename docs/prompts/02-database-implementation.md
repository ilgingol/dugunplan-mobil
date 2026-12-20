# P02 — Firebase ve 15 model
## Kod geliştirme promptu
DüğünPlan'ın P02 modülünü geliştir. Önce AGENTS.md, docs/prompts/00-master-contract.md ve docs/01-project-overview.md, 02-functional-requirements.md, 03-technical-architecture.md, 04-database-design.md, 05-ui-ux-guidelines.md, 06-authentication-authorization.md dosyalarının tamamını oku; içerikleri bağlayıcıdır. Önkoşul P01: tamamlanma kanıtı execution log ve mevcut testlerle doğrulanmalı. 
## Uygulama işi ve iş kuralları
FlutterFire mevcut gerçek Firebase project ID, uydurma yok. Yetki yoksa kullanıcıya yalnız gerekli manuel setup. Firebase core, Auth, Firestore initialization, emulator host switch. Tüm 15 model DTO + abstract repositories; constants, firebase.json, firestore.rules deny all, indexes, unit test roundtrip/invalid types; emulator test harness. No open rules.
## Sınırlar
Sadece bu modül ve gerekli ortak DI/route/rules/index düzenlemeleri. Yeni veri alanı veya mimari icat etme. UI -> ViewModel -> domain repository -> data/service -> Firestore. Role/ownership backend doğrulaması. Türkçe UI ve ortak theme; loading/error/empty, validasyon, retry ve submit lock. Modülün gerçek backend entegrasyonu; mock yalnız testte.
## Kabul kriteri
Belirtilen testlerin her biri yazılmış ve çalıştırılmış olmalı. Yetkisiz direct Firestore writes reddedilmeli; başarılı işlem UI stream'e yansımalı. dart format, flutter analyze, flutter test, ilgili emulator rules testleri. Başarısız/çalıştırılamayan test varsa açıkça belirt.
## Teslim
Kod dosyaları + testler + ilgili docs/modules/02-database-implementation.md (amaç, model, ekran davranışı, CRUD, RBAC, validasyon, veri akışı, bağımlılık, test sonuçları). docs/traceability.md ve execution-log.md güncelle; commit öner, otomatik push/deploy veya sonraki aşama yok.
