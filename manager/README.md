# NOX · Manager (pannello CEO/founder)

Dashboard web per gestire tutto NOX: prenotazioni, serate, statistiche e i **ruoli PR**.
È un'app **separata** dall'app mobile, ma si collega allo **stesso backend** (è ciò che le unisce).

## Avvio in locale
```bash
cd ~/Desktop/nightlife-app/manager
npm install
npm run dev      # apre su http://localhost:5180
```
Login demo: clicca **Entra**.

## Cosa fa
- **Dashboard**: KPI (incasso, biglietti, prenotazioni, serate, PR) + grafico incassi.
- **Prenotazioni**: tutte le prenotazioni/biglietti dall'app, con codice e stato.
- **Serate**: tutte le serate pubblicate (dai PR), con stato live/draft.
- **PR & Ruoli**: **solo il CEO** promuove un account a **PR** o revoca. Promuovendo qualcuno,
  nell'app NOX di quella persona si sblocca “Pubblica serata”.
- **Locali**: locali con numero di serate.

## Backend gratis (NON Supabase): Firebase
Vedi `src/firebase.ts`. In sintesi:
1. Crea progetto su console.firebase.google.com (piano Spark = gratis).
2. Firestore + Authentication (Email/Password).
3. Collezioni: `profiles` (campo `role`: user|pr|admin), `venues`, `events`, `bookings`, `checkins`.
4. `npm i firebase`, incolla la config, sostituisci i dati mock di `src/data.ts` con query reali.

**Come si collegano app e Manager:** entrambi usano lo stesso progetto Firebase.
Il CEO promuove un PR qui → `profiles/{uid}.role = "pr"` → l'app Flutter lo legge in tempo reale
e sblocca la pubblicazione. Una prenotazione fatta nell'app finisce in `bookings` → appare qui.

## Deploy gratis
`npm run build` → cartella `dist/` → pubblica su **Vercel** o **Netlify** (gratis).

Alternative a Firebase (sempre gratis): PocketBase (1 binario self-host), Appwrite Cloud, Neon + API.
