// Davetli ve yanıt yazma kuralları: AC-7.3. Sahip ve atanmış organizatör
// yazar; diğer herkes ve arşivli düğün reddedilir; davetli ve yanıtı birlikte
// oluşur ve silinir; geçersiz alanlar ve masa bağlantısı değişikliği reddedilir.
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  deleteField,
  doc,
  setDoc,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';
import {
  anonymousDb,
  couple,
  createEnvironment,
  seed,
  unverifiedDb,
  verifiedDb,
} from './helpers.mjs';

let env;

before(async () => {
  env = await createEnvironment();
});

after(async () => {
  await env.cleanup();
});

const organizer = (overrides = {}) =>
  couple({ displayName: 'Selin Kaya', role: 'organizer', ...overrides });

const event = (overrides = {}) => ({
  ownerUid: 'ayse',
  title: 'Ayşe ile Mert',
  dateKey: '2027-06-12',
  city: 'İzmir',
  archived: false,
  ...overrides,
});

const assigned = {
  organizerUid: 'selin',
  organizerName: 'Selin Kaya',
  organizerCode: '7K3Q9XMP',
};

const guest = (overrides = {}) => ({ eventId: 'd2', name: 'Ayşe Yılmaz', ...overrides });
const rsvp = (overrides = {}) => ({ eventId: 'd2', status: 'pending', ...overrides });

const others = () => [
  verifiedDb(env, 'veli'),
  verifiedDb(env, 'deniz'),
  verifiedDb(env, 'tedarik'),
  verifiedDb(env, 'yonetici'),
  unverifiedDb(env, 'ayse'),
  anonymousDb(env),
];

/// Davetli ve yanıtı tek toplu yazmada oluşturur.
const create = (db, id, g = guest(), r = rsvp()) => {
  const batch = writeBatch(db);
  batch.set(doc(db, 'guests', id), g);
  batch.set(doc(db, 'rsvps', id), r);
  return batch.commit();
};

/// Davetli ve yanıtı tek toplu yazmada siler.
const remove = (db, id) => {
  const batch = writeBatch(db);
  batch.delete(doc(db, 'guests', id));
  batch.delete(doc(db, 'rsvps', id));
  return batch.commit();
};

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, 'users/ayse', couple());
  await seed(env, 'users/veli', couple({ displayName: 'Veli Can' }));
  await seed(env, 'users/selin', organizer());
  await seed(env, 'users/deniz', organizer({ displayName: 'Deniz Ak' }));
  await seed(env, 'users/tedarik', couple({ displayName: 'Tedarik Ci', role: 'vendor' }));
  await seed(env, 'users/yonetici', couple({ displayName: 'Yönetici', role: 'admin' }));
  await seed(env, 'events/d1', event());
  await seed(env, 'events/d2', event(assigned));
  await seed(env, 'events/d3', event({ ownerUid: 'veli', title: 'Veli ile Su' }));
  await seed(env, 'events/d4', event({ ...assigned, archived: true }));
  await seed(env, 'guests/k2', guest({ phone: '05321234567', side: 'bride' }));
  await seed(env, 'rsvps/k2', rsvp({ status: 'attending' }));
  await seed(env, 'guests/k3', guest({ eventId: 'd3' }));
  await seed(env, 'rsvps/k3', rsvp({ eventId: 'd3' }));
  await seed(env, 'guests/k4', guest({ eventId: 'd4' }));
  await seed(env, 'rsvps/k4', rsvp({ eventId: 'd4' }));
  // Kurallar devre dışıyken hazırlanan masalı davetli ve masası (P-8.9).
  await seed(env, 'guests/m2', guest({ name: 'Masalı Konuk', tableId: 't1' }));
  await seed(env, 'rsvps/m2', rsvp({ status: 'attending' }));
  await seed(env, 'tables/t1', { eventId: 'd2', label: 'Masa 1', capacity: 8, guestIds: ['m2'] });
  // Yanıtı olmayan (yarım kalmış) davetli.
  await seed(env, 'guests/y2', guest({ name: 'Yanıtsız Konuk' }));
});

describe('AC-7.3 oluşturma', () => {
  test('sahip ve atanmış organizatör davetliyi yanıtıyla oluşturur', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      await assertSucceeds(create(db, `yeni-${uid}`));
      await assertSucceeds(
        create(
          db,
          `tam-${uid}`,
          guest({ phone: '+905321234567', side: 'groom' }),
          rsvp({ status: 'declined' }),
        ),
      );
    }
    await assertSucceeds(
      create(verifiedDb(env, 'ayse'), 'kendi', guest({ eventId: 'd1', side: 'both' }), rsvp({ eventId: 'd1', status: 'attending' })),
    );
  });

  test('yanıtsız davetli ve davetlisiz yanıt reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(setDoc(doc(db, 'guests', 'yalniz'), guest()));
    await assertFails(setDoc(doc(db, 'rsvps', 'yalniz'), rsvp()));
  });

  test('farklı eventId li yanıt ve davetli reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(create(db, 'karisik', guest(), rsvp({ eventId: 'd1' })));
    await assertFails(create(db, 'karisik2', guest({ eventId: 'd1' }), rsvp()));
  });

  test('oluşturmada tableId reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(create(db, 'masali', guest({ tableId: 't1' })));
  });

  test('başkası, doğrulanmamış ve oturumsuz kullanıcı oluşturamaz', async () => {
    for (const db of others()) {
      await assertFails(create(db, 'yeni'));
    }
  });

  test('başka düğüne ve olmayan düğüne davetli oluşturulamaz', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(create(db, 'baska', guest({ eventId: 'd3' }), rsvp({ eventId: 'd3' })));
    await assertFails(
      create(db, 'yok', guest({ eventId: 'olmayan' }), rsvp({ eventId: 'olmayan' })),
    );
  });

  test('geçersiz davetli alanları reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    const bad = [
      guest({ name: '' }),
      guest({ name: 'a'.repeat(81) }),
      guest({ name: ' Ayşe' }),
      guest({ name: 42 }),
      guest({ phone: '053212345' }),
      guest({ phone: '0532123456a' }),
      guest({ phone: '1234567890123456' }),
      guest({ phone: 5321234567 }),
      guest({ side: 'friend' }),
      guest({ extra: true }),
      { eventId: 'd2' },
      { name: 'Ayşe' },
    ];
    for (const [i, g] of bad.entries()) {
      await assertFails(create(db, `kotu-${i}`, g));
    }
    await assertSucceeds(create(db, 'sinir', guest({ name: 'a'.repeat(80), phone: '+123456789012345' })));
  });

  test('geçersiz yanıt alanları reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    for (const [i, r] of [
      rsvp({ status: 'maybe' }),
      rsvp({ extra: 1 }),
      { eventId: 'd2' },
      { status: 'pending' },
    ].entries()) {
      await assertFails(create(db, `kotu-${i}`, guest(), r));
    }
  });
});

describe('AC-7.3 güncelleme', () => {
  test('sahip ve atanmış organizatör davetliyi günceller', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      await assertSucceeds(updateDoc(doc(db, 'guests', 'k2'), { name: `Ayşe ${uid}` }));
      await assertSucceeds(setDoc(doc(db, 'guests', 'k2'), guest({ name: 'Ayşe Kaya' })));
      await assertSucceeds(updateDoc(doc(db, 'guests', 'k2'), { side: 'both', phone: '05321234567' }));
      await assertSucceeds(updateDoc(doc(db, 'guests', 'k2'), { phone: deleteField(), side: deleteField() }));
    }
  });

  test('masalı davetlinin adı tableId korunarak güncellenir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(updateDoc(doc(db, 'guests', 'm2'), { name: 'Yeni Ad' }));
    await assertSucceeds(
      setDoc(doc(db, 'guests', 'm2'), guest({ name: 'Yine Yeni', tableId: 't1' })),
    );
  });

  test('eventId değiştirme, tableId ekleme, değiştirme ve kaldırma reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(updateDoc(doc(db, 'guests', 'k2'), { eventId: 'd1' }));
    await assertFails(updateDoc(doc(db, 'guests', 'k2'), { tableId: 't1' }));
    await assertFails(updateDoc(doc(db, 'guests', 'm2'), { tableId: 't2' }));
    await assertFails(updateDoc(doc(db, 'guests', 'm2'), { tableId: deleteField() }));
    await assertFails(setDoc(doc(db, 'guests', 'm2'), guest({ name: 'Masasız' })));
  });

  test('geçersiz alanlarla güncelleme reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    const ref = doc(db, 'guests', 'k2');
    for (const data of [
      { name: '' },
      { name: 'a'.repeat(81) },
      { name: 'Ayşe ' },
      { phone: '123' },
      { side: 'friend' },
      { extra: true },
      { name: deleteField() },
    ]) {
      await assertFails(updateDoc(ref, data));
    }
  });

  test('sahip ve atanmış organizatör yanıtı günceller', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      for (const status of ['pending', 'declined', 'attending']) {
        await assertSucceeds(setDoc(doc(db, 'rsvps', 'k2'), rsvp({ status })));
      }
      await assertSucceeds(updateDoc(doc(db, 'rsvps', 'k2'), { status: 'pending' }));
    }
  });

  test('bilinmeyen durum, fazla alan ve eventId değişikliği reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    const ref = doc(db, 'rsvps', 'k2');
    await assertFails(updateDoc(ref, { status: 'maybe' }));
    await assertFails(updateDoc(ref, { extra: 1 }));
    await assertFails(updateDoc(ref, { eventId: 'd1' }));
    await assertFails(setDoc(ref, rsvp({ eventId: 'd1' })));
    await assertFails(updateDoc(ref, { status: deleteField() }));
  });

  test('masalı davetlinin yanıtı Gelmiyor veya Bekliyor yapılamaz', async () => {
    // P-8.9: koltuk yalnız Geliyor yanıtlı davetliye aittir (P-8.3).
    const db = verifiedDb(env, 'ayse');
    await assertFails(updateDoc(doc(db, 'rsvps', 'm2'), { status: 'declined' }));
    await assertFails(updateDoc(doc(db, 'rsvps', 'm2'), { status: 'pending' }));
    await assertSucceeds(updateDoc(doc(db, 'rsvps', 'm2'), { status: 'attending' }));
  });

  test('başkası, doğrulanmamış ve oturumsuz kullanıcı güncelleyemez', async () => {
    for (const db of others()) {
      await assertFails(updateDoc(doc(db, 'guests', 'k2'), { name: 'Başka' }));
      await assertFails(updateDoc(doc(db, 'rsvps', 'k2'), { status: 'declined' }));
    }
  });

  test('başka düğünün davetlisi ve yanıtı güncellenemez', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(updateDoc(doc(db, 'guests', 'k3'), { name: 'Başka' }));
    await assertFails(updateDoc(doc(db, 'rsvps', 'k3'), { status: 'declined' }));
  });

  test('yanıtı olmayan davetliye sonradan yanıt oluşturulur', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(setDoc(doc(db, 'rsvps', 'y2'), rsvp({ status: 'attending' })));
  });
});

describe('AC-7.3 silme', () => {
  test('sahip ve atanmış organizatör davetliyi yanıtıyla siler', async () => {
    await assertSucceeds(remove(verifiedDb(env, 'ayse'), 'k2'));
    await create(verifiedDb(env, 'selin'), 'o2');
    await assertSucceeds(remove(verifiedDb(env, 'selin'), 'o2'));
  });

  test('yanıtı olan davetli veya davetlisi olan yanıt tek başına silinemez', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(deleteDoc(doc(db, 'guests', 'k2')));
    await assertFails(deleteDoc(doc(db, 'rsvps', 'k2')));
  });

  test('yanıtı olmayan davetli tek başına silinir', async () => {
    await assertSucceeds(deleteDoc(doc(verifiedDb(env, 'selin'), 'guests', 'y2')));
  });

  test('masalı davetli silinemez', async () => {
    await assertFails(remove(verifiedDb(env, 'ayse'), 'm2'));
  });

  test('başkası, doğrulanmamış ve oturumsuz kullanıcı silemez', async () => {
    for (const db of others()) {
      await assertFails(remove(db, 'k2'));
      await assertFails(deleteDoc(doc(db, 'guests', 'y2')));
    }
  });

  test('başka düğünün davetlisi silinemez', async () => {
    await assertFails(remove(verifiedDb(env, 'ayse'), 'k3'));
  });
});

describe('AC-7.3 arşivli düğün', () => {
  test('sahip ve organizatör arşivli düğünde hiçbir şey yazamaz', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      await assertFails(create(db, `arsiv-${uid}`, guest({ eventId: 'd4' }), rsvp({ eventId: 'd4' })));
      await assertFails(updateDoc(doc(db, 'guests', 'k4'), { name: 'Arşiv' }));
      await assertFails(updateDoc(doc(db, 'rsvps', 'k4'), { status: 'attending' }));
      await assertFails(remove(db, 'k4'));
    }
  });

  test('etkin olmayan sahip ve rolü couple a dönmüş organizatör yazamaz', async () => {
    await seed(env, 'users/ayse', couple({ active: false }));
    await seed(env, 'users/selin', organizer({ role: 'couple' }));
    await assertFails(create(verifiedDb(env, 'ayse'), 'p1'));
    await assertFails(updateDoc(doc(verifiedDb(env, 'selin'), 'rsvps', 'k2'), { status: 'declined' }));
  });
});
