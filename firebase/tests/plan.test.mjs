// Planlama koleksiyonlarının okuma kuralları: AC-5.2. Sahip ve atanmış
// organizatör okur; diğer herkes reddedilir. Yazmalar kendi modülünde açılır:
// budgets ve expenses P06'da (budget.test.mjs), guests ve rsvps P07'de
// (guests.test.mjs), tables P08'de (tables.test.mjs); tasks için yazmalar
// kapalıdır.
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  setDoc,
  updateDoc,
  where,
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

// Her koleksiyon için örnek belge; kurallar okumada alanları denetlemez.
const samples = {
  expenses: (eventId) => ({ eventId, category: 'venue', amountKurus: 100000 }),
  guests: (eventId) => ({ eventId, name: 'Ali Veli' }),
  rsvps: (eventId) => ({ eventId, status: 'attending' }),
  tables: (eventId) => ({ eventId, label: 'Masa 1', capacity: 10, guestIds: [] }),
  tasks: (eventId) => ({ eventId, title: 'Mekân keşfi', done: false }),
};

const byEvent = (db, name, eventId) =>
  getDocs(query(collection(db, name), where('eventId', '==', eventId)));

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
  for (const [name, sample] of Object.entries(samples)) {
    await seed(env, `${name}/x2`, sample('d2'));
    await seed(env, `${name}/x3`, sample('d3'));
    await seed(env, `${name}/x4`, sample('d4'));
    await seed(env, `${name}/yok`, sample('olmayan'));
  }
  await seed(env, 'budgets/d2', { targetKurus: 30000000 });
  await seed(env, 'budgets/d3', { targetKurus: 10000000 });
  await seed(env, 'budgets/d4', { targetKurus: 15000000 });
});

for (const [name, sample] of Object.entries(samples)) {
  describe(`AC-5.2 ${name}`, () => {
    test('sahip get ve eventId koşullu list okur', async () => {
      const db = verifiedDb(env, 'ayse');
      await assertSucceeds(getDoc(doc(db, name, 'x2')));
      await assertSucceeds(byEvent(db, name, 'd2'));
    });

    test('atanmış organizatör get ve eventId koşullu list okur', async () => {
      const db = verifiedDb(env, 'selin');
      await assertSucceeds(getDoc(doc(db, name, 'x2')));
      await assertSucceeds(byEvent(db, name, 'd2'));
    });

    test('arşivli düğünün verisi okunur', async () => {
      for (const uid of ['ayse', 'selin']) {
        const db = verifiedDb(env, uid);
        await assertSucceeds(getDoc(doc(db, name, 'x4')));
        await assertSucceeds(byEvent(db, name, 'd4'));
      }
    });

    test('başka çift, atanmamış organizatör, tedarikçi, yönetici, doğrulanmamış ve oturumsuz kullanıcı reddedilir', async () => {
      const sessions = [
        verifiedDb(env, 'veli'),
        verifiedDb(env, 'deniz'),
        verifiedDb(env, 'tedarik'),
        verifiedDb(env, 'yonetici'),
        unverifiedDb(env, 'ayse'),
        anonymousDb(env),
      ];
      for (const db of sessions) {
        await assertFails(getDoc(doc(db, name, 'x2')));
        await assertFails(byEvent(db, name, 'd2'));
      }
    });

    test('etkin olmayan sahip reddedilir', async () => {
      await seed(env, 'users/ayse', couple({ active: false }));
      const db = verifiedDb(env, 'ayse');
      await assertFails(getDoc(doc(db, name, 'x2')));
      await assertFails(byEvent(db, name, 'd2'));
    });

    test('rolü couple a dönmüş organizatör reddedilir', async () => {
      await seed(env, 'users/selin', organizer({ role: 'couple' }));
      const db = verifiedDb(env, 'selin');
      await assertFails(getDoc(doc(db, name, 'x2')));
      await assertFails(byEvent(db, name, 'd2'));
    });

    test('koşulsuz, başka düğünle ve olmayan düğünle list reddedilir', async () => {
      const db = verifiedDb(env, 'ayse');
      await assertFails(getDocs(collection(db, name)));
      await assertFails(byEvent(db, name, 'd3'));
      await assertFails(byEvent(db, name, 'olmayan'));
    });

    test('olmayan düğüne bağlı belge ve olmayan belge reddedilir', async () => {
      const db = verifiedDb(env, 'ayse');
      await assertFails(getDoc(doc(db, name, 'yok')));
      await assertFails(getDoc(doc(db, name, 'hic')));
    });

    // P-6.9: giderlerin, P-7.9: davetli ve yanıtların, P-8.9: masaların yazma
    // kuralları kendi dosyalarındadır.
    test('sahip ve organizatör oluşturamaz, güncelleyemez, silemez', { skip: ['expenses', 'guests', 'rsvps', 'tables'].includes(name) }, async () => {
      for (const uid of ['ayse', 'selin']) {
        const db = verifiedDb(env, uid);
        await assertFails(setDoc(doc(db, name, 'yeni'), sample('d2')));
        await assertFails(updateDoc(doc(db, name, 'x2'), { eventId: 'd2' }));
        await assertFails(deleteDoc(doc(db, name, 'x2')));
      }
    });
  });
}

describe('AC-5.2 budgets', () => {
  test('sahip ve atanmış organizatör get okur, arşivli düğün dahil', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      await assertSucceeds(getDoc(doc(db, 'budgets', 'd2')));
      await assertSucceeds(getDoc(doc(db, 'budgets', 'd4')));
    }
  });

  test('belge yokken sahip ve organizatör okur ve belge yok döner', async () => {
    await seed(env, 'events/d5', event(assigned));
    for (const uid of ['ayse', 'selin']) {
      const snapshot = await assertSucceeds(
        getDoc(doc(verifiedDb(env, uid), 'budgets', 'd5')),
      );
      if (snapshot.exists()) throw new Error('belge olmamalı');
    }
    await assertSucceeds(getDoc(doc(verifiedDb(env, 'ayse'), 'budgets', 'd1')));
  });

  test('başkası, belge yokken de reddedilir', async () => {
    const sessions = [
      verifiedDb(env, 'veli'),
      verifiedDb(env, 'deniz'),
      verifiedDb(env, 'tedarik'),
      verifiedDb(env, 'yonetici'),
      unverifiedDb(env, 'ayse'),
      anonymousDb(env),
    ];
    for (const db of sessions) {
      await assertFails(getDoc(doc(db, 'budgets', 'd2')));
      await assertFails(getDoc(doc(db, 'budgets', 'd1')));
    }
  });

  test('etkin olmayan sahip ve rolü couple a dönmüş organizatör reddedilir', async () => {
    await seed(env, 'users/ayse', couple({ active: false }));
    await seed(env, 'users/selin', organizer({ role: 'couple' }));
    await assertFails(getDoc(doc(verifiedDb(env, 'ayse'), 'budgets', 'd2')));
    await assertFails(getDoc(doc(verifiedDb(env, 'selin'), 'budgets', 'd2')));
  });

  test('olmayan düğünün bütçesi okunamaz', async () => {
    await assertFails(getDoc(doc(verifiedDb(env, 'ayse'), 'budgets', 'olmayan')));
  });

  test('list reddedilir', async () => {
    await assertFails(getDocs(collection(verifiedDb(env, 'ayse'), 'budgets')));
  });

  // P-6.9: bütçenin yazma kuralları budget.test.mjs'tedir.
});
