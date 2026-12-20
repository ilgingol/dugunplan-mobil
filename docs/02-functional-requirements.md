# Fonksiyonel gereksinimler ve route
FR01 auth: S01 /login S02 /register S16 /profile S17 /verify-email. Email/password, reset, verify, signout. Her yeni kayıt gerçek role couple; desiredRole couple/vendor/organizer. Admin onayı.
FR02 events: S03 /home dashboard, S04 /events/edit/:id (new). Owner create/edit/archive, organizer UID atama, dateKey immutable. S14 /organizer atanmış event listesi. Admin organizer rolü onaylar.
FR03 dashboard: gerçek toplam bütçe, gider, RSVP, görev, rezervasyon, tarih geri sayımı; event seçimi, boş durum.
FR04 S05 /events/:id/budget: kategori limitleri ve gider CRUD, kalan tutar, aşım uyarısı.
FR05 S06 /events/:id/guests ve S07 /events/:id/guests/edit/:guestId: CRUD ve RSVP pending/accepted/declined. RSVP elle işlenir, dış davetli hesabı yok.
FR06 S08 /events/:id/tables: masa 1..12, yalnız accepted, tek masa, kapasite sınırı, remove sonra assign.
FR07 S09 /events/:id/tasks: CRUD, pending/in_progress/done, sorumlu owner/assigned organizer.
FR08 S10 /vendors, S11 /vendors/:id: aktif katalog, şehir/kategori/isim prefix, hizmetler ve mekan. Vendor S13 /vendor paneli katalog CRUD, deactivate.
FR09 S12 /events/:id/quotes: quote request, vendor offer/reject, couple accept/reject; accepted tek booking ile transaction.
FR10 rezervasyon günlük hizmet/mekan slotu; çifte rezervasyon yasak; confirmed -> cancelled (owner), completed (vendor). Cancelled slot MVP'de kilitli kalır.
FR11 S12 payments sekmesi: manuel cash/transfer/card etiketi, hiçbir kart bilgisi, tutar pozitif; toplam ve aşım uyarısı.
FR12 S12 review sekmesi: completed booking için tek review 1..5; vendor okur; admin görünürlük moderasyonu.
FR13 S15 /admin: user list, role/active yönetimi, review moderation. Admin rolü UI'da atanmaz; admin hedefini değiştirilemez.
FR14 organizer: atanmış event okuyabilir, davetli, RSVP, masa, görev, budget/gider yönetir; teklif/rezervasyon/ödeme yalnız okur.
FR15 gerçek online Firestore, dört rol, güvenlik testleri, Android APK, PDD izlenebilirlik. 
Navigation: couple bottom bar Ana Sayfa/Davetliler/Keşfet/Profil; organizer assigned events/profil; vendor panel/profil; admin panel/profil. Route guard session + verified + active + role; event scope backend zorunlu.
