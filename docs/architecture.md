# Architettura & Roadmap — Nightlife Platform

## Visione

App mobile (iOS/Android) che risponde a: *"Dove conviene andare stasera, vicino a
me, dove c'è gente, quanto costa, chi ci va e con chi posso andarci?"*.

## Componenti

```
┌─────────────┐     ┌──────────────────────┐     ┌──────────────────┐
│ App mobile  │────▶│  API (NestJS)        │────▶│ Postgres+PostGIS │
│ React Native│     │  moduli di dominio   │     │ (Supabase)       │
└─────────────┘     │                      │     └──────────────────┘
┌─────────────┐     │  ├ AI Data Engine ───┼────▶ OpenAI / scraping
│ Dashboard   │────▶│  ├ Stripe            │     ┌──────────────────┐
│ admin (web) │     │  └ Night Score / Match│────▶│ Redis (cache/RT) │
└─────────────┘     └──────────────────────┘     └──────────────────┘
```

## Decisioni di stack

- **TypeScript end-to-end** (RN + NestJS): tipi condivisi, un solo linguaggio.
- **PostGIS** per la geolocalizzazione: query `ST_DWithin` su indice GIST → "nearby"
  reale in metri, scalabile a milioni di righe.
- **JWT stateless** (access breve + refresh lungo); revoca refresh via deny-list
  Redis nello strato auth avanzato.
- **Moduli isolati**: ogni dominio è un modulo Nest con confine chiaro e testabile.

## Modello dati

Vedi `backend/prisma/schema.prisma`. Entità: `users, venues, events, event_interests,
prs, pr_venues, tables, table_members, groups, group_members, chats, chat_members,
messages, payments, reports`. Posizione su `users`/`venues` come `geography(Point,4326)`.

## Algoritmi

- **Night Score** (`night-score.service.ts`): media pesata 0–100 di segnali
  (social, bookings, conferme, attività utenti, storico, prezzo/valore, meteo).
  Funzione pura testata; `recomputeForEvent` la alimenta dal DB.
- **Matching** (`matching.service.ts`): compatibilità 0–1 tra profili (musica,
  interessi, età, budget, lingua, trust). Funzione pura testata.

## Roadmap a strati

1. **Fondamenta** ✅ (questo): schema DB, auth, moduli cablati, geo `nearby`,
   Night Score/Matching, health, Swagger, seed, test.
2. **Core dominio**: rifinire Venues/Events, filtri home ("vicino a te", "top
   stasera", "aperitivi"), ricalcolo Night Score schedulato.
3. **Social**: chat **realtime** (WebSocket/Gateway), inviti, presence.
4. **PR/Locale**: onboarding verificato, dashboard, conferme in tempo reale.
5. **AI Data Engine**: connettori sorgenti → estrazione LLM → geocoding → dedup →
   confidence → upsert evento "non confermato". Il pezzo più sensibile (legale).
6. **Mobile app** (React Native/Expo) sopra le API.
7. **Pagamenti** (Stripe: intent, webhook firmato, quote tavolo, refund) + **admin web**.

## Sicurezza & privacy (principi già cablati, da completare)

- Posizione utente **mai** esposta con precisione ad altri (solo distanza/zona).
- Validazione input globale, rate limiting (Throttler), Helmet, filtro errori che
  non espone stacktrace.
- Moderazione AI dei messaggi + limite messaggi a sconosciuti (strato chat).
- Eventi non confermati con badge "non confermato"; confermati con badge PR/locale.
- 18+, consenso geolocalizzazione, soft-delete + cancellazione account, export dati
  personali (GDPR) — da implementare nello strato compliance.
```
