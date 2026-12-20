// AC-2.5
import {readFile} from 'node:fs/promises';
import {after,before,test} from 'node:test';
import {initializeTestEnvironment,assertFails} from '@firebase/rules-unit-testing';
import {collection,getDocs,doc,getDoc,setDoc,updateDoc,deleteDoc} from 'firebase/firestore';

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
