import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event.dart';
import '../core/secrets.dart';

/// Cerca eventi su internet via SerpApi (Google Events).
/// Strategia:
///   1) Prova il proxy locale (http://localhost:3001) — utile in dev.
///   2) Se il proxy non risponde (non è avviato), chiama SerpApi direttamente.
///      SerpApi supporta CORS, quindi funziona anche da browser.
///   3) Se anche la chiamata diretta fallisce, rilancia l'errore.
class SerpApiService {
  SerpApiService._();
  static final SerpApiService instance = SerpApiService._();

  static const _proxyBase = 'http://localhost:3001';

  /// [dateOffset]: 0 = oggi, 1 = domani, 2 = dopodomani, 3 = +3 giorni.
  Future<List<NightEvent>> discoverByQuery(
      String query, String city, {int dateOffset = 0}) async {
    // 1) Prova proxy locale
    try {
      final uri = Uri.parse('$_proxyBase/discover').replace(
          queryParameters: {'city': city, 'q': query, 'd': '$dateOffset'});
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode < 400) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = data['events'] as List<dynamic>? ?? [];
        return list
            .map((e) => NightEvent.fromSerpApi(e as Map<String, dynamic>, city))
            .toList();
      }
    } catch (_) {
      // Proxy non avviato — passa al fallback diretto.
    }

    // 2) Chiamata diretta a SerpApi
    if (serpApiKey.isEmpty) {
      throw SerpApiException(
          'Chiave SerpApi mancante. Aggiorna lib/core/secrets.dart.');
    }
    return _fetchDirect(query, city, dateOffset: dateOffset);
  }

  Future<List<NightEvent>> discoverDiscotecaTonight(String city) =>
      discoverByQuery('discoteca', city, dateOffset: 0);

  /// Formatta la data italiana per la query (es. "27 giugno 2026").
  static String _italianDate(int offsetDays) {
    final date = DateTime.now().add(Duration(days: offsetDays));
    const months = [
      '', 'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno',
      'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  Future<List<NightEvent>> _fetchDirect(String query, String city,
      {int dateOffset = 0}) async {
    // Per date future inseriamo la data nella query per restringere i risultati.
    // Per oggi usiamo htichips=date,today che è più preciso.
    String q;
    Map<String, String> extra = {};
    if (dateOffset == 0) {
      q = '$query $city';
      extra = {'htichips': 'date,today'};
    } else if (dateOffset == 1) {
      q = '$query $city domani';
      extra = {'htichips': 'date,tomorrow'};
    } else {
      final dateStr = _italianDate(dateOffset);
      q = '$query $city $dateStr';
    }

    final uri = Uri.https('serpapi.com', '/search.json', {
      'engine': 'google_events',
      'q': q,
      'hl': 'it',
      'gl': 'it',
      ...extra,
      'api_key': serpApiKey,
    });

    final http.Response res;
    try {
      res = await http.get(uri).timeout(const Duration(seconds: 20));
    } catch (e) {
      throw SerpApiException(
          'Impossibile connettersi a SerpApi. Controlla la connessione.');
    }

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw SerpApiException('Chiave SerpApi non valida o scaduta.');
    }
    if (res.statusCode >= 400) {
      // Prova a leggere il messaggio di errore da SerpApi
      try {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final msg = body['error']?.toString() ?? 'Errore ${res.statusCode}';
        throw SerpApiException(msg);
      } catch (_) {
        throw SerpApiException('Errore SerpApi (${res.statusCode}).');
      }
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = data['events_results'] as List<dynamic>? ?? [];
    return results
        .map((e) => NightEvent.fromSerpApi(e as Map<String, dynamic>, city))
        .toList();
  }
}

class SerpApiException implements Exception {
  final String message;
  SerpApiException(this.message);
  @override
  String toString() => message;
}
