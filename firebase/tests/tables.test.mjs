// Masa ve yerleştirme yazma kuralları: AC-8.3. Sahip ve atanmış organizatör
// yazar; diğer herkes ve arşivli düğün reddedilir. Davetlinin tableId'si ile
// masanın guestIds listesi aynı toplu yazmada değişir; kapasite, Geliyor
// yanıtı ve karşılıklı bağlantı denetlenir.
import { after, before, beforeEach, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  arrayRemove,
  arrayUnion,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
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

const table = (overrides = {}) => ({
  eventId: 'd2',
  label: 'Masa 1',
  capacity: 10,
  guestIds: [],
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

/** Kuralları atlayarak davetli ve yanıtını yazar. */
async function seedGuest(id, { status = 'attending', eventId = 'd2', tableId } = {}) {
  await seed(env, `guests/${id}`, {
    eventId,
    name: `Konuk ${id}`,
    ...(tableId ? { tableId } : {}),
  });
  await seed(env, `rsvps/${id}`, { eventId, status });
}

/** Masaya yerleştirme: masada arrayUnion, davetlilerde tableId. */
function seat(db, tableId, ids) {
  const batch = writeBatch(db);
  batch.update(doc(db, 'tables', tableId), { guestIds: arrayUnion(...ids) });
  for (const id of ids) batch.update(doc(db, 'guests', id), { tableId });
  return batch.commit();
}

function unseat(db, tableId, id) {
  const batch = writeBatch(db);
  batch.update(doc(db, 'tables', tableId), { guestIds: arrayRemove(id) });
  batch.update(doc(db, 'guests', id), { tableId: deleteField() });
  return batch.commit();
}

function move(db, id, from, to) {
  const batch = writeBatch(db);
  batch.update(doc(db, 'tables', from), { guestIds: arrayRemove(id) });
  batch.update(doc(db, 'tables', to), { guestIds: arrayUnion(id) });
  batch.update(doc(db, 'guests', id), { tableId: to });
  return batch.commit();
}

function deleteTable(db, tableId, ids) {
  const batch = writeBatch(db);
  batch.delete(doc(db, 'tables', tableId));
  for (const id of ids) batch.update(doc(db, 'guests', id), { tableId: deleteField() });
  return batch.commit();
}

async function read(path) {
  let data;
  await env.withSecurityRulesDisabled(async (context) => {
    const snap = await getDoc(doc(context.firestore(), path));
    data = snap.exists() ? snap.data() : undefined;
  });
  return data;
}

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, 'users/ayse', couple());
  await seed(env, 'users/veli', couple({ displayName: 'Veli Can' }));
  await seed(env, 'users/selin', organizer());
  await seed(env, 'users/deniz', organizer({ displayName: 'Deniz Ak' }));
  await seed(env, 'users/tedarik', couple({ displayName: 'Tedarik Ci', role: 'vendor' }));
  await seed(env, 'users/yonetici', couple({ displayName: 'Yönetici', role: 'admin' }));
  await seed(env, 'events/d2', event(assigned));
  await seed(env, 'events/d3', event({ ownerUid: 'veli', title: 'Veli ile Su' }));
  await seed(env, 'events/d4', event({ ...assigned, archived: true }));
  await seed(env, 'tables/t1', table());
  await seed(env, 'tables/t2', table({ label: 'Masa 2', capacity: 2 }));
  for (const id of ['g1', 'g2', 'g3', 'g4', 'g5', 'g6']) await seedGuest(id);
  await seedGuest('bek', { status: 'pending' });
  await seedGuest('gel', { status: 'declined' });
  await seedGuest('d3g', { eventId: 'd3' });
  await seed(env, 'guests/yanitsiz', { eventId: 'd2', name: 'Yanıtsız' });
});

describe('AC-8.3 masa oluşturma ve güncelleme', () => {
  test('sahip ve organizatör boş masa oluşturur', async () => {
    await assertSucceeds(setDoc(doc(verifiedDb(env, 'ayse'), 'tables', 'n1'), table()));
    await assertSucceeds(
      setDoc(doc(verifiedDb(env, 'selin'), 'tables', 'n2'), table({ label: 'Aile' })),
    );
  });

  test('dolu guestIds, geçersiz ad ve kapasite, fazla ve eksik alan reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    const bad = [
      table({ guestIds: ['g1'] }),
      table({ label: '' }),
      table({ label: 'x'.repeat(31) }),
      table({ label: ' Masa' }),
      table({ capacity: 0 }),
      table({ capacity: 31 }),
      table({ capacity: 2.5 }),
      table({ capacity: '10' }),
      { ...table(), note: 'fazla' },
      { eventId: 'd2', label: 'Masa', capacity: 10 },
    ];
    for (const data of bad) {
      await assertFails(setDoc(doc(db, 'tables', 'kotu'), data));
    }
    await assertSucceeds(setDoc(doc(db, 'tables', 'iyi'), table({ label: 'x'.repeat(30), capacity: 30 })));
  });

  test('başkası, doğrulanmamış ve oturumsuz kullanıcı oluşturamaz; başka düğüne oluşturulamaz', async () => {
    for (const db of others()) {
      await assertFails(setDoc(doc(db, 'tables', 'n1'), table()));
    }
    await assertFails(setDoc(doc(verifiedDb(env, 'ayse'), 'tables', 'n1'), table({ eventId: 'd3' })));
  });

  test('ad ve kapasite güncellenir; oturanların altına inilemez; eventId değişmez', async () => {
    await seat(verifiedDb(env, 'ayse'), 't1', ['g1', 'g2', 'g3']);
    const db = verifiedDb(env, 'selin');
    await assertSucceeds(updateDoc(doc(db, 'tables', 't1'), { label: 'Aile', capacity: 3 }));
    await assertFails(updateDoc(doc(db, 'tables', 't1'), { capacity: 2 }));
    await assertFails(updateDoc(doc(db, 'tables', 't1'), { eventId: 'd3' }));
    await assertFails(updateDoc(doc(db, 'tables', 't1'), { label: '' }));
  });

  test('başkası güncelleyemez ve silemez', async () => {
    for (const db of others()) {
      await assertFails(updateDoc(doc(db, 'tables', 't1'), { label: 'Başka' }));
      await assertFails(deleteDoc(doc(db, 'tables', 't1')));
    }
  });
});

describe('AC-8.3 yerleştirme', () => {
  test('1 ve 5 kişi yerleştirilir; 6 kişi reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(seat(db, 't1', ['g1']));
    await assertSucceeds(seat(db, 't1', ['g2', 'g3', 'g4', 'g5', 'g6']));
    const t1 = await read('tables/t1');
    assert.equal(t1.guestIds.length, 6);
    await seed(env, 'tables/t3', table({ label: 'Masa 3' }));
    for (const id of ['h1', 'h2', 'h3', 'h4', 'h5', 'h6']) await seedGuest(id);
    await assertFails(seat(db, 't3', ['h1', 'h2', 'h3', 'h4', 'h5', 'h6']));
  });

  test('organizatör yerleştirir', async () => {
    await assertSucceeds(seat(verifiedDb(env, 'selin'), 't1', ['g1', 'g2']));
  });

  test('yalnız masaya veya yalnız davetliye yazma reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(updateDoc(doc(db, 'tables', 't1'), { guestIds: arrayUnion('g1') }));
    await assertFails(updateDoc(doc(db, 'guests', 'g1'), { tableId: 't1' }));
  });

  test('Bekliyor, Gelmiyor, yanıtsız ve başka düğündeki davetli yerleştirilemez', async () => {
    const db = verifiedDb(env, 'ayse');
    for (const id of ['bek', 'gel', 'yanitsiz']) {
      await assertFails(seat(db, 't1', [id]));
    }
    await assertFails(seat(db, 't1', ['d3g']));
  });

  test('kapasite aşılamaz; tekrarlanan kimlik reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(seat(db, 't2', ['g1', 'g2', 'g3']));
    await assertSucceeds(seat(db, 't2', ['g1', 'g2']));
    await assertFails(seat(db, 't2', ['g3']));
    await assertFails(
      updateDoc(doc(db, 'tables', 't1'), { guestIds: ['g4', 'g4'] }),
    );
  });

  test('silinmiş beş farklı masayı gösteren 5 kişi yerleştirilir', async () => {
    for (const id of ['s1', 's2', 's3', 's4', 's5']) {
      await seedGuest(id, { tableId: `yok${id}` });
    }
    await assertSucceeds(seat(verifiedDb(env, 'ayse'), 't1', ['s1', 's2', 's3', 's4', 's5']));
  });

  test('eşzamanlı atama: 9/10 masada aynı anda iki atamadan yalnız biri kabul edilir', async () => {
    const ids = ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a9'];
    for (const id of ids) await seedGuest(id, { tableId: 't9' });
    await seed(env, 'tables/t9', table({ label: 'Masa 9', guestIds: ids }));
    await seedGuest('x1');
    await seedGuest('x2');
    const results = await Promise.allSettled([
      seat(verifiedDb(env, 'ayse'), 't9', ['x1']),
      seat(verifiedDb(env, 'selin'), 't9', ['x2']),
    ]);
    assert.equal(results.filter((r) => r.status === 'fulfilled').length, 1);
    const t9 = await read('tables/t9');
    assert.equal(t9.guestIds.length, 10);
    const loser = t9.guestIds.includes('x1') ? 'x2' : 'x1';
    assert.equal((await read(`guests/${loser}`)).tableId, undefined);
  });

  test('sırayla iki atama ve eski listeyle yazılmış atama reddedilir', async () => {
    const ids = ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a9'];
    for (const id of ids) await seedGuest(id, { tableId: 't9' });
    await seed(env, 'tables/t9', table({ label: 'Masa 9', guestIds: ids }));
    await seedGuest('x1');
    await seedGuest('x2');
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(seat(db, 't9', ['x1']));
    await assertFails(seat(db, 't9', ['x2']));
    const batch = writeBatch(db);
    batch.update(doc(db, 'tables', 't9'), { guestIds: [...ids, 'x2'] });
    batch.update(doc(db, 'guests', 'x2'), { tableId: 't9' });
    await assertFails(batch.commit());
  });

  test('arşivli düğünde ve başkası yerleştiremez', async () => {
    await seed(env, 'tables/t4', table({ eventId: 'd4' }));
    await seedGuest('ar', { eventId: 'd4' });
    await assertFails(seat(verifiedDb(env, 'ayse'), 't4', ['ar']));
    await assertFails(seat(verifiedDb(env, 'selin'), 't4', ['ar']));
    for (const db of others()) {
      await assertFails(seat(db, 't1', ['g1']));
    }
  });
});

describe('AC-8.3 taşıma, çıkarma ve silme', () => {
  beforeEach(async () => {
    await seat(verifiedDb(env, 'ayse'), 't1', ['g1', 'g2']);
  });

  test('taşıma kabul; dolu masaya taşıma ve eksik yazma reddedilir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(move(db, 'g1', 't1', 't2'));
    await seat(db, 't2', ['g3']);
    await assertFails(move(db, 'g2', 't1', 't2'));
    const onlyTables = writeBatch(db);
    onlyTables.update(doc(db, 'tables', 't1'), { guestIds: arrayRemove('g2') });
    onlyTables.update(doc(db, 'tables', 't2'), { guestIds: arrayUnion('g2') });
    await assertFails(onlyTables.commit());
    await assertFails(updateDoc(doc(db, 'guests', 'g2'), { tableId: 't2' }));
  });

  test('masadan çıkarma kabul; tek tarafı yazma ve iki kişiyi çıkarma reddedilir', async () => {
    const db = verifiedDb(env, 'selin');
    await assertFails(updateDoc(doc(db, 'tables', 't1'), { guestIds: arrayRemove('g1') }));
    await assertFails(updateDoc(doc(db, 'guests', 'g1'), { tableId: deleteField() }));
    const two = writeBatch(db);
    two.update(doc(db, 'tables', 't1'), { guestIds: [] });
    two.update(doc(db, 'guests', 'g1'), { tableId: deleteField() });
    two.update(doc(db, 'guests', 'g2'), { tableId: deleteField() });
    await assertFails(two.commit());
    await assertSucceeds(unseat(db, 't1', 'g1'));
  });

  test('masa oturanlarıyla silinir; 30 kişilik masa da silinir', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(deleteTable(db, 't1', ['g1', 'g2']));
    assert.equal((await read('guests/g1')).tableId, undefined);
    const ids = Array.from({ length: 30 }, (_, i) => `z${i}`);
    for (const id of ids) await seedGuest(id, { tableId: 'tz' });
    await seed(env, 'tables/tz', table({ label: 'Büyük', capacity: 30, guestIds: ids }));
    await assertSucceeds(deleteTable(db, 'tz', ids));
  });

  test('sahipsiz tableId kaldırılır ve davetli yeniden yerleştirilir', async () => {
    await seedGuest('sah', { tableId: 'silinmis' });
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(updateDoc(doc(db, 'guests', 'sah'), { tableId: deleteField() }));
    await seedGuest('sah2', { tableId: 'silinmis' });
    await assertSucceeds(seat(db, 't1', ['sah2']));
  });

  test('yanıt Gelmiyor veya Bekliyor yapılırken koltuk aynı yazmada boşalır', async () => {
    const db = verifiedDb(env, 'ayse');
    for (const [id, status] of [['g1', 'declined'], ['g2', 'pending']]) {
      const batch = writeBatch(db);
      batch.set(doc(db, 'rsvps', id), { eventId: 'd2', status });
      batch.update(doc(db, 'guests', id), { tableId: deleteField() });
      batch.update(doc(db, 'tables', 't1'), { guestIds: arrayRemove(id) });
      await assertSucceeds(batch.commit());
    }
  });

  test('koltuk boşalmadan yanıt Geliyor dışına çevrilemez', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertFails(updateDoc(doc(db, 'rsvps', 'g1'), { status: 'declined' }));
    await assertFails(updateDoc(doc(db, 'rsvps', 'g1'), { status: 'pending' }));
  });

  test('koltuklu davetli yanıtı ve koltuğuyla silinir; koltuk boşalmadan silinemez', async () => {
    const db = verifiedDb(env, 'ayse');
    const without = writeBatch(db);
    without.delete(doc(db, 'guests', 'g1'));
    without.delete(doc(db, 'rsvps', 'g1'));
    await assertFails(without.commit());
    const batch = writeBatch(db);
    batch.delete(doc(db, 'guests', 'g1'));
    batch.delete(doc(db, 'rsvps', 'g1'));
    batch.update(doc(db, 'tables', 't1'), { guestIds: arrayRemove('g1') });
    await assertSucceeds(batch.commit());
  });

  test('arşivli düğünde silme, taşıma ve çıkarma reddedilir', async () => {
    await seedGuest('ar', { eventId: 'd4', tableId: 't4' });
    await seed(env, 'tables/t4', table({ eventId: 'd4', guestIds: ['ar'] }));
    await seed(env, 'tables/t5', table({ eventId: 'd4', label: 'Masa 5' }));
    const db = verifiedDb(env, 'ayse');
    await assertFails(unseat(db, 't4', 'ar'));
    await assertFails(move(db, 'ar', 't4', 't5'));
    await assertFails(deleteTable(db, 't4', ['ar']));
    await assertFails(updateDoc(doc(db, 'tables', 't5'), { label: 'Yeni' }));
  });

  test('başkası taşıyamaz, çıkaramaz ve silemez', async () => {
    for (const db of others()) {
      await assertFails(unseat(db, 't1', 'g1'));
      await assertFails(move(db, 'g1', 't1', 't2'));
      await assertFails(deleteTable(db, 't1', ['g1', 'g2']));
    }
  });
});

describe('AC-8.3 rolü ve etkinliği değişen kullanıcı', () => {
  test('etkin olmayan sahip ve rolü couple\'a dönmüş organizatör yazamaz', async () => {
    await seed(env, 'users/ayse', couple({ active: false }));
    await seed(env, 'users/selin', organizer({ role: 'couple' }));
    for (const uid of ['ayse', 'selin']) {
      const db = verifiedDb(env, uid);
      await assertFails(setDoc(doc(db, 'tables', `n${uid}`), table()));
      await assertFails(seat(db, 't1', ['g1']));
      await assertFails(deleteDoc(doc(db, 'tables', 't2')));
    }
  });
});
