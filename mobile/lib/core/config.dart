/// Configurazione globale dell'app.
class AppConfig {
  /// URL base del backend (NestJS). In locale: http://localhost:3000/api
  /// Su emulatore Android usa 10.0.2.2 al posto di localhost.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );

  /// Quando true l'app mostra dati DEMO senza chiamare il backend.
  /// Utile per vedere subito l'app (es. `flutter run -d chrome`).
  /// Passa --dart-define=USE_MOCK=false quando il backend è collegato.
  static const bool useMock =
      bool.fromEnvironment('USE_MOCK', defaultValue: true);

  // ─── Firebase (progetto NOX Official) ───
  static const String firebaseProjectId = String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: 'nox-official');

  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'AIzaSyCbOIoXmMWkKVqFBOhr58-9W1FMOg3wH_s',
  );

  /// OTP telefono: gestito dal backend cloud (Twilio Verify),
  /// quindi nessuna chiave SMS è presente nel client.

  /// Collezione Firestore con i locali/spot.
  static const String firestoreCollection = 'locali';

  /// True se Firestore è configurato: l'app prova a leggere da lì,
  /// con fallback automatico sui dati demo se fallisce o è vuoto.
  static bool get useFirestore =>
      firebaseProjectId.isNotEmpty && firebaseApiKey.isNotEmpty;

  /// Centro mappa di default (Catania) finché non c'è la posizione GPS.
  static const double defaultLat = 37.5079;
  static const double defaultLng = 15.083;
}
