// events koleksiyonu kural testleri: AC-4.3.
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  deleteField,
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

const eventDoc = (db, id) => doc(db, 'events', id);
const events = (db) => collection(db, 'events');

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, 'users/ayse', couple());
  await seed(env, 'users/veli', couple({ displayName: 'Veli Can' }));
  await seed(env, 'users/selin', organizer());
  await seed(env, 'users/deniz', organizer({ displayName: 'Deniz Ak' }));
  await seed(env, 'users/tedarik', couple({ displayName: 'Tedarik Ci', role: 'vendor' }));
  await seed(env, 'users/yonetici', couple({ displayName: 'Yönetici', role: 'admin' }));
  await seed(env, 'organizer_codes/7K3Q9XMP', { uid: 'selin', displayName: 'Selin Kaya' });
  await seed(env, 'organizer_codes/ABCDEFGH', { uid: 'deniz', displayName: 'Deniz Ak' });
  await seed(env, 'events/d1', event());
  await seed(env, 'events/d2', event(assigned));
});

describe('AC-4.3 düğün oluşturma', () => {
  test('çift kendi adına geçerli düğün oluşturur', async () => {
    await assertSucceeds(setDoc(eventDoc(verifiedDb(env, 'ayse'), 'yeni'), event()));
  });

  const invalid = {
    'başkası adına': event({ ownerUid: 'veli' }),
    'ek alanla': event({ extra: true }),
    'archived true ile': event({ archived: true }),
    'organizatör alanıyla': event(assigned),
    '1 karakter başlıkla': event({ title: 'A' }),
    '81 karakter başlıkla': event({ title: 'A'.repeat(81) }),
    'kırpılmamış başlıkla': event({ title: ' Ayşe ile Mert ' }),
    '1 karakter şehirle': event({ city: 'İ' }),
    '2027-13-01 günüyle': event({ dateKey: '2027-13-01' }),
    '2027-6-1 günüyle': event({ dateKey: '2027-6-1' }),
  };
  for (const [name, data] of Object.entries(invalid)) {
    test(`${name} oluşturulamaz`, async () => {
      await assertFails(setDoc(eventDoc(verifiedDb(env, 'ayse'), 'yeni'), data));
    });
  }

  test('doğrulanmamış, etkin olmayan, organizatör ve oturumsuz kullanıcı oluşturamaz', async () => {
    await seed(env, 'users/pasif', couple({ active: false }));
    await assertFails(setDoc(eventDoc(unverifiedDb(env, 'ayse'), 'yeni'), event()));
    await assertFails(
      setDoc(eventDoc(verifiedDb(env, 'pasif'), 'yeni'), event({ ownerUid: 'pasif' })),
    );
    await assertFails(
      setDoc(eventDoc(verifiedDb(env, 'selin'), 'yeni'), event({ ownerUid: 'selin' })),
    );
    await assertFails(setDoc(eventDoc(anonymousDb(env), 'yeni'), event()));
  });
});

describe('AC-4.3 düğün okuma', () => {
  test('sahip get ve ownerUid koşullu list ile okur', async () => {
    const db = verifiedDb(env, 'ayse');
    await assertSucceeds(getDoc(eventDoc(db, 'd1')));
    await assertSucceeds(getDocs(query(events(db), where('ownerUid', '==', 'ayse'))));
  });

  test('başka çift okuyamaz ve koşulsuz liste alamaz', async () => {
    const db = verifiedDb(env, 'veli');
    await assertFails(getDoc(eventDoc(db, 'd1')));
    await assertFails(getDocs(events(db)));
    await assertFails(getDocs(query(events(db), where('ownerUid', '==', 'ayse'))));
  });

  test('atanmış organizatör get ve organizerUid koşullu list ile okur', async () => {
    const db = verifiedDb(env, 'selin');
    await assertSucceeds(getDoc(eventDoc(db, 'd2')));
    await assertSucceeds(getDocs(query(events(db), where('organizerUid', '==', 'selin'))));
  });

  test('atanmamış organizatör okuyamaz', async () => {
    const db = verifiedDb(env, 'deniz');
    await assertFails(getDoc(eventDoc(db, 'd2')));
    await assertFails(getDocs(query(events(db), where('organizerUid', '==', 'selin'))));
  });

  test('rolü couple olan veya etkin olmayan organizatör okuyamaz', async () => {
    await seed(env, 'users/selin', organizer({ role: 'couple' }));
    await assertFails(getDoc(eventDoc(verifiedDb(env, 'selin'), 'd2')));
    await seed(env, 'users/selin', organizer({ active: false }));
    await assertFails(getDoc(eventDoc(verifiedDb(env, 'selin'), 'd2')));
  });

  test('tedarikçi, yönetici ve oturumsuz kullanıcı okuyamaz', async () => {
    await assertFails(getDoc(eventDoc(verifiedDb(env, 'tedarik'), 'd1')));
    await assertFails(getDoc(eventDoc(verifiedDb(env, 'yonetici'), 'd1')));
    await assertFails(getDoc(eventDoc(anonymousDb(env), 'd1')));
  });
});

describe('AC-4.3 düğün güncelleme', () => {
  test('sahip başlığı ve şehri günceller', async () => {
    await assertSucceeds(
      updateDoc(eventDoc(verifiedDb(env, 'ayse'), 'd1'), { title: 'Yeni başlık', city: 'Ankara' }),
    );
  });

  test('gün, sahip ve geçersiz başlık değiştirilemez', async () => {
    const ref = eventDoc(verifiedDb(env, 'ayse'), 'd1');
    await assertFails(updateDoc(ref, { dateKey: '2027-07-01' }));
    await assertFails(updateDoc(ref, { ownerUid: 'veli' }));
    await assertFails(updateDoc(ref, { title: 'A' }));
  });

  test('arşivlenir; arşivli belge değiştirilemez ve arşivden çıkarılamaz', async () => {
    const ref = eventDoc(verifiedDb(env, 'ayse'), 'd1');
    await assertSucceeds(updateDoc(ref, { archived: true }));
    await assertFails(updateDoc(ref, { title: 'Yeni başlık' }));
    await assertFails(updateDoc(ref, { archived: false }));
  });

  test('düğün silinemez', async () => {
    await assertFails(deleteDoc(eventDoc(verifiedDb(env, 'ayse'), 'd1')));
  });

  test('organizatör düğünü güncelleyemez', async () => {
    await assertFails(updateDoc(eventDoc(verifiedDb(env, 'selin'), 'd2'), { title: 'Yeni başlık' }));
  });

  test('başka çift güncelleyemez', async () => {
    await assertFails(updateDoc(eventDoc(verifiedDb(env, 'veli'), 'd1'), { title: 'Yeni başlık' }));
  });
});

describe('AC-4.3 organizatör ataması', () => {
  const assign = (data) => updateDoc(eventDoc(verifiedDb(env, 'ayse'), 'd1'), data);

  test('geçerli kodla atanır', async () => {
    await assertSucceeds(assign(assigned));
  });

  test('koddakinden farklı adla atanamaz', async () => {
    await assertFails(assign({ ...assigned, organizerName: 'Selin K' }));
  });

  test('başka organizatörün koduyla atanamaz', async () => {
    await assertFails(assign({ ...assigned, organizerCode: 'ABCDEFGH' }));
  });

  test('olmayan kodla atanamaz', async () => {
    await assertFails(assign({ ...assigned, organizerCode: 'ZZZZZZZZ' }));
  });

  test('etkin olmayan veya rolü couple olan kod sahibi atanamaz', async () => {
    await seed(env, 'users/selin', organizer({ active: false }));
    await assertFails(assign(assigned));
    await seed(env, 'users/selin', organizer({ role: 'couple' }));
    await assertFails(assign(assigned));
  });

  test('sahip kendini organizatör yapamaz', async () => {
    await seed(env, 'organizer_codes/AYSE2345', { uid: 'ayse', displayName: 'Ayşe Yılmaz' });
    await assertFails(
      assign({ organizerUid: 'ayse', organizerName: 'Ayşe Yılmaz', organizerCode: 'AYSE2345' }),
    );
  });

  test('eksik alanla atanamaz', async () => {
    await assertFails(assign({ organizerUid: 'selin', organizerCode: '7K3Q9XMP' }));
  });

  test('üç alan birlikte kaldırılır, tek alan kaldırılamaz', async () => {
    const ref = eventDoc(verifiedDb(env, 'ayse'), 'd2');
    await assertFails(updateDoc(ref, { organizerUid: deleteField() }));
    await assertSucceeds(
      updateDoc(ref, {
        organizerUid: deleteField(),
        organizerName: deleteField(),
        organizerCode: deleteField(),
      }),
    );
  });

  test('yeni kod alındıktan sonra eski kodla atanamaz; mevcut atamada başlık güncellenir', async () => {
    await env.withSecurityRulesDisabled(async (context) => {
      await deleteDoc(doc(context.firestore(), 'organizer_codes', '7K3Q9XMP'));
    });
    await seed(env, 'organizer_codes/NEWC2345', { uid: 'selin', displayName: 'Selin Kaya' });
    await assertFails(assign(assigned));
    await assertSucceeds(
      updateDoc(eventDoc(verifiedDb(env, 'ayse'), 'd2'), { title: 'Yeni başlık' }),
    );
  });

  test('kaldırılan organizatör düğünü okuyamaz', async () => {
    await seed(env, 'events/d2', event());
    await assertFails(getDoc(eventDoc(verifiedDb(env, 'selin'), 'd2')));
  });
});
