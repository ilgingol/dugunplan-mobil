// AC-2.5, AC-3.2, AC-3.8
import {readFile} from 'node:fs/promises';
import {after,before,test} from 'node:test';
import {initializeTestEnvironment,assertFails,assertSucceeds} from '@firebase/rules-unit-testing';
import {doc,getDoc,setDoc,updateDoc,deleteDoc,collection,getDocs,serverTimestamp} from 'firebase/firestore';

const collections=["users","events","venues","vendors","vendor_services","quotes","bookings","guests","rsvps","tables","budgets","expenses","tasks","payments","reviews"];
const host=process.env.FIRESTORE_EMULATOR_HOST;
if (!/^(localhost|127\.0\.0\.1):18080$/.test(host ?? '')) {
  throw Error('Yalnız yerel Firestore emülatörü kullanılabilir.');
}
let env;
before(async()=>{
  env=await initializeTestEnvironment({
    projectId:'demo-dugunplan',
    firestore:{host:'127.0.0.1',port:18080,rules:await readFile(new URL('../firestore.rules',import.meta.url),'utf8')}
  });
  await env.withSecurityRulesDisabled(async context=>{
    const db=context.firestore();
    for(const name of collections) await setDoc(doc(db,name,'existing'),{active:true});
  });
});
after(async()=>{await env?.cleanup()});
for(const name of [...collections,'unknown']){
  for(const uid of [null,'verified']){
    test(name+' / '+(uid??'anonymous'),async()=>{
      const context=uid?env.authenticatedContext(uid,{email_verified:true}):env.unauthenticatedContext();
      const db=context.firestore();
      const ref=doc(db,name,'existing');
      await assertFails(getDoc(ref));
      await assertFails(getDocs(collection(db,name)));
      await assertFails(setDoc(doc(db,name,'new'),{active:true}));
      await assertFails(updateDoc(ref,{active:false}));
      await assertFails(deleteDoc(ref));
    });
  }
}
function owner(id, verified=true){
  return env.authenticatedContext(id,{email:id+'@example.org',email_verified:verified}).firestore();
}
function data(id){
  return {displayName:'Ada',email:id+'@example.org',role:'couple',desiredRole:'vendor',active:true,createdAt:serverTimestamp(),updatedAt:serverTimestamp()};
}
test('Doğrulama öncesinde yalnız güvenli profil oluşturma',async()=>{
  const ref=doc(owner('signup',false),'users','signup');
  await assertSucceeds(setDoc(ref,data('signup')));
  await assertFails(getDoc(ref));
  await assertFails(updateDoc(ref,{displayName:'A',updatedAt:serverTimestamp()}));
});
test('Eksik profil, oluşturma, ad değişikliği ve kişisel erişim',async()=>{
  const db=owner('self'),ref=doc(db,'users','self');
  await assertSucceeds(getDoc(ref));
  await assertSucceeds(setDoc(ref,data('self')));
  await assertSucceeds(getDoc(ref));
  await assertSucceeds(updateDoc(ref,{displayName:'Deniz',updatedAt:serverTimestamp()}));
  await assertFails(getDocs(collection(db,'users')));
  await assertFails(deleteDoc(ref));
  await assertFails(getDoc(doc(owner('outsider'),'users','self')));
  for(const patch of [{role:'admin'},{active:false},{desiredRole:'organizer'},{email:'other@example.org'},{extra:true},{createdAt:serverTimestamp()},{displayName:'   '}]){
    await assertFails(updateDoc(ref,{...patch,updatedAt:serverTimestamp()}));
  }
});
test('Sahte e-posta, fazladan alan, rol yükseltme ve başka kullanıcı',async()=>{
  const db=owner('invalid'),ref=doc(db,'users','invalid');
  for(const patch of [{role:'admin'},{role:'vendor'},{desiredRole:'admin'},{active:false},{email:'other@example.org'},{extra:1},{createdAt:new Date(0)}]){
    await assertFails(setDoc(ref,{...data('invalid'),...patch}));
  }
  await assertFails(setDoc(doc(db,'users','other'),data('invalid')));
});
test('Pasif hesap kendi yetkisini geri alamaz',async()=>{
  await env.withSecurityRulesDisabled(async ctx=>setDoc(doc(ctx.firestore(),'users','disabled'),{...data('disabled'),active:false}));
  const ref=doc(owner('disabled'),'users','disabled');
  await assertFails(getDoc(ref));
  await assertFails(updateDoc(ref,{active:true,updatedAt:serverTimestamp()}));
  await assertFails(updateDoc(ref,{displayName:'Deniz',updatedAt:serverTimestamp()}));
});

for(const role of ['couple','vendor','organizer']){
  test('İstenen rol aktif yetki vermez / '+role,async()=>{
    const uid='candidate'+role;
    const db=owner(uid);
    const ref=doc(db,'users',uid);
    await assertSucceeds(setDoc(ref,{...data(uid),desiredRole:role}));
    const snapshot=await assertSucceeds(getDoc(ref));
    if(snapshot.data().role!=='couple') throw Error('Başlangıç rolü hatalı');
    await assertFails(updateDoc(ref,{role:'organizer',updatedAt:serverTimestamp()}));
    await assertFails(updateDoc(ref,{displayName:'Yenilendi'}));
    await assertFails(setDoc(doc(db,'events','private'),{ownerUid:uid}));
  });
}
test('Kullanıcı 120 karakter sınırı ve zorunlu alanlar',async()=>{
  const uid='bounds',db=owner(uid),ref=doc(db,'users',uid);
  for(const name of ['','  ','a'.repeat(121),1,null]){
    await assertFails(setDoc(ref,{...data(uid),displayName:name}));
  }
  for(const key of Object.keys(data(uid))){
    const record=data(uid);delete record[key];await assertFails(setDoc(ref,record));
  }
  await assertSucceeds(setDoc(ref,{...data(uid),displayName:'a'.repeat(120)}));
});
