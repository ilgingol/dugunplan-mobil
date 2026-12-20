// AC-2.5, AC-3.2, AC-3.8
import {readFile} from 'node:fs/promises';
import {after,before,test} from 'node:test';
import {initializeTestEnvironment,assertFails,assertSucceeds} from '@firebase/rules-unit-testing';
import {doc,getDoc,setDoc,updateDoc,deleteDoc,collection,getDocs,serverTimestamp,where,orderBy,limit,query,documentId} from 'firebase/firestore';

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

// AC-4.1–4.4
function eventData(uid,organizerUid=null){
 return {title:'Bahar',city:'Mersin',dateKey:'2028-02-29',ownerUid:uid,organizerUid,archived:false,createdAt:serverTimestamp(),updatedAt:serverTimestamp()};
}
async function seed(id,role='couple',active=true){
 await env.withSecurityRulesDisabled(async c=>setDoc(doc(c.firestore(),'users',id),{...data(id),role,active}));
 return owner(id);
}
test('P04 sahibi oluşturur, değiştirir, arşivler ve arşiv kilitlenir',async()=>{
 const db=await seed('ev1'),ref=doc(collection(db,'events'));
 await assertSucceeds(setDoc(ref,eventData('ev1')));
 await assertSucceeds(getDoc(ref));
 const update=patch=>updateDoc(ref,{...patch,updatedAt:serverTimestamp()});
 await assertSucceeds(update({title:'Yeni ad',city:'İzmir'}));
 for(const patch of [{dateKey:'2028-01-01'},{ownerUid:'another'},{createdAt:serverTimestamp()},{extra:1},{title:''},{city:'  '},{archived:true,title:'Değişti'}])await assertFails(update(patch));
 await assertFails(deleteDoc(ref));
 await assertSucceeds(update({archived:true}));
 await assertFails(update({title:'Tekrar'}));
 await assertFails(update({archived:false}));
 await assertFails(deleteDoc(ref));
});
test('P04 yabancı çift, anonim, yanlış rol, pasif ve doğrulanmamış kullanıcı',async()=>{
 const db=await seed('ev2'),ref=doc(collection(db,'events'));
 await assertSucceeds(setDoc(ref,eventData('ev2')));
 for(const stranger of [await seed('ev3'),await seed('ev4','vendor'),await seed('ev5','admin'),await seed('ev6','couple',false),owner('ev2',false),env.unauthenticatedContext().firestore()]){
 const foreign=doc(stranger,'events',ref.id);
 await assertFails(getDoc(foreign));
 await assertFails(updateDoc(foreign,{title:'Başka',updatedAt:serverTimestamp()}));
 }
 for(const uid of ['ev4','ev5','ev6'])await assertFails(setDoc(doc(collection(owner(uid),'events')),eventData(uid)));
 await assertFails(setDoc(doc(collection(db,'events')),eventData('ev3')));
 await assertFails(setDoc(doc(collection(owner('ev2',false),'events')),eventData('ev2')));
});
test('P04 yalnız aktif organizatör atanır, yalnız okur, atama kaldırılabilir',async()=>{
 const db=await seed('ev7'),org=await seed('org1','organizer'),other=await seed('org2','organizer');
 await seed('org0','organizer',false);
 const ref=doc(collection(db,'events'));
 for(const id of ['org0','ev7','missing','bad/path'])await assertFails(setDoc(ref,eventData('ev7',id)));
 await assertSucceeds(setDoc(ref,eventData('ev7','org1')));
 const assigned=doc(org,'events',ref.id);
 await assertSucceeds(getDoc(assigned));
 await assertFails(getDoc(doc(other,'events',ref.id)));
 await assertFails(updateDoc(assigned,{title:'Yetkisiz',updatedAt:serverTimestamp()}));
 await assertFails(setDoc(doc(collection(org,'events')),eventData('org1')));
 await assertFails(updateDoc(ref,{organizerUid:'org0',updatedAt:serverTimestamp()}));
 await assertSucceeds(updateDoc(ref,{organizerUid:'org2',updatedAt:serverTimestamp()}));
 await assertFails(getDoc(assigned));
 await assertSucceeds(getDoc(doc(other,'events',ref.id)));
 await assertSucceeds(updateDoc(ref,{organizerUid:null,updatedAt:serverTimestamp()}));
 await assertFails(getDoc(doc(other,'events',ref.id)));
});
test('P04 sorgular UID ve 20 belgeyle sınırlı',async()=>{
 const db=await seed('ev8'),org=await seed('org3','organizer');
 await assertSucceeds(setDoc(doc(collection(db,'events')),eventData('ev8','org3')));
 for(const [client,key,id] of [[db,'ownerUid','ev8'],[org,'organizerUid','org3']]){
 const col=collection(client,'events');
 const q=query(col,where(key,'==',id),orderBy('createdAt','desc'),orderBy(documentId(),'desc'));
 await assertSucceeds(getDocs(query(q,limit(20))));
 await assertFails(getDocs(query(q,limit(21))));
 await assertFails(getDocs(query(col,limit(20))));
 await assertFails(getDocs(query(col,where(key,'==','other'),limit(20))));
 }
});
test('P04 geçersiz takvim günü ve alan denetimi',async()=>{
 const db=await seed('ev9');
 const write=patch=>setDoc(doc(collection(db,'events')),{...eventData('ev9'),...patch});
 for(const dateKey of ['2027-02-29','2100-02-29','2028-04-31','2028-00-01','2028-12-00','2027-13-01'])await assertFails(write({dateKey}));
 for(const dateKey of ['2000-02-29','2028-12-31','2028-04-30'])await assertSucceeds(write({dateKey}));
 for(const patch of [{archived:true},{extra:1},{city:'a'.repeat(121)},{title:false},{createdAt:new Date(0)}])await assertFails(write(patch));
});
