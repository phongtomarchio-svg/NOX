// Modello dati del Manager. Stesso schema che userà il backend (Firebase).
// Per ora usa dati mock; con Firebase configurato (firebase.ts) si sostituiscono
// queste funzioni con query reali a Firestore.

export type Role = "user" | "pr" | "admin";

export interface PrUser {
  id: string;
  name: string;
  email: string;
  role: Role;
  city: string;
  eventsPublished: number;
}

export interface EventItem {
  id: string;
  title: string;
  venue: string;
  address: string;
  city: string;
  date: string; // ISO
  category: string;
  pr: string;
  priceMin: number;
  priceMax: number;
  status: "live" | "draft" | "ended";
}

export interface Booking {
  id: string;
  user: string;
  event: string;
  venue: string;
  type: "biglietto" | "tavolo";
  qty: number;
  total: number;
  date: string; // ISO
  status: "confermata" | "in attesa" | "usata";
  code: string;
}

export const cities = ["Catania", "Gallipoli", "Taormina", "Riccione", "Milano Marittima"];

export const prUsers: PrUser[] = [
  { id: "u1", name: "Marco Ventura", email: "marco@nox.app", role: "pr", city: "Catania", eventsPublished: 12 },
  { id: "u2", name: "Sara Pulvirenti", email: "sara@nox.app", role: "pr", city: "Catania", eventsPublished: 7 },
  { id: "u3", name: "Andrea Tinnirello", email: "andrea@nox.app", role: "pr", city: "Gallipoli", eventsPublished: 9 },
  { id: "u4", name: "Giorgia Leone", email: "giorgia@nox.app", role: "user", city: "Taormina", eventsPublished: 0 },
  { id: "u5", name: "Luca Marino", email: "luca@nox.app", role: "user", city: "Riccione", eventsPublished: 0 },
  { id: "ceo", name: "Tu (CEO / Founder)", email: "ceo@nox.app", role: "admin", city: "—", eventsPublished: 0 },
];

export const events: EventItem[] = [
  { id: "e1", title: "Opening Season — House Night", venue: "Rooftop Etna", address: "Via Etnea 320, Catania", city: "Catania", date: "2026-06-26T23:00", category: "Discoteca", pr: "Marco Ventura", priceMin: 15, priceMax: 20, status: "live" },
  { id: "e2", title: "Ozuna — Brutal Italy", venue: "Parco Gondar", address: "Litoranea per S. Maria di Leuca, Gallipoli", city: "Gallipoli", date: "2026-06-26T22:00", category: "Concerto", pr: "Andrea Tinnirello", priceMin: 35, priceMax: 60, status: "live" },
  { id: "e3", title: "Aperitivo & Live Music", venue: "Aperitivo Centrale", address: "Piazza Università 5, Catania", city: "Catania", date: "2026-06-24T19:00", category: "Aperitivo", pr: "Sara Pulvirenti", priceMin: 8, priceMax: 12, status: "live" },
  { id: "e4", title: "Beach Party al Tramonto", venue: "Marina Beach Club", address: "Lungomare Kennedy, Catania", city: "Catania", date: "2026-06-25T18:00", category: "Beach", pr: "Marco Ventura", priceMin: 10, priceMax: 25, status: "live" },
  { id: "e5", title: "Elrow XXL", venue: "Parco Gondar", address: "Litoranea per S. Maria di Leuca, Gallipoli", city: "Gallipoli", date: "2026-08-08T22:00", category: "Festival", pr: "Andrea Tinnirello", priceMin: 40, priceMax: 90, status: "draft" },
];

export const bookings: Booking[] = [
  { id: "b1", user: "Sofia R.", event: "Opening Season — House Night", venue: "Rooftop Etna", type: "biglietto", qty: 2, total: 40, date: "2026-06-22T17:10", status: "confermata", code: "NL-482910" },
  { id: "b2", user: "Matteo G.", event: "Ozuna — Brutal Italy", venue: "Parco Gondar", type: "biglietto", qty: 4, total: 180, date: "2026-06-22T16:40", status: "confermata", code: "NL-771203" },
  { id: "b3", user: "Giulia P.", event: "Beach Party al Tramonto", venue: "Marina Beach Club", type: "tavolo", qty: 6, total: 240, date: "2026-06-22T15:05", status: "in attesa", code: "RS-118822" },
  { id: "b4", user: "Davide M.", event: "Aperitivo & Live Music", venue: "Aperitivo Centrale", type: "biglietto", qty: 1, total: 8, date: "2026-06-21T20:30", status: "usata", code: "NL-220945" },
  { id: "b5", user: "Chiara K.", event: "Opening Season — House Night", venue: "Rooftop Etna", type: "tavolo", qty: 8, total: 520, date: "2026-06-21T19:50", status: "confermata", code: "RS-540021" },
  { id: "b6", user: "Aurora T.", event: "Ozuna — Brutal Italy", venue: "Parco Gondar", type: "biglietto", qty: 3, total: 135, date: "2026-06-21T18:22", status: "confermata", code: "NL-883410" },
];

// KPI derivati
export function kpis() {
  const incasso = bookings.reduce((s, b) => s + b.total, 0);
  const biglietti = bookings.reduce((s, b) => s + b.qty, 0);
  return {
    incasso,
    biglietti,
    serate: events.length,
    pr: prUsers.filter((p) => p.role === "pr").length,
    prenotazioni: bookings.length,
  };
}

// Incassi per giorno (per il grafico)
export const incassiSettimana = [
  { g: "Lun", v: 320 }, { g: "Mar", v: 540 }, { g: "Mer", v: 410 },
  { g: "Gio", v: 880 }, { g: "Ven", v: 1450 }, { g: "Sab", v: 2100 }, { g: "Dom", v: 1240 },
];

/* ─── Dati per le nuove sezioni ─── */

export interface AppUser {
  id: string; name: string; city: string; age: number; joined: string; nights: number; verified: boolean;
}
export const appUsers: AppUser[] = [
  { id: "a1", name: "Sofia Russo", city: "Catania", age: 24, joined: "2026-05-12", nights: 28, verified: true },
  { id: "a2", name: "Matteo Greco", city: "Catania", age: 27, joined: "2026-05-20", nights: 19, verified: true },
  { id: "a3", name: "Giulia Conti", city: "Gallipoli", age: 23, joined: "2026-06-01", nights: 12, verified: false },
  { id: "a4", name: "Davide Marino", city: "Catania", age: 29, joined: "2026-04-30", nights: 41, verified: true },
  { id: "a5", name: "Chiara Bruno", city: "Taormina", age: 25, joined: "2026-06-10", nights: 6, verified: false },
  { id: "a6", name: "Aurora De Luca", city: "Gallipoli", age: 27, joined: "2026-06-14", nights: 9, verified: true },
];

export interface CheckIn { venue: string; city: string; peopleNow: number; level: number; }
export const checkins: CheckIn[] = [
  { venue: "Rooftop Etna", city: "Catania", peopleNow: 312, level: 88 },
  { venue: "Parco Gondar", city: "Gallipoli", peopleNow: 1240, level: 95 },
  { venue: "Marina Beach Club", city: "Catania", peopleNow: 180, level: 64 },
  { venue: "Aperitivo Centrale", city: "Catania", peopleNow: 70, level: 42 },
  { venue: "Tunnel Club", city: "Catania", peopleNow: 240, level: 76 },
];

export interface Prive {
  id: string; title: string; host: string; city: string; venue: string; when: string;
  spotsTaken: number; spotsTotal: number; requirements: string;
}
export const prives: Prive[] = [
  { id: "p1", title: "Tavolo VIP — cerchiamo 2 ragazze", host: "Luca & co.", city: "Catania", venue: "Rooftop Etna", when: "Stasera 23:30", spotsTaken: 4, spotsTotal: 6, requirements: "21-30 · ragazze · verificato · budget €40+" },
  { id: "p2", title: "Barca al tramonto", host: "Sara", city: "Gallipoli", venue: "Sunset Sailing", when: "Dom 18:30", spotsTaken: 6, spotsTotal: 10, requirements: "23-38 · misto · verificato" },
  { id: "p3", title: "Pre-serata in centro", host: "Marco", city: "Catania", venue: "Aperitivo Centrale", when: "Ven 20:00", spotsTaken: 3, spotsTotal: 8, requirements: "18-28 · misto" },
];

export interface Payment { id: string; to: string; type: "Locale" | "PR"; amount: number; date: string; status: "pagato" | "in attesa"; }
export const payments: Payment[] = [
  { id: "pm1", to: "Rooftop Etna", type: "Locale", amount: 1820, date: "2026-06-21", status: "pagato" },
  { id: "pm2", to: "Marco Ventura", type: "PR", amount: 640, date: "2026-06-21", status: "in attesa" },
  { id: "pm3", to: "Parco Gondar", type: "Locale", amount: 4250, date: "2026-06-20", status: "pagato" },
  { id: "pm4", to: "Sara Pulvirenti", type: "PR", amount: 280, date: "2026-06-20", status: "in attesa" },
];

export interface CityStat { city: string; users: number; events: number; incasso: number; }
export const cityStats: CityStat[] = [
  { city: "Catania", users: 4820, events: 34, incasso: 28400 },
  { city: "Gallipoli", users: 3110, events: 21, incasso: 41200 },
  { city: "Taormina", users: 1450, events: 12, incasso: 9800 },
  { city: "Riccione", users: 2240, events: 18, incasso: 15600 },
  { city: "Milano Marittima", users: 1980, events: 15, incasso: 12300 },
];

// Vendite per categoria (per grafico statistiche)
export const venditePerCategoria = [
  { g: "Serata", v: 1840 }, { g: "Concerto", v: 2600 }, { g: "Beach", v: 980 },
  { g: "Aperitivo", v: 540 }, { g: "Festival", v: 1720 },
];
