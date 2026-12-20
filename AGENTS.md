# DüğünPlan AI talimatları
Her görevden önce docs/01-project-overview.md, 02-functional-requirements.md, 03-technical-architecture.md, 04-database-design.md, 05-ui-ux-guidelines.md, 06-authentication-authorization.md ve prompts/README.md ile ilgili güncel prompts/ dosyasını, ayrıca docs/prompts/00-master-contract.md ve varsa özgün aşama metnini oku. Bunlar bağlayıcıdır. Yeni rol, schema, route, paket, mimari, tema veya iş kuralı icat etme. Çelişki varsa dur ve değişiklik öner. Modül sınırları dışında kod değiştirme. Önce mevcut Git durumunu incele, sonra kodla; mevcut çalışan kodu koru. Testleri gerçekten çalıştır ve sonuçlarını kaydet. Yetkilendirme yalnız UI değil backend rules. Gerçek kişisel veri ve secret commit etme. Deploy, ücretli servis veya push için kullanıcı onayı. docs/execution-log.md ve traceability matrix her aşamada güncellenir.

## PDD çalışma sırası

1. Özellik, hata düzeltmesi ve arayüz değişikliği için önce gereksinimi, etkilenen rolleri, ekranları ve mevcut davranışı incele.
2. İlgili prompts/ Markdown dosyasını Amaç, Bağlam, Promptlar, Kabul Kriterleri, Kapsam Dışı ve Çıktılar düzeninde oluştur veya güncelle. Yeni UI serisi açma. Örneğin ana sayfa P05 altında kalır. Tasarım değişirse önce docs/05-ui-ux-guidelines.md ile uyumu sağla.
3. Her sorumluluğa tek P-x.y, her ölçülebilir beklentiye AC-x.y ver. Mevcut kimlikleri başka anlamla kullanma. Talebi ve kabul kriterlerini koddan önce proje içinde kaydet. docs/prompts özgün arşivini yeniden yazma.
4. Kaydedilmiş promptu referans alarak yalnız ilgili kodu değiştir. Kaynakta P-x.y, testlerde ilgili AC-x.y bağlantısını koru. Gereksinim ve test arasındaki ilişkiyi belirt.
5. Değişiklikleri incele. Önceki işlevleri, yetki sınırlarını, boş ve hatalı durumları ve etkilenen ekranların farklı boyutlarını kontrol et.
6. flutter analyze ve flutter test çalıştır. İlgili Firestore emülatör ve cihaz senaryolarını da dene.
7. Gerçek komut, sonuç ve engelleri docs/execution-log.md dosyasına kaydet. PASS, FAIL ve NOT RUN sonuçlarını ayır. prompts/README.md, docs/traceability.md, modül belgesi ve gerekli ana belgeleri güncelle. Sonradan düzenlenen eşleştirmeyi geçmiş bir komut, tarih, sonuç veya commit gibi gösterme.
8. Uygun bir commit mesajı öner. Kullanıcı istemeden commit, push, yayın veya sonraki aşamaya geçiş yapma.

## İster takibi
Her aşamada docs/07-requirements-checklist.md dosyasını incele. Durum değiştiğinde ilgili gereksinim ve kanıt bağlantısını doğrulanmış sonuçlarla güncelle.
