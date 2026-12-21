// AC-2.7: users dışındaki 14 koleksiyon P02'de tamamen kapalıdır.
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails } from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, setDoc } from 'firebase/firestore';
import { anonymousDb, couple, createEnvironment, seed, verifiedDb } from './helpers.mjs';

const closed = [
  'events',
  'budgets',
  'expenses',
  'guests',
  'rsvps',
  'tables',
  'tasks',
  'vendors',
  'venues',
  'vendor_services',
  'quotes',
  'bookings',
  'payments',
  'reviews',
];

let env;

before(async () => {
  env = await createEnvironment();
});

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, 'users/yonetici', couple({ role: 'admin' }));
});

after(async () => {
  await env.cleanup();
});

describe('AC-2.7 kapalı koleksiyonlar', () => {
  test('14 koleksiyon tanımlıdır', () => {
    if (closed.length !== 14) throw new Error(`beklenen 14, bulunan ${closed.length}`);
  });

  for (const name of closed) {
    test(`${name}: oturumsuz, oturumlu ve yönetici erişimi reddedilir`, async () => {
      await seed(env, `${name}/kayit`, { eventId: 'dugun' });
      const sessions = [anonymousDb(env), verifiedDb(env, 'ali'), verifiedDb(env, 'yonetici')];
      for (const db of sessions) {
        await assertFails(getDoc(doc(db, name, 'kayit')));
        await assertFails(getDocs(collection(db, name)));
        await assertFails(setDoc(doc(db, name, 'yeni'), { eventId: 'dugun' }));
        await assertFails(setDoc(doc(db, name, 'kayit'), { eventId: 'baska' }));
        await assertFails(deleteDoc(doc(db, name, 'kayit')));
      }
    });
  }
});
