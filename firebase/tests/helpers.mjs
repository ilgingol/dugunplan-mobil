// Kural testleri için ortak kurulum (P-2.8). Yalnız demo-dugunplan emülatörüne
// bağlanır; demo- önekli kimlik canlı projeye erişmez.
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, setDoc } from 'firebase/firestore';

export const projectId = 'demo-dugunplan';

export function createEnvironment() {
  return initializeTestEnvironment({
    projectId,
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
      host: '127.0.0.1',
      port: 8085,
    },
  });
}

/** E-postası doğrulanmış oturum. */
export const verifiedDb = (env, uid) =>
  env.authenticatedContext(uid, { email_verified: true }).firestore();

/** E-postası doğrulanmamış oturum. */
export const unverifiedDb = (env, uid) =>
  env.authenticatedContext(uid, { email_verified: false }).firestore();

export const anonymousDb = (env) => env.unauthenticatedContext().firestore();

/** Kuralları atlayarak test verisi yazar. */
export async function seed(env, path, data) {
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), path), data);
  });
}

export const couple = (overrides = {}) => ({
  displayName: 'Ayşe Yılmaz',
  role: 'couple',
  active: true,
  ...overrides,
});
