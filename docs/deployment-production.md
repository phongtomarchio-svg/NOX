# Deploy produzione (automatico, senza PC acceso)

Obiettivo: avere backend + OTP sempre disponibili in cloud, senza dipendere da un computer locale.

## 1) Preparare Twilio Verify (una volta sola)

1. Crea (o usa) un account Twilio.
2. Apri **Verify > Services**.
3. Crea un servizio Verify (canale SMS).
4. Copia questi valori:
   - `TWILIO_ACCOUNT_SID`
   - `TWILIO_AUTH_TOKEN`
   - `TWILIO_VERIFY_SERVICE_SID`

## 2) Deploy backend cloud (Render o Railway)

Questa repo include già i file pronti:

- `backend/Dockerfile`
- `render.yaml`
- `railway.json`

### Opzione A: Render

1. Crea un nuovo Blueprint Service da repository.
2. Render leggerà `render.yaml`.
3. Inserisci le variabili ambiente richieste:
   - `DATABASE_URL`
   - `DIRECT_URL` (se disponibile)
   - `JWT_ACCESS_SECRET`
   - `JWT_REFRESH_SECRET`
   - `TWILIO_ACCOUNT_SID`
   - `TWILIO_AUTH_TOKEN`
   - `TWILIO_VERIFY_SERVICE_SID`
   - `CORS_ORIGINS` (domini app separati da virgola)
4. Deploy.

Nota: il container esegue automaticamente `prisma migrate deploy` e `prisma db execute` su `prisma/sql/postgis.sql` ad ogni avvio (idempotente), quindi non devi lanciare SQL manualmente.

### Opzione B: Railway

1. Crea un nuovo progetto da repository.
2. Railway userà `railway.json` + `backend/Dockerfile`.
3. Inserisci le stesse variabili ambiente del blocco Render.
4. Deploy.

Nota: anche su Railway il bootstrap DB/PostGIS viene eseguito automaticamente all'avvio del container.

## 3) URL backend pubblico

Dopo il deploy avrai un URL tipo:

- `https://your-backend-domain/api`

Verifica:

- `GET https://your-backend-domain/api/health`
- `POST https://your-backend-domain/api/auth/phone/send-code`
- `POST https://your-backend-domain/api/auth/phone/verify-code`

## 4) Build app multipiattaforma (una pipeline, non sul telefono utente)

Per le build finali, imposta:

- `USE_MOCK=false`
- `API_BASE_URL=https://your-backend-domain/api`

Esempi:

```bash
# Android
flutter build appbundle \
  --dart-define=USE_MOCK=false \
  --dart-define=API_BASE_URL=https://your-backend-domain/api

# iOS
flutter build ipa \
  --dart-define=USE_MOCK=false \
  --dart-define=API_BASE_URL=https://your-backend-domain/api

# Web
flutter build web \
  --dart-define=USE_MOCK=false \
  --dart-define=API_BASE_URL=https://your-backend-domain/api

# Windows
flutter build windows \
  --dart-define=USE_MOCK=false \
  --dart-define=API_BASE_URL=https://your-backend-domain/api

# macOS
flutter build macos \
  --dart-define=USE_MOCK=false \
  --dart-define=API_BASE_URL=https://your-backend-domain/api

# Linux
flutter build linux \
  --dart-define=USE_MOCK=false \
  --dart-define=API_BASE_URL=https://your-backend-domain/api
```

## 5) Risultato finale

- utenti su iOS/Android/Web/Desktop usano la stessa API cloud;
- OTP SMS gestito da Twilio Verify lato backend;
- nessun comando da eseguire sui dispositivi utenti;
- nessun PC locale da tenere acceso.
