// Bütçe ve gider yazma kuralları: AC-6.3. Sahip ve atanmış organizatör yazar;
// diğer herkes ve arşivli düğün reddedilir; geçersiz alanlar reddedilir.
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDocs,
  setDoc,
  updateDoc,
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

const expense = (overrides = {}) => ({
  eventId: 'd2',
  category: 'venue',
  amountKurus: 6000000,
  ...overrides,
});

const others = () => [
  verifiedDb(env, 'veli'),
  verifiedDb(env, 'deniz'),
  verifiedDb(env, 'tedarik'),
  verifiedDb(env, 'yonetici'),
  unverifiedDb(env, 'ayse'),
  anonymousDb(env),
];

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
  await seed(env, 'budgets/d2', { targetKurus: 30000000 });
  await seed(env, 'budgets/d4', { targetKurus: 15000000 });
  await seed(env, 'expenses/x2', expense({ note: 'Kır bahçesi' }));
  await seed(env, 'expenses/x3', expense({ eventId: 'd3' }));
  await seed(env, 'expenses/x4', expense({ eventId: 'd4' }));
});

describe('AC-6.3 budgets', () => {
  test('sahip ve atanmış organizatör oluşturur ve günceller', async () => {
    const ayse = verifiedDb(env, 'ayse');
    await assertSucceeds(setDoc(doc(ayse, 'budgets', 'd1'), { targetKurus: 100 }));
    await assertSucceeds(setDoc(doc(ayse, 'budgets', 'd2'), { targetKurus: 1 }));
    const selin = verifiedDb(env, 'selin');
    await assertSucceeds(setDoc(doc(selin, 'budgets', 'd2'), { targetKurus: 10000000000 }));
    await assertSucceeds(updateDoc(doc(selin, 'budgets', 'd2'), { targetKurus: 25000000 }));
  });

  test('silme ve list reddedilir', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      await assertFails(deleteDoc(doc(db, 'budgets', 'd2')));
      await assertFails(getDocs(collection(db, 'budgets')));
    }
  });

  test('başkası, doğrulanmamış ve oturumsuz kullanıcı yazamaz', async () => {
    for (const db of others()) {
      await assertFails(setDoc(doc(db, 'budgets', 'd2'), { targetKurus: 100 }));
      await assertFails(setDoc(doc(db, 'budgets', 'd1'), { targetKurus: 100 }));
    }
  });

  test('etkin olmayan sahip ve rolü couple a dönmüş organizatör yazamaz', async () => {
    await seed(env, 'users/ayse', couple({ active: false }));
    await seed(env, 'users/selin', organizer({ role: 'couple' }));
    await assertFails(setDoc(doc(verifiedDb(env, 'ayse'), 'budgets', 'd2'), { targetKurus: 1 }));
    await assertFails(setDoc(doc(verifiedDb(env, 'selin'), 'budgets', 'd2'), { targetKurus: 1 }));
  });

  test('olmayan düğün için bütçe yazılamaz', async () => {
    await assertFails(
      setDoc(doc(verifiedDb(env, 'ayse'), 'budgets', 'olmayan'), { targetKurus: 100 }),
    );
  });

  test('geçersiz alanlar reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    const ref = doc(db, 'budgets', 'd2');
    for (const data of [
      { targetKurus: 100, eventId: 'd2' },
      { targetKurus: 100, extra: true },
      {},
      { targetKurus: 0 },
      { targetKurus: -5 },
      { targetKurus: 10000000001 },
      { targetKurus: 100.5 },
      { targetKurus: '100' },
    ]) {
      await assertFails(setDoc(ref, data));
    }
    await assertFails(updateDoc(ref, { targetKurus: deleteField() }));
  });

  test('arşivli düğünde bütçe yazılamaz', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      await assertFails(setDoc(doc(db, 'budgets', 'd4'), { targetKurus: 100 }));
      await assertFails(updateDoc(doc(db, 'budgets', 'd4'), { targetKurus: 100 }));
    }
  });
});

describe('AC-6.3 expenses', () => {
  test('sahip ve atanmış organizatör oluşturur, günceller, siler', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      const ref = doc(db, 'expenses', `yeni-${uid}`);
      await assertSucceeds(setDoc(ref, expense({ note: 'DJ', category: 'music' })));
      await assertSucceeds(setDoc(ref, expense({ amountKurus: 1 })));
      await assertSucceeds(updateDoc(ref, { amountKurus: 10000000000, note: 'a'.repeat(200) }));
      await assertSucceeds(deleteDoc(ref));
    }
    await assertSucceeds(
      setDoc(doc(verifiedDb(env, 'ayse'), 'expenses', 'kendi'), expense({ eventId: 'd1' })),
    );
  });

  test('bütün kategoriler kabul edilir', async () => {
    const db = verifiedDb(env, 'ayse');
    for (const category of [
      'venue', 'catering', 'photo', 'music', 'attire', 'flowers', 'invitation', 'other',
    ]) {
      await assertSucceeds(setDoc(doc(db, 'expenses', `k-${category}`), expense({ category })));
    }
  });

  test('başkası, doğrulanmamış ve oturumsuz kullanıcı yazamaz', async () => {
    for (const db of others()) {
      await assertFails(setDoc(doc(db, 'expenses', 'yeni'), expense()));
      await assertFails(updateDoc(doc(db, 'expenses', 'x2'), { amountKurus: 100 }));
      await assertFails(deleteDoc(doc(db, 'expenses', 'x2')));
    }
  });

  test('başka düğünün gideri yazılamaz ve silinemez', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(setDoc(doc(db, 'expenses', 'yeni'), expense({ eventId: 'd3' })));
    await assertFails(updateDoc(doc(db, 'expenses', 'x3'), { amountKurus: 100 }));
    await assertFails(deleteDoc(doc(db, 'expenses', 'x3')));
  });

  test('eventId değiştirilemez; olmayan düğüne yazılamaz', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(updateDoc(doc(db, 'expenses', 'x2'), { eventId: 'd1' }));
    await assertFails(setDoc(doc(db, 'expenses', 'x2'), expense({ eventId: 'd1' })));
    await assertFails(setDoc(doc(db, 'expenses', 'yeni'), expense({ eventId: 'olmayan' })));
  });

  test('geçersiz alanlar reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    const ref = doc(db, 'expenses', 'yeni');
    const { amountKurus, ...noAmount } = expense();
    const { category, ...noCategory } = expense();
    const { eventId, ...noEvent } = expense();
    for (const data of [
      expense({ category: 'cake' }),
      expense({ amountKurus: 0 }),
      expense({ amountKurus: 10000000001 }),
      expense({ amountKurus: 12.5 }),
      expense({ amountKurus: '100' }),
      expense({ note: '' }),
      expense({ note: 'a'.repeat(201) }),
      expense({ note: ' DJ' }),
      expense({ note: 'DJ ' }),
      expense({ extra: true }),
      noAmount,
      noCategory,
      noEvent,
    ]) {
      await assertFails(setDoc(ref, data));
    }
    void amountKurus;
    void category;
    void eventId;
    await assertFails(updateDoc(doc(db, 'expenses', 'x2'), { note: '' }));
    await assertFails(updateDoc(doc(db, 'expenses', 'x2'), { amountKurus: 0 }));
  });

  test('not kaldırılabilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(setDoc(doc(db, 'expenses', 'x2'), expense()));
  });

  test('arşivli düğünde gider oluşturulamaz, güncellenemez, silinemez', async () => {
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      await assertFails(setDoc(doc(db, 'expenses', 'yeni'), expense({ eventId: 'd4' })));
      await assertFails(updateDoc(doc(db, 'expenses', 'x4'), { amountKurus: 100 }));
      await assertFails(deleteDoc(doc(db, 'expenses', 'x4')));
    }
  });
});
