# Nightlife — Backend API

Backend della piattaforma nightlife / eventi / tavoli / social matching.
**Strato 1 (fondamenta)**: NestJS + Prisma + Postgres/PostGIS, auth JWT, moduli di
dominio cablati, query geo `nearby`, Night Score e Matching come algoritmi reali.

## Stack

- **NestJS** (TypeScript) — API modulare
- **Prisma** — ORM + migrations
- **PostgreSQL + PostGIS** — dati + geolocalizzazione (es. Supabase)
- **JWT** (access + refresh) con Argon2 per le password
- **class-validator / zod** — validazione DTO ed env
- **Swagger** — documentazione API su `/docs`

## Avvio rapido

```bash
cd backend
cp .env.example .env          # compila DB/JWT + variabili Twilio Verify
npm install
npm run prisma:generate
npm run prisma:migrate        # crea le tabelle
psql "$DATABASE_URL" -f prisma/sql/postgis.sql   # estensione PostGIS + indici GIST + trigger
npm run db:seed               # dati demo (Catania)
npm run start:dev             # http://localhost:3000/api  — docs su /docs
```

> PostGIS: Prisma non gestisce i tipi `geography`. Le tabelle si creano con Prisma,
> poi `prisma/sql/postgis.sql` aggiunge estensione, indici spaziali GIST e i trigger
> che tengono `location` allineata a lat/lng. Le query `nearby` usano `ST_DWithin`.

## Endpoint già attivi (MVP strato 1)

| Metodo    | Path                                                     | Auth      | Descrizione                         |
| --------- | -------------------------------------------------------- | --------- | ----------------------------------- |
| GET       | `/api/health`                                            | —         | Stato servizio + DB                 |
| POST      | `/api/auth/register`                                     | —         | Registrazione                       |
| POST      | `/api/auth/login`                                        | —         | Login → access/refresh token        |
| POST      | `/api/auth/phone/send-code`                              | —         | Invia OTP SMS (Twilio Verify)       |
| POST      | `/api/auth/phone/verify-code`                            | —         | Verifica OTP SMS (Twilio Verify)    |
| POST      | `/api/auth/verify-phone`                                 | JWT       | Verifica telefono legacy (compat)   |
| GET       | `/api/users/me`                                          | JWT       | Profilo completo                    |
| GET       | `/api/users/:id`                                         | JWT       | Profilo pubblico                    |
| POST      | `/api/users/report`                                      | JWT       | Segnala utente                      |
| GET       | `/api/venues/nearby?lat=&lng=&radius=`                   | —         | Locali vicini (PostGIS)             |
| GET       | `/api/venues/:id` / `/api/venues/:id/events`             | —         | Dettaglio / eventi                  |
| GET       | `/api/events/today`                                      | —         | Eventi di stasera (per Night Score) |
| GET       | `/api/events/nearby?lat=&lng=`                           | —         | Eventi vicini (PostGIS)             |
| POST      | `/api/events/:id/interested`                             | JWT       | Segna interesse                     |
| POST      | `/api/tables` · `/api/tables/:id/join` · `/leave`        | JWT       | Tavoli                              |
| GET       | `/api/tables/event/:eventId`                             | —         | Tavoli di un evento                 |
| POST      | `/api/groups` · `/api/groups/:id/join` · `/leave`        | JWT       | Gruppi serata                       |
| GET/POST  | `/api/chats` · `/api/chats/:id/messages`                 | JWT       | Chat REST                           |
| POST      | `/api/prs/profile` · `PATCH /api/prs/events/:id/confirm` | JWT       | PR                                  |
| POST      | `/api/payments/create-intent` · `GET /history`           | JWT       | Pagamenti (stub Stripe)             |
| GET/PATCH | `/api/admin/...`                                         | JWT+ADMIN | Moderazione                         |

## Test

```bash
npm test          # unit (Night Score, Matching — funzioni pure)
```

## Struttura

```
src/
  config/      env validata (zod)
  common/      filtri, dto paginazione, decorator/guard riusabili
  prisma/      PrismaService globale
  modules/     auth users venues events prs tables groups chat
               payments admin night-score matching ingestion health
prisma/        schema.prisma, sql/postgis.sql, seed.ts
```

Vedi `../docs/architecture.md` per architettura completa e roadmap a strati.
Per deploy cloud + build multipiattaforma: `../docs/deployment-production.md`.
