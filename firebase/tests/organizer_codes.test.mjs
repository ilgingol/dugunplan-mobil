// organizer_codes koleksiyonu kural testleri: AC-4.3.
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

const code = (db, id) => doc(db, 'organizer_codes', id);
const codes = (db) => collection(db, 'organizer_codes');

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, 'users/ayse', couple());
  await seed(env, 'users/selin', organizer());
  await seed(env, 'users/deniz', organizer({ displayName: 'Deniz Ak' }));
  await seed(env, 'organizer_codes/7K3Q9XMP', { uid: 'selin', displayName: 'Selin Kaya' });
});

describe('AC-4.3 kod oluşturma', () => {
  test('organizatör kendi kodunu kendi adıyla oluşturur', async () => {
    await assertSucceeds(
      setDoc(code(verifiedDb(env, 'selin'), 'K7Q3M9XP'), { uid: 'selin', displayName: 'Selin Kaya' }),
    );
  });

  const invalid = {
    'yanlış adla': ['K7Q3M9XP', { uid: 'selin', displayName: 'Selin K' }],
    'başka uid ile': ['K7Q3M9XP', { uid: 'deniz', displayName: 'Selin Kaya' }],
    'küçük harfli kimlikle': ['k7q3m9xp', { uid: 'selin', displayName: 'Selin Kaya' }],
    '7 karakterli kimlikle': ['K7Q3M9X', { uid: 'selin', displayName: 'Selin Kaya' }],
    'O içeren kimlikle': ['K7Q3M9XO', { uid: 'selin', displayName: 'Selin Kaya' }],
    'ek alanla': ['K7Q3M9XP', { uid: 'selin', displayName: 'Selin Kaya', extra: true }],
  };
  for (const [name, [id, data]] of Object.entries(invalid)) {
    test(`${name} oluşturulamaz`, async () => {
      await assertFails(setDoc(code(verifiedDb(env, 'selin'), id), data));
    });
  }

  test('çift ve etkin olmayan organizatör kod oluşturamaz', async () => {
    await assertFails(
      setDoc(code(verifiedDb(env, 'ayse'), 'K7Q3M9XP'), { uid: 'ayse', displayName: 'Ayşe Yılmaz' }),
    );
    await seed(env, 'users/selin', organizer({ active: false }));
    await assertFails(
      setDoc(code(verifiedDb(env, 'selin'), 'K7Q3M9XP'), { uid: 'selin', displayName: 'Selin Kaya' }),
    );
  });
});

describe('AC-4.3 kod okuma', () => {
  test('etkin ve doğrulanmış kullanıcı kodu okur', async () => {
    await assertSucceeds(getDoc(code(verifiedDb(env, 'ayse'), '7K3Q9XMP')));
    await assertSucceeds(getDoc(code(verifiedDb(env, 'ayse'), 'ZZZZZZZZ')));
  });

  test('doğrulanmamış, etkin olmayan ve oturumsuz kullanıcı okuyamaz', async () => {
    await seed(env, 'users/pasif', couple({ active: false }));
    await assertFails(getDoc(code(unverifiedDb(env, 'ayse'), '7K3Q9XMP')));
    await assertFails(getDoc(code(verifiedDb(env, 'pasif'), '7K3Q9XMP')));
    await assertFails(getDoc(code(anonymousDb(env), '7K3Q9XMP')));
  });

  test('organizatör yalnız kendi kodlarını listeler', async () => {
    await assertSucceeds(
      getDocs(query(codes(verifiedDb(env, 'selin')), where('uid', '==', 'selin'))),
    );
    await assertFails(getDocs(codes(verifiedDb(env, 'selin'))));
    await assertFails(
      getDocs(query(codes(verifiedDb(env, 'ayse')), where('uid', '==', 'selin'))),
    );
  });
});

describe('AC-4.3 kod güncelleme ve silme', () => {
  test('sahip koddaki adı güncel adına eşitler', async () => {
    await seed(env, 'users/selin', organizer({ displayName: 'Selin Yılmaz' }));
    await assertSucceeds(
      updateDoc(code(verifiedDb(env, 'selin'), '7K3Q9XMP'), { displayName: 'Selin Yılmaz' }),
    );
  });

  test('başka ada, başka uid’e ve başkasının kodunda güncelleme reddedilir', async () => {
    await assertFails(
      updateDoc(code(verifiedDb(env, 'selin'), '7K3Q9XMP'), { displayName: 'Başka Ad' }),
    );
    await assertFails(updateDoc(code(verifiedDb(env, 'selin'), '7K3Q9XMP'), { uid: 'deniz' }));
    await assertFails(
      updateDoc(code(verifiedDb(env, 'deniz'), '7K3Q9XMP'), { displayName: 'Deniz Ak' }),
    );
  });

  test('sahip siler; başkası ve etkin olmayan sahip silemez', async () => {
    await assertFails(deleteDoc(code(verifiedDb(env, 'deniz'), '7K3Q9XMP')));
    await seed(env, 'users/selin', organizer({ active: false }));
    await assertFails(deleteDoc(code(verifiedDb(env, 'selin'), '7K3Q9XMP')));
    await seed(env, 'users/selin', organizer());
    await assertSucceeds(deleteDoc(code(verifiedDb(env, 'selin'), '7K3Q9XMP')));
  });

  test('yeni kod oluşturma ve eski kodu silme tek yazmada yapılır', async () => {
    const db = verifiedDb(env, 'selin');
    const batch = writeBatch(db);
    batch.set(code(db, 'K7Q3M9XP'), { uid: 'selin', displayName: 'Selin Kaya' });
    batch.delete(code(db, '7K3Q9XMP'));
    await assertSucceeds(batch.commit());
  });
});
