import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc, where,
} from 'firebase/firestore';

let env;
const plant = (ownerId) => ({
  ownerId, name: 'Samambaia', outdoor: false, intervalDays: 3, lastWatered: new Date(),
});
const db = (uid) =>
  (uid ? env.authenticatedContext(uid) : env.unauthenticatedContext()).firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-regras',
    firestore: {
      host: '127.0.0.1',
      port: 8080,
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled((c) =>
    setDoc(doc(c.firestore(), 'plants/p1'), plant('usuarioA')));
});
after(() => env.cleanup());

test('PERMITIDO: A lê, lista, atualiza e remove a própria planta', async () => {
  const ref = doc(db('usuarioA'), 'plants/p1');
  await assertSucceeds(getDoc(ref));
  await assertSucceeds(getDocs(query(collection(db('usuarioA'), 'plants'),
    where('ownerId', '==', 'usuarioA'))));
  await assertSucceeds(updateDoc(ref, { name: 'Hera' }));
  await assertSucceeds(deleteDoc(ref));
});

test('NEGADO: B não lê, altera nem remove a planta de A', async () => {
  const ref = doc(db('usuarioB'), 'plants/p1');
  await assertFails(getDoc(ref));
  await assertFails(updateDoc(ref, { name: 'Invadida' }));
  await assertFails(deleteDoc(ref));
});

test('NEGADO: listar tudo, criar em nome de outro ou sem sessão', async () => {
  await assertFails(getDocs(collection(db('usuarioB'), 'plants')));
  await assertFails(setDoc(doc(db('usuarioB'), 'plants/p2'), plant('usuarioA')));
  await assertFails(setDoc(doc(db(null), 'plants/p3'), plant('usuarioA')));
});

test('NEGADO: transferir a planta ou gravar dado inválido', async () => {
  const ref = doc(db('usuarioA'), 'plants/p1');
  await assertFails(updateDoc(ref, { ownerId: 'usuarioB' }));
  await assertFails(updateDoc(ref, { intervalDays: 0 }));
});
