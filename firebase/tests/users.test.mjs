// users koleksiyonu kural testleri: AC-2.7, AC-2.10, AC-2.12.
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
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

beforeEach(async () => {
  await env.clearFirestore();
});

after(async () => {
  await env.cleanup();
});

const user = (db, uid) => doc(db, 'users', uid);

describe('AC-2.7 profil oluşturma', () => {
  test('doğrulanmış kişi kendi çift profilini oluşturur', async () => {
    await assertSucceeds(setDoc(user(verifiedDb(env, 'ali'), 'ali'), couple()));
  });

  test('AC-2.12 doğrulanmamış kişi kendi profilini oluşturur', async () => {
    await assertSucceeds(setDoc(user(unverifiedDb(env, 'ali'), 'ali'), couple()));
  });

  test('rol talebi organizer veya vendor olabilir', async () => {
    const db = verifiedDb(env, 'ali');
    await assertSucceeds(setDoc(user(db, 'ali'), couple({ requestedRole: 'organizer' })));
    await env.clearFirestore();
    await assertSucceeds(setDoc(user(db, 'ali'), couple({ requestedRole: 'vendor' })));
  });

  test('oturumsuz kişi profil oluşturamaz', async () => {
    await assertFails(setDoc(user(anonymousDb(env), 'ali'), couple()));
  });

  test('başkasının uid değeriyle profil oluşturulamaz', async () => {
    await assertFails(setDoc(user(verifiedDb(env, 'ali'), 'veli'), couple()));
  });

  test('kendine admin rolü yazılamaz', async () => {
    await assertFails(setDoc(user(verifiedDb(env, 'ali'), 'ali'), couple({ role: 'admin' })));
  });

  test('çift dışındaki rolle başlanamaz', async () => {
    await assertFails(
      setDoc(user(verifiedDb(env, 'ali'), 'ali'), couple({ role: 'organizer' })),
    );
  });

  test('admin rol talebi reddedilir', async () => {
    await assertFails(
      setDoc(user(verifiedDb(env, 'ali'), 'ali'), couple({ requestedRole: 'admin' })),
    );
  });

  test('etkin olmayan profil oluşturulamaz', async () => {
    await assertFails(setDoc(user(verifiedDb(env, 'ali'), 'ali'), couple({ active: false })));
  });

  test('beklenmeyen alan reddedilir', async () => {
    await assertFails(setDoc(user(verifiedDb(env, 'ali'), 'ali'), couple({ phone: '5550000000' })));
  });

  test('eksik alan reddedilir', async () => {
    await assertFails(
      setDoc(user(verifiedDb(env, 'ali'), 'ali'), { displayName: 'Ali Can', role: 'couple' }),
    );
  });

  test('ad 2–60 karakter ve kırpılmış olmalı', async () => {
    const db = verifiedDb(env, 'ali');
    await assertFails(setDoc(user(db, 'ali'), couple({ displayName: 'A' })));
    await assertFails(setDoc(user(db, 'ali'), couple({ displayName: 'A'.repeat(61) })));
    await assertFails(setDoc(user(db, 'ali'), couple({ displayName: ' Ali Can' })));
    await assertSucceeds(setDoc(user(db, 'ali'), couple({ displayName: 'A'.repeat(60) })));
  });
});

describe('AC-2.10 profil okuma', () => {
  test('doğrulanmış etkin kişi kendi profilini okur', async () => {
    await seed(env, 'users/ali', couple());
    await assertSucceeds(getDoc(user(verifiedDb(env, 'ali'), 'ali')));
  });

  test('doğrulanmış etkin olmayan kişi kendi profilini okur', async () => {
    await seed(env, 'users/ali', couple({ active: false }));
    await assertSucceeds(getDoc(user(verifiedDb(env, 'ali'), 'ali')));
  });

  test('belge yokken kendi uid okuması izinlidir', async () => {
    const snapshot = await assertSucceeds(getDoc(user(verifiedDb(env, 'ali'), 'ali')));
    if (snapshot.exists()) throw new Error('belge olmamalı');
  });

  test('AC-2.12 doğrulanmamış kişi kendi profilini okuyamaz', async () => {
    await seed(env, 'users/ali', couple());
    await assertFails(getDoc(user(unverifiedDb(env, 'ali'), 'ali')));
  });

  test('oturumsuz kişi profil okuyamaz', async () => {
    await seed(env, 'users/ali', couple());
    await assertFails(getDoc(user(anonymousDb(env), 'ali')));
  });

  test('başkasının profili okunamaz', async () => {
    await seed(env, 'users/veli', couple());
    await assertFails(getDoc(user(verifiedDb(env, 'ali'), 'veli')));
  });

  test('yönetici olmayan kişi profilleri listeleyemez', async () => {
    await seed(env, 'users/ali', couple());
    await assertFails(getDocs(collection(verifiedDb(env, 'ali'), 'users')));
  });

  test('etkin yönetici profil okur ve listeler', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/ali', couple());
    const db = verifiedDb(env, 'yonetici');
    await assertSucceeds(getDoc(user(db, 'ali')));
    await assertSucceeds(getDocs(collection(db, 'users')));
  });

  test('etkin olmayan yönetici başkasını okuyamaz', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin', active: false }));
    await seed(env, 'users/ali', couple());
    await assertFails(getDoc(user(verifiedDb(env, 'yonetici'), 'ali')));
  });

  test('doğrulanmamış yönetici başkasını okuyamaz', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/ali', couple());
    await assertFails(getDoc(user(unverifiedDb(env, 'yonetici'), 'ali')));
  });
});

describe('AC-2.7 ve AC-2.10 profil güncelleme', () => {
  test('etkin sahip adını değiştirir', async () => {
    await seed(env, 'users/ali', couple());
    await assertSucceeds(updateDoc(user(verifiedDb(env, 'ali'), 'ali'), { displayName: 'Ali Kaya' }));
  });

  test('AC-2.12 etkin olmayan sahip adını değiştiremez', async () => {
    await seed(env, 'users/ali', couple({ active: false }));
    await assertFails(updateDoc(user(verifiedDb(env, 'ali'), 'ali'), { displayName: 'Ali Kaya' }));
  });

  test('doğrulanmamış sahip adını değiştiremez', async () => {
    await seed(env, 'users/ali', couple());
    await assertFails(updateDoc(user(unverifiedDb(env, 'ali'), 'ali'), { displayName: 'Ali Kaya' }));
  });

  test('sahip kendi active alanını değiştiremez', async () => {
    await seed(env, 'users/ali', couple({ active: false }));
    await assertFails(updateDoc(user(verifiedDb(env, 'ali'), 'ali'), { active: true }));
  });

  test('sahip kendi rolünü değiştiremez', async () => {
    await seed(env, 'users/ali', couple());
    await assertFails(updateDoc(user(verifiedDb(env, 'ali'), 'ali'), { role: 'admin' }));
  });

  test('AC-2.12 sahip kendi rol talebini değiştiremez', async () => {
    await seed(env, 'users/ali', couple({ requestedRole: 'organizer' }));
    const db = verifiedDb(env, 'ali');
    await assertFails(updateDoc(user(db, 'ali'), { requestedRole: 'vendor' }));
    await assertFails(updateDoc(user(db, 'ali'), { requestedRole: deleteField() }));
  });

  test('başkasının profili güncellenemez', async () => {
    await seed(env, 'users/veli', couple());
    await assertFails(updateDoc(user(verifiedDb(env, 'ali'), 'veli'), { displayName: 'Veli Kaya' }));
  });

  test('yönetici rolü değiştirir ve rol talebini siler', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/ali', couple({ requestedRole: 'organizer' }));
    await assertSucceeds(
      updateDoc(user(verifiedDb(env, 'yonetici'), 'ali'), {
        role: 'organizer',
        requestedRole: deleteField(),
      }),
    );
  });

  test('yönetici hesabı pasif yapar', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/ali', couple());
    await assertSucceeds(updateDoc(user(verifiedDb(env, 'yonetici'), 'ali'), { active: false }));
  });

  test('AC-2.12 yönetici rol talebine yeni değer yazamaz', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/ali', couple({ requestedRole: 'organizer' }));
    await assertFails(updateDoc(user(verifiedDb(env, 'yonetici'), 'ali'), { requestedRole: 'vendor' }));
  });

  test('yönetici admin rolü veremez', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/ali', couple());
    await assertFails(updateDoc(user(verifiedDb(env, 'yonetici'), 'ali'), { role: 'admin' }));
  });

  test('yönetici başka yöneticiyi değiştiremez', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/diger', couple({ role: 'admin' }));
    await assertFails(updateDoc(user(verifiedDb(env, 'yonetici'), 'diger'), { active: false }));
  });

  test('yönetici kullanıcının adını değiştiremez', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/ali', couple());
    await assertFails(updateDoc(user(verifiedDb(env, 'yonetici'), 'ali'), { displayName: 'Başka Ad' }));
  });

  test('etkin olmayan yönetici rol değiştiremez', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin', active: false }));
    await seed(env, 'users/ali', couple());
    await assertFails(updateDoc(user(verifiedDb(env, 'yonetici'), 'ali'), { role: 'vendor' }));
  });
});

describe('AC-2.7 profil silme', () => {
  test('sahip profilini silemez', async () => {
    await seed(env, 'users/ali', couple());
    await assertFails(deleteDoc(user(verifiedDb(env, 'ali'), 'ali')));
  });

  test('yönetici profil silemez', async () => {
    await seed(env, 'users/yonetici', couple({ role: 'admin' }));
    await seed(env, 'users/ali', couple());
    await assertFails(deleteDoc(user(verifiedDb(env, 'yonetici'), 'ali')));
  });
});
