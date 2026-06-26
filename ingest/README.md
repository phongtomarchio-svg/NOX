# NOX · Ingest serate per città (scraping legale)

Scopo: una persona ad Agrigento cerca "Licata" e vede le serate **già pronte**, senza Google.
Non si scrapa Google direttamente (vietato): si usa **SerpApi `google_events`** (motore legale che
restituisce gli eventi pubblici per luogo). Le serate finiscono su **Firestore `/events`**; l'app le
legge, il CEO le modera dal **Manager** (modifica/cancella quelle non veritiere).

## Flusso
SerpApi → Cloud Function (`ingest/`) → Firestore `/events` → App NOX (legge) · Manager (modera)

## Setup (una volta)
```bash
# 1) Firebase (gratis, piano Blaze necessario per le funzioni con rete esterna; comunque a costo ~0)
npm i -g firebase-tools
firebase login
firebase init functions          # scegli il progetto NOX, runtime Node 20, sovrascrivi con questi file
# 2) chiave SerpApi (free tier su serpapi.com)
firebase functions:config:set serpapi.key="LA_TUA_KEY"
# 3) deploy
firebase deploy --only functions
```

## Uso
- Gira **da solo ogni 6 ore** (`ingestEvents`) e popola `/events` per ogni città in `CITIES`.
- Test manuale: apri l'URL della funzione `ingestNow` → forza un ingest subito.
- Aggiungi/togli città modificando l'array `CITIES` in `index.js`.

## Alternative all'API (sempre per "eventi per luogo")
- **Ticketmaster Discovery API** (concerti) · **PredictHQ** · **Eventbrite**. Lo schema `/events` resta identico.

## Schema doc `/events`
`{ id, title, venueName, address, city, category, imageUrl, link, dateText, source, verified, updatedAt }`
`verified=false` finché il CEO non lo conferma dal Manager.
