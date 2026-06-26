// ───────────────────────────────────────────────────────────────────────────
// BACKEND GRATIS: Firebase (Firestore + Auth). Piano Spark = gratuito.
// L'app NOX (Flutter) e questo Manager (web) si collegano allo STESSO progetto
// Firebase: è quello a "collegarli". L'admin (CEO) qui concede il ruolo PR,
// che l'app legge in tempo reale.
//
// COME ATTIVARLO (5 minuti):
// 1) console.firebase.google.com → crea progetto "nox".
// 2) Aggiungi un'app Web → copia la config qui sotto.
// 3) Firestore Database → crea (modalità produzione).
// 4) Authentication → abilita Email/Password.
// 5) Collezioni: profiles (campo role: user|pr|admin), venues, events, bookings, checkins.
// 6) npm i firebase  →  poi sostituisci i dati mock di data.ts con query reali.
//
// Esempio (decommenta dopo `npm i firebase`):
//
// import { initializeApp } from "firebase/app";
// import { getAuth } from "firebase/auth";
// import { getFirestore } from "firebase/firestore";
//
// const firebaseConfig = {
//   apiKey: "...", authDomain: "nox.firebaseapp.com", projectId: "nox",
//   storageBucket: "nox.appspot.com", messagingSenderId: "...", appId: "...",
// };
// export const app = initializeApp(firebaseConfig);
// export const auth = getAuth(app);
// export const db = getFirestore(app);
//
// Promuovere un PR (lato Manager, solo admin):
//   await updateDoc(doc(db, "profiles", userId), { role: "pr" });
// L'app Flutter ascolta profiles/{uid} e sblocca "Pubblica serata" quando role=pr.
//
// ALTERNATIVE gratis (se non vuoi Firebase): PocketBase (1 binario, self-host),
// Appwrite Cloud, Neon (Postgres) + API. Lo schema resta identico.
// ───────────────────────────────────────────────────────────────────────────

export const FIREBASE_READY = false;
