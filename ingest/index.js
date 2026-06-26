// ─────────────────────────────────────────────────────────────────────────────
// NOX · Ingest serate reali per città (NON scraping diretto di Google, vietato).
// Usa SerpApi engine "google_events" che restituisce gli eventi pubblici per luogo
// (es. "Eventi a Licata") in modo legale. Scrive su Firestore /events.
// L'app legge da /events; il CEO modera dal Manager (modifica/cancella).
//
// DEPLOY (una volta):
//   1) firebase init functions  (scegli il progetto NOX)
//   2) copia questi file in functions/
//   3) imposta la chiave SerpApi:  firebase functions:config:set serpapi.key="LA_TUA_KEY"
//      (SerpApi ha un piano free; in alternativa Ticketmaster/PredictHQ/Eventbrite)
//   4) firebase deploy --only functions
// Gira ogni 6h e popola /events per ogni città in CITIES. Aggiungi città a piacere.
// ─────────────────────────────────────────────────────────────────────────────

import { onSchedule } from "firebase-functions/v2/scheduler";
import { onRequest } from "firebase-functions/v2/https";
import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import axios from "axios";

initializeApp();
const db = getFirestore();

const CITIES = [
  "Catania", "Gallipoli", "Taormina", "Siracusa", "Palermo",
  "Licata", "Agrigento", "Riccione", "Milano Marittima", "Porto Cervo",
];

// Mappa grezza categoria a partire dal testo dell'evento.
function guessCategory(text = "") {
  const t = text.toLowerCase();
  if (/(concerto|live|tour|in concerto)/.test(t)) return "concerto";
  if (/(dj|techno|house|disco|club|festival|party)/.test(t)) return "serata";
  if (/(aperitivo|spritz)/.test(t)) return "aperitivo";
  if (/(beach|spiaggia|lido)/.test(t)) return "beach";
  if (/(ristorante|cena|food|sagra)/.test(t)) return "ristorante";
  return "serata";
}

async function fetchCity(city, apiKey) {
  const { data } = await axios.get("https://serpapi.com/search.json", {
    params: { engine: "google_events", q: `Eventi a ${city}`, hl: "it", gl: "it", api_key: apiKey },
    timeout: 20000,
  });
  const results = data.events_results || [];
  return results.map((e) => {
    const venue = e.venue?.name || "";
    const addr = Array.isArray(e.address) ? e.address.join(", ") : (e.address || "");
    return {
      // id stabile: stessa serata non duplicata tra le esecuzioni
      id: `serp_${city}_${(e.title || "").slice(0, 40)}_${e.date?.start_date || ""}`
        .replace(/[^a-zA-Z0-9_]/g, "_"),
      title: e.title || "Evento",
      venueName: venue,
      address: addr,
      city,
      category: guessCategory(`${e.title} ${venue}`),
      imageUrl: e.thumbnail || e.image || null,
      link: e.link || null,
      dateText: e.date?.when || "",
      source: "serpapi",
      verified: false, // il CEO conferma dal Manager
      updatedAt: FieldValue.serverTimestamp(),
    };
  });
}

async function runIngest() {
  const apiKey = process.env.SERPAPI_KEY || (await import("firebase-functions")).config?.()?.serpapi?.key;
  if (!apiKey) throw new Error("Manca la chiave SerpApi (serpapi.key)");
  let total = 0;
  for (const city of CITIES) {
    try {
      const events = await fetchCity(city, apiKey);
      const batch = db.batch();
      events.forEach((ev) => batch.set(db.collection("events").doc(ev.id), ev, { merge: true }));
      await batch.commit();
      total += events.length;
      console.log(`[${city}] ${events.length} eventi`);
    } catch (err) {
      console.error(`[${city}] errore`, err.message);
    }
  }
  return total;
}

// Schedulato ogni 6 ore
export const ingestEvents = onSchedule("every 6 hours", async () => {
  const n = await runIngest();
  console.log(`Ingest completato: ${n} eventi`);
});

// Trigger manuale: GET /ingestNow  (utile per testare)
export const ingestNow = onRequest(async (_req, res) => {
  const n = await runIngest();
  res.json({ ok: true, ingested: n });
});
