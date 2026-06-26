# Nightlife — App mobile (Flutter)

App cross-platform (iOS / Android / Web) che consuma le API del backend.
Schermate MVP: **Home "Dove andiamo stasera?"**, **Mappa** eventi, **Dettaglio** evento,
**Profilo**. Tema scuro "nightlife".

## Vederla SUBITO (più veloce, senza telefono)

Con dati demo già dentro (`USE_MOCK=true` di default), nel browser:

```bash
cd mobile
flutter pub get
flutter run -d chrome
```

## Collegarla al backend vero

1. Avvia il backend (vedi `../backend/README.md`) → gira su `http://localhost:3000/api`.
2. Lancia l'app disattivando i dati demo:

```bash
flutter run -d chrome \
  --dart-define=USE_MOCK=false \
  --dart-define=API_BASE_URL=http://localhost:3000/api
```

> Su **emulatore Android** usa `http://10.0.2.2:3000/api` (localhost del Mac).

## Sul telefono vero

- **iPhone**: serve Xcode (App Store) → `flutter run` con iPhone collegato/registrato.
- **Android**: serve Android Studio + device in modalità sviluppatore → `flutter run`.

## Struttura

```
lib/
  core/      config (URL API, mock), theme, api_client, router
  models/    event
  data/      demo_data (Catania)
  services/  events_service (demo o backend)
  features/  home (+ shell bottom-nav), events (dettaglio), map, profile
  widgets/   event_card
```

I dati demo permettono di vedere l'app senza backend; basta `--dart-define=USE_MOCK=false`
per passare ai dati reali appena il backend è collegato.
