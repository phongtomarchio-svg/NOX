import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event.dart';
import '../models/category.dart';

class TrackedVenue {
  final String name;
  final String url;
  final String city;
  final String address;
  final String scrapeType;

  const TrackedVenue({
    required this.name,
    required this.url,
    required this.city,
    this.address = '',
    this.scrapeType = 'xceed',
  });
}

/// Scraper siti specifici.
/// Strategia: prima scarica la pagina CITTÀ xceed.me (tutti gli eventi in un
/// colpo), poi integra con le pagine singolo venue per le immagini.
class VenueScraper {
  VenueScraper._();
  static final VenueScraper instance = VenueScraper._();

  /// ─── Venue individuali monitorati ───────────────────────────────────────
  /// Il tipo 'xceed' funziona per qualsiasi venue xceed.me.
  static final List<TrackedVenue> trackedVenues = [
    const TrackedVenue(
      name: 'Afrobar',
      url: 'https://xceed.me/it/catania/venue/afrobar',
      city: 'Catania',
      address: 'Viale Presidente Kennedy, 47',
    ),
    const TrackedVenue(
      name: 'Bellatrix Club',
      url: 'https://xceed.me/it/catania/venue/bellatrix-club',
      city: 'Catania',
      address: 'Via Acicastello, 40',
    ),
    const TrackedVenue(
      name: 'Lua Beach',
      url: 'https://xceed.me/it/catania/venue/lua-beach',
      city: 'Catania',
      address: 'Viale Presidente Kennedy, 1',
    ),
    const TrackedVenue(
      name: 'Afrobar (TicketSMS)',
      url: 'https://www.ticketsms.it/it/performer/teenage-dream',
      city: 'Catania',
      address: 'Viale Presidente Kennedy, 47',
      scrapeType: 'ticketsms',
    ),
    const TrackedVenue(
      name: 'TicketNation Concerti',
      url: 'https://www.ticketnation.it/concerti',
      city: 'Catania',
      scrapeType: 'jsonld',
    ),
    const TrackedVenue(
      name: 'Clubbing App Events',
      url: 'https://events.clubbingapp.it/',
      city: 'Catania',
      scrapeType: 'jsonld',
    ),
    const TrackedVenue(
      name: 'Resident Advisor',
      url: 'https://it.ra.co/events/it/catania',
      city: 'Catania',
      scrapeType: 'jsonld',
    ),
    const TrackedVenue(
      name: 'Shotgun',
      url: 'https://shotgun.live/en',
      city: 'Catania',
      scrapeType: 'jsonld',
    ),
    const TrackedVenue(
      name: 'DICE',
      url: 'https://dice.fm/',
      city: 'Catania',
      scrapeType: 'jsonld',
    ),
    const TrackedVenue(
      name: 'Eventbrite Catania',
      url: 'https://www.eventbrite.it/d/italy--catania/events/',
      city: 'Catania',
      scrapeType: 'jsonld',
    ),
  ];

  /// ─── Pagine città ────────────────────────────────────────────────────────
  /// Ogni URL di città restituisce tutti gli eventi di quell'area.
  static const Map<String, String> _cityUrls = {
    'catania': 'https://xceed.me/it/catania',
  };
  // ─────────────────────────────────────────────────────────────────────────

  static const _headers = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'Accept-Language': 'it-IT,it;q=0.9,en;q=0.8',
  };

  /// Scarica tutti gli eventi futuri per la [city] richiesta.
  /// Strategia: venue singoli in parallelo (fonte più affidabile) +
  /// pagina città come supplemento se i venue non danno immagini.
  Future<List<NightEvent>> fetchAll({String? city}) async {
    final cityKey = (city ?? 'catania').toLowerCase();
    final cityLabel = city ?? 'Catania';

    final venueList = city == null
        ? trackedVenues
        : trackedVenues.where((v) => v.city.toLowerCase() == cityKey).toList();

    final results = <NightEvent>[];

    // 1) Fetch venue singoli in parallelo
    await Future.wait(venueList.map((v) async {
      try {
        final evs = await _scrapeByType(v);
        results.addAll(evs);
      } catch (_) {}
    }));

    // 2) Supplementa con la pagina città (può aggiungere venue non in lista)
    final cityUrl = _cityUrls[cityKey];
    if (cityUrl != null) {
      try {
        final cityEvents = await _scrapeCity(cityUrl, cityLabel);
        for (final e in cityEvents) {
          if (!results.any((r) =>
              r.title.toLowerCase() == e.title.toLowerCase() &&
              r.venueName.toLowerCase() == e.venueName.toLowerCase())) {
            results.add(e);
          }
        }
      } catch (_) {}
    }

    // 3) Filtra passati e ordina per data
    final now = DateTime.now();
    final upcoming =
        results.where((e) => e.start == null || e.start!.isAfter(now)).toList()
          ..sort((a, b) {
            if (a.start == null && b.start == null) return 0;
            if (a.start == null) return 1;
            if (b.start == null) return -1;
            return a.start!.compareTo(b.start!);
          });

    // 4) Deduplica
    final seen = <String>{};
    return upcoming
        .where((e) {
          final key =
              '${e.title.toLowerCase()}|${e.start?.toIso8601String() ?? e.venueName}';
          return seen.add(key);
        })
        .map(_withAutoCategory)
        .toList();
  }

  // ─── Scraper pagina città ────────────────────────────────────────────────
  Future<List<NightEvent>> _scrapeCity(String url, String city) async {
    final res = await http
        .get(Uri.parse(url), headers: _headers)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 400) {
      throw ScraperException('City page HTTP ${res.statusCode}');
    }

    final body = res.body;
    final imgPool = _extractImgUrls(body);

    // Prova __NEXT_DATA__ prima
    final ndMatch = RegExp(
      r'<script id="__NEXT_DATA__" type="application/json">([\s\S]*?)</script>',
    ).firstMatch(body);

    if (ndMatch != null) {
      try {
        final events = _parseCityNextData(ndMatch.group(1)!, city, imgPool);
        if (events.isNotEmpty) return events;
      } catch (_) {}
    }

    // Fallback: testo HTML della pagina città
    return _parseCityText(body, city, imgPool);
  }

  List<NightEvent> _parseCityNextData(
      String jsonStr, String city, List<String> imgPool) {
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final pageProps = _dig(data, ['props', 'pageProps']);
    if (pageProps is! Map<String, dynamic>) return [];

    List<dynamic>? raw;
    for (final path in [
      ['events'],
      ['upcomingEvents'],
      ['cityEvents'],
      ['data', 'events'],
      ['dehydratedState'],
    ]) {
      final found = _dig(pageProps, path);
      if (found is List && found.isNotEmpty) {
        raw = found;
        break;
      }
    }
    raw ??= _findEventsList(pageProps);
    if (raw == null || raw.isEmpty) return [];

    final events = <NightEvent>[];
    int imgIdx = 0;
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      final ev = _cityItemToNightEvent(item, city, imgPool, imgIdx);
      if (ev != null) {
        events.add(ev);
        imgIdx++;
      }
    }
    return events;
  }

  NightEvent? _cityItemToNightEvent(
      Map<String, dynamic> e, String city, List<String> imgPool, int idx) {
    final title = e['name']?.toString() ?? e['title']?.toString();
    if (title == null || title.isEmpty) return null;

    final venueName = (e['venue'] is Map
            ? (e['venue'] as Map)['name']?.toString()
            : e['venueName']?.toString()) ??
        '';

    final rawDate = e['startDate'] ?? e['startTime'] ?? e['date'];
    DateTime? start;
    if (rawDate is String) start = DateTime.tryParse(rawDate);
    if (rawDate is int) {
      start = DateTime.fromMillisecondsSinceEpoch(rawDate * 1000);
    }

    String? img;
    for (final key in [
      'coverImageUrl',
      'imageUrl',
      'image',
      'thumbnail',
      'cover'
    ]) {
      final v = e[key];
      if (v is String && v.startsWith('http')) {
        img = v;
        break;
      }
      if (v is Map) {
        final u = v['url'] ?? v['src'];
        if (u is String && u.startsWith('http')) {
          img = u;
          break;
        }
      }
    }
    img ??= idx < imgPool.length ? imgPool[idx] : null;

    // Indirizzo dal payload; se manca usa il fallback del venue tracciato.
    final rawAddress =
        e['venue'] is Map ? (e['venue'] as Map)['address'] : null;
    final parsedAddress =
        rawAddress == null ? '' : rawAddress.toString().trim();
    final address = parsedAddress.isNotEmpty
        ? parsedAddress
        : _addressFromTrackedVenue(venueName);

    return NightEvent(
      id: 'xceed_city_${title.hashCode}_${start?.millisecondsSinceEpoch ?? 0}',
      title: title,
      venueName: venueName.isNotEmpty ? venueName : city,
      category: SpotCategory.serata,
      eventType: 'PARTY',
      city: city,
      address: address,
      imageUrl: img,
      start: start,
      externalLink: 'https://xceed.me/it/${city.toLowerCase()}',
      prConfirmed: true,
      nightScore: 75,
    );
  }

  /// Parsing testuale della pagina città (fallback).
  List<NightEvent> _parseCityText(
      String html, String city, List<String> imgPool) {
    final text = _stripTags(html);
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // Pattern date sezione: "## Oggi, 25 Giu" o "## Sab, 4 Lug"
    final sectionRx = RegExp(
      r'^(?:##\s*)?(?:Oggi|Domani|Lun|Mar|Mer|Gio|Ven|Sab|Dom)[,\s]+(\d{1,2})\s+'
      r'(Gen|Feb|Mar|Apr|Mag|Giu|Lug|Ago|Set|Ott|Nov|Dic)',
      caseSensitive: false,
    );

    // Pattern inline in lista (es. "Dom 12 Lug, 6:00pm")
    final inlineRx = RegExp(
      r'(Lun|Mar|Mer|Gio|Ven|Sab|Dom)\s+(\d{1,2})\s+'
      r'(Gen|Feb|Mar|Apr|Mag|Giu|Lug|Ago|Set|Ott|Nov|Dic)[,\s]*(\d{1,2}:\d{2}(?:am|pm))?',
      caseSensitive: false,
    );

    final events = <NightEvent>[];
    DateTime? currentDate;
    int imgIdx = 0;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      // Nuova sezione data
      if (sectionRx.hasMatch(line)) {
        currentDate = _parseItalianDate(line);
        continue;
      }

      // Riga con data inline (tipo lista eventi)
      if (inlineRx.hasMatch(line)) {
        currentDate = _parseItalianDate(line);
        // Titolo subito dopo
        String? title;
        String venueName = '';
        for (int j = i + 1; j < i + 5 && j < lines.length; j++) {
          final next = lines[j];
          if (!inlineRx.hasMatch(next) &&
              !sectionRx.hasMatch(next) &&
              next.length > 3) {
            if (title == null) {
              title = next;
            } else if (venueName.isEmpty &&
                trackedVenues.any(
                    (v) => next.toLowerCase().contains(v.name.toLowerCase()))) {
              venueName = next;
              break;
            }
          }
        }
        if (title != null) {
          events.add(_makeTextEvent(
              title, venueName, currentDate, city, imgPool, imgIdx++));
        }
        continue;
      }

      // Titolo sotto una sezione data già impostata
      if (currentDate != null &&
          !sectionRx.hasMatch(line) &&
          line.length > 3 &&
          !line.startsWith('##') &&
          !_looksLikeVenueName(line) &&
          !_looksLikeMeta(line)) {
        // La riga successiva potrebbe essere il venue name
        String venueName = '';
        if (i + 1 < lines.length) {
          final next = lines[i + 1];
          if (_looksLikeVenueName(next)) venueName = next;
        }
        events.add(_makeTextEvent(
            line, venueName, currentDate, city, imgPool, imgIdx++));
        currentDate = null; // consuma la data per non duplicare
      }
    }

    return events;
  }

  NightEvent _makeTextEvent(String title, String venueName, DateTime? start,
      String city, List<String> imgPool, int imgIdx) {
    final venue = trackedVenues.firstWhere(
        (v) => venueName.toLowerCase().contains(v.name.toLowerCase()),
        orElse: () => TrackedVenue(name: venueName, url: '', city: city));

    return NightEvent(
      id: 'xceed_${city}_${title.hashCode}_${start?.millisecondsSinceEpoch ?? venueName.hashCode}',
      title: title,
      venueName: venueName.isNotEmpty ? venueName : city,
      category: SpotCategory.serata,
      eventType: 'PARTY',
      city: city,
      address: venue.address,
      imageUrl: imgIdx < imgPool.length ? imgPool[imgIdx] : null,
      start: start,
      externalLink: 'https://xceed.me/it/${city.toLowerCase()}',
      prConfirmed: true,
      nightScore: 75,
    );
  }

  bool _looksLikeVenueName(String s) {
    return trackedVenues
            .any((v) => s.toLowerCase().contains(v.name.toLowerCase())) ||
        RegExp(r'^[A-Z][a-zA-Z\s]+(?:Club|Beach|Bar|Disco|Lounge)?$')
            .hasMatch(s);
  }

  bool _looksLikeMeta(String s) {
    return s.startsWith('Da ') ||
        s.contains('€') ||
        s.length < 3 ||
        RegExp(r'^\d').hasMatch(s);
  }

  String _addressFromTrackedVenue(String venueName) {
    final normalized = venueName.toLowerCase().trim();
    if (normalized.isEmpty) return '';
    for (final v in trackedVenues) {
      final known = v.name.toLowerCase();
      if (normalized.contains(known) || known.contains(normalized)) {
        return v.address;
      }
    }
    return '';
  }

  NightEvent _withAutoCategory(NightEvent e) {
    final inferred = _inferCategoryAndType(
      title: e.title,
      venueName: e.venueName,
      address: e.address,
      source: e.externalLink,
    );
    if (e.category == inferred.$1 && e.eventType == inferred.$2) return e;
    return NightEvent(
      id: e.id,
      title: e.title,
      venueName: e.venueName,
      category: inferred.$1,
      eventType: inferred.$2,
      musicType: e.musicType,
      priceMin: e.priceMin,
      priceMax: e.priceMax,
      nightScore: e.nightScore,
      rating: e.rating,
      prConfirmed: e.prConfirmed,
      imageUrl: e.imageUrl,
      start: e.start,
      lat: e.lat,
      lng: e.lng,
      distanceM: e.distanceM,
      city: e.city,
      targetAge: e.targetAge,
      ageBand: e.ageBand,
      spesa: e.spesa,
      crowd: e.crowd,
      address: e.address,
      externalLink: e.externalLink,
      dateText: e.dateText,
      saltaFila: e.saltaFila,
      tavolo: e.tavolo,
      prive: e.prive,
    );
  }

  (SpotCategory, String) _inferCategoryAndType({
    required String title,
    required String venueName,
    required String address,
    String? source,
  }) {
    final text =
        '$title $venueName $address ${source ?? ''}'.toLowerCase().trim();

    bool hasAny(List<String> keys) => keys.any((k) => text.contains(k));

    if (hasAny([
      'concerto',
      'live',
      'tour',
      'festival',
      'band',
      'orchestra',
      'arena',
      'villa bellini',
      'palasport',
      'stadio',
      'music fest',
    ])) {
      return (SpotCategory.concerto, 'CONCERT');
    }
    if (hasAny([
      'aperitivo',
      'sunset',
      'spritz',
      'happy hour',
      'cocktail',
      'brunch',
    ])) {
      return (SpotCategory.aperitivo, 'APERITIVO');
    }
    if (hasAny([
      'beach',
      'lido',
      'spiaggia',
      'seafront',
      'pool party',
      'mare',
    ])) {
      return (SpotCategory.beach, 'BEACH');
    }
    if (hasAny([
      'ristorante',
      'dinner',
      'cena',
      'trattoria',
      'degustazione',
      'restaurant',
    ])) {
      return (SpotCategory.ristorante, 'DINING');
    }
    if (hasAny(['boat', 'barca', 'catamarano', 'yacht', 'sailing'])) {
      return (SpotCategory.barca, 'BOAT');
    }
    if (hasAny(['escursione', 'trek', 'hiking', 'tour guidato', 'excursion'])) {
      return (SpotCategory.escursione, 'OUTDOOR');
    }
    if (hasAny(['museo', 'mostra', 'attrazione', 'teatro antico'])) {
      return (SpotCategory.attrazione, 'ATTRACTION');
    }
    return (SpotCategory.serata, 'PARTY');
  }

  // ─── Scraper venue singolo ────────────────────────────────────────────────
  Future<List<NightEvent>> _scrapeByType(TrackedVenue venue) async {
    switch (venue.scrapeType) {
      case 'xceed':
        return _scrapeVenue(venue);
      case 'ticketsms':
        return _scrapeTicketSms(venue);
      case 'jsonld':
        return _scrapeJsonLdSource(venue);
      default:
        return _scrapeVenue(venue);
    }
  }

  // ─── Scraper ticketsms.it ─────────────────────────────────────────────────
  Future<List<NightEvent>> _scrapeTicketSms(TrackedVenue venue) async {
    final fromSitemap = await _scrapeTicketSmsFromSitemap(venue);
    if (fromSitemap.isNotEmpty) return fromSitemap;

    // TicketSMS è Next.js: prova prima /_next/data/ per il JSON puro
    final performerSlug = venue.url.split('/').last;

    // Step 1: fetch la pagina per trovare il buildId
    http.Response? pageRes;
    for (final u in [venue.url, 'https://www.ticketsms.it/it/']) {
      try {
        pageRes = await http.get(Uri.parse(u), headers: {
          ..._headers,
          'Accept': 'text/html,application/xhtml+xml,*/*',
          'Cache-Control': 'no-cache',
        }).timeout(const Duration(seconds: 30));
        if (pageRes.statusCode < 400) break;
      } catch (_) {
        pageRes = null;
      }
    }
    if (pageRes == null) return [];

    final body = pageRes.body;
    final imgPool = _extractImgUrls(body);

    // Step 2: prova __NEXT_DATA__ nella pagina HTML
    final nd = RegExp(r'<script id="__NEXT_DATA__"[^>]*>([\s\S]*?)</script>')
        .firstMatch(body);
    if (nd != null) {
      try {
        final jsonStr = nd.group(1)!;
        final data = jsonDecode(jsonStr) as Map<String, dynamic>;

        // Estrai buildId e prova /_next/data/{buildId}/it/performer/{slug}.json
        final buildId = data['buildId']?.toString();
        if (buildId != null && buildId.isNotEmpty) {
          try {
            final dataUrl =
                'https://www.ticketsms.it/_next/data/$buildId/it/performer/$performerSlug.json';
            final dataRes = await http
                .get(Uri.parse(dataUrl), headers: _headers)
                .timeout(const Duration(seconds: 15));
            if (dataRes.statusCode < 400) {
              final pageData = jsonDecode(dataRes.body) as Map<String, dynamic>;
              final events =
                  _parseTicketSmsJson(pageData['pageProps'] ?? pageData, venue);
              if (events.isNotEmpty) {
                return _addImagesFromPool(events, imgPool);
              }
            }
          } catch (_) {}
        }

        // Fallback: pageProps dalla pagina corrente
        final pp = _dig(data, ['props', 'pageProps']);
        if (pp != null) {
          final events = _parseTicketSmsJson(pp, venue);
          if (events.isNotEmpty) {
            return _addImagesFromPool(events, imgPool);
          }
        }
      } catch (_) {}
    }

    // Step 3: parsing testuale (HTML renderizzato)
    return _parseTicketSmsText(body, venue, imgPool);
  }

  Future<List<NightEvent>> _scrapeTicketSmsFromSitemap(
      TrackedVenue venue) async {
    try {
      final res = await http
          .get(Uri.parse('https://www.ticketsms.it/sitemap.xml'),
              headers: _headers)
          .timeout(const Duration(seconds: 30));
      if (res.statusCode >= 400) return [];

      final xml = res.body;
      final cityToken = '-${venue.city.toLowerCase()}-';
      final locRx = RegExp(r'<loc>([^<]+)</loc>', caseSensitive: false);

      final candidates = <String>[];
      for (final m in locRx.allMatches(xml)) {
        final raw = m.group(1)?.trim() ?? '';
        if (raw.isEmpty) continue;
        final url = raw.replaceAll('&amp;', '&');
        final lower = url.toLowerCase();
        if (!lower.contains('/event/')) continue;
        if (!(lower.contains(cityToken) ||
            lower.contains(venue.city.toLowerCase()))) {
          continue;
        }
        candidates.add(url);
        if (candidates.length >= 250) break;
      }

      final events = <NightEvent>[];
      for (final url in candidates) {
        final parsed = _ticketSmsUrlToEvent(url, venue);
        if (parsed != null) events.add(parsed);
      }
      return events;
    } catch (_) {
      return [];
    }
  }

  NightEvent? _ticketSmsUrlToEvent(String url, TrackedVenue venue) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final eventIndex = uri.pathSegments.indexOf('event');
    if (eventIndex == -1 || eventIndex + 1 >= uri.pathSegments.length) {
      return null;
    }

    final slug = uri.pathSegments[eventIndex + 1];
    final dateMatch = RegExp(r'-(\d{2})-(\d{2})-(\d{4})$').firstMatch(slug);
    if (dateMatch == null) return null;

    final day = int.tryParse(dateMatch.group(1)!);
    final month = int.tryParse(dateMatch.group(2)!);
    final year = int.tryParse(dateMatch.group(3)!);
    if (day == null || month == null || year == null) return null;
    final start = DateTime(year, month, day, 22);

    final stem = slug.substring(0, dateMatch.start);
    final parts = stem.split('-').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return null;

    final cityIndex =
        parts.indexWhere((p) => p.toLowerCase() == venue.city.toLowerCase());
    final titleParts = cityIndex > 0 ? parts.sublist(0, cityIndex) : parts;
    final venueParts = cityIndex >= 0 && cityIndex + 1 < parts.length
        ? parts.sublist(cityIndex + 1)
        : <String>[];

    final title = _humanizeSlug(titleParts.join(' '));
    if (title.isEmpty) return null;

    final fallbackVenueName = venue.name.replaceAll('(TicketSMS)', '').trim();
    final parsedVenueName = _humanizeSlug(venueParts.join(' '));
    final venueName =
        parsedVenueName.isNotEmpty ? parsedVenueName : fallbackVenueName;

    var address = _addressFromTrackedVenue(venueName);
    final lowerVenue = venueName.toLowerCase();
    if (address.isEmpty && lowerVenue.contains('villa bellini')) {
      address = 'Via Etnea, 292, Catania';
    }
    if (address.isEmpty && lowerVenue.contains('afrobar')) {
      address = 'Viale Presidente Kennedy, 47, Catania';
    }
    if (address.isEmpty) address = venue.address;

    return NightEvent(
      id: 'tksms_sitemap_${slug.hashCode}',
      title: title,
      venueName: venueName,
      category: SpotCategory.serata,
      eventType: 'PARTY',
      city: venue.city,
      address: address,
      imageUrl: null,
      start: start,
      externalLink: url,
      prConfirmed: false,
      nightScore: 68,
    );
  }

  String _humanizeSlug(String value) {
    if (value.trim().isEmpty) return '';
    final clean =
        value.replaceAll('-', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    return clean.split(' ').map((w) {
      if (w.isEmpty) return w;
      if (RegExp(r'^\d+$').hasMatch(w)) return w;
      return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
    }).join(' ');
  }

  List<NightEvent> _addImagesFromPool(
      List<NightEvent> events, List<String> pool) {
    if (pool.isEmpty) return events;
    int idx = 0;
    return events.map((e) {
      if (e.imageUrl != null) return e;
      return e.copyWith(imageUrl: idx < pool.length ? pool[idx++] : null);
    }).toList();
  }

  /// Parsing testuale di pagine TicketSMS renderizzate lato server.
  List<NightEvent> _parseTicketSmsText(
      String html, TrackedVenue venue, List<String> imgPool) {
    final text = _stripTags(html);
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // TicketSMS format: "venerdì 26 giugno / 23:00" o "sabato 11 luglio / 21:00"
    final dateRx = RegExp(
      r'(lunedì|martedì|mercoledì|giovedì|venerdì|sabato|domenica)\s+'
      r'(\d{1,2})\s+(gennaio|febbraio|marzo|aprile|maggio|giugno|luglio|'
      r'agosto|settembre|ottobre|novembre|dicembre)\s*/\s*(\d{1,2}:\d{2})',
      caseSensitive: false,
    );

    final events = <NightEvent>[];
    int imgIdx = 0;

    for (int i = 0; i < lines.length; i++) {
      final m = dateRx.firstMatch(lines[i]);
      if (m == null) continue;

      final start = _parseTicketSmsDate(lines[i]);

      // Titolo: cerca nelle righe precedenti (TicketSMS mostra prima il titolo)
      String? title;
      String venueName = venue.name;

      for (int j = i - 1; j >= i - 5 && j >= 0; j--) {
        final prev = lines[j];
        if (prev.length > 3 &&
            !dateRx.hasMatch(prev) &&
            !prev.contains('/') &&
            !_looksLikeMeta(prev)) {
          title = prev;
          break;
        }
      }
      // Cerca venue nella riga successiva alla data
      for (int j = i + 1; j < i + 3 && j < lines.length; j++) {
        final next = lines[j];
        if (_looksLikeVenueName(next)) {
          venueName = next;
          break;
        }
      }

      if (title == null || title.isEmpty) continue;

      final img =
          imgIdx < imgPool.length ? _upgradeImgUrl(imgPool[imgIdx++]) : null;
      events.add(NightEvent(
        id: 'tksms_${title.hashCode}_${start?.millisecondsSinceEpoch ?? i}',
        title: title,
        venueName: venueName,
        category: SpotCategory.serata,
        eventType: 'PARTY',
        city: venue.city,
        address: venue.address,
        imageUrl: img,
        start: start,
        externalLink: venue.url,
        prConfirmed: false,
        nightScore: 72,
      ));
    }
    return events;
  }

  static DateTime? _parseTicketSmsDate(String text) {
    const months = {
      'gennaio': 1,
      'febbraio': 2,
      'marzo': 3,
      'aprile': 4,
      'maggio': 5,
      'giugno': 6,
      'luglio': 7,
      'agosto': 8,
      'settembre': 9,
      'ottobre': 10,
      'novembre': 11,
      'dicembre': 12,
    };
    final rx = RegExp(
      r'(?:lunedì|martedì|mercoledì|giovedì|venerdì|sabato|domenica)\s+'
      r'(\d{1,2})\s+(gennaio|febbraio|marzo|aprile|maggio|giugno|luglio|'
      r'agosto|settembre|ottobre|novembre|dicembre)\s*/\s*(\d{1,2}):(\d{2})',
      caseSensitive: false,
    );
    final m = rx.firstMatch(text);
    if (m == null) return null;

    final day = int.parse(m.group(1)!);
    final month = months[m.group(2)!.toLowerCase()] ?? 1;
    final hour = int.parse(m.group(3)!);
    final minute = int.parse(m.group(4)!);
    int year = DateTime.now().year;

    final now = DateTime.now();
    if (month < now.month || (month == now.month && day < now.day)) year++;

    return DateTime(year, month, day, hour, minute);
  }

  List<NightEvent> _parseTicketSmsJson(dynamic json, TrackedVenue venue) {
    List<dynamic>? items;
    if (json is List) {
      items = json;
    } else if (json is Map<String, dynamic>) {
      items = _findEventsList(json);
    }
    if (items == null || items.isEmpty) return [];
    return items
        .whereType<Map<String, dynamic>>()
        .map((e) {
          final title = e['name']?.toString() ?? e['title']?.toString() ?? '';
          if (title.isEmpty) return null;
          final rawDate = e['date'] ?? e['startDate'] ?? e['start_date'];
          DateTime? start;
          if (rawDate is String) start = DateTime.tryParse(rawDate);
          final img = e['image']?.toString() ?? e['cover']?.toString();
          final loc = e['location'] ?? e['venue'] ?? <String, dynamic>{};
          final address =
              (loc is Map ? (loc['address'] ?? '') : '').toString().trim();
          final venueName = (loc is Map ? (loc['name'] ?? '') : '').toString();
          final resolvedAddress = address.isNotEmpty ? address : venue.address;
          return NightEvent(
            id: 'tksms_${title.hashCode}_${start?.millisecondsSinceEpoch ?? 0}',
            title: title,
            venueName: venueName.isNotEmpty ? venueName : 'TicketSMS Catania',
            category: SpotCategory.serata,
            eventType: 'PARTY',
            city: venue.city,
            address: resolvedAddress,
            imageUrl: img != null && img.startsWith('http') ? img : null,
            start: start,
            externalLink: 'https://www.ticketsms.it/it/events?city=catania',
            prConfirmed: false,
            nightScore: 70,
          );
        })
        .whereType<NightEvent>()
        .toList();
  }

  Future<List<NightEvent>> _scrapeJsonLdSource(TrackedVenue source) async {
    try {
      final res = await http
          .get(Uri.parse(source.url), headers: _headers)
          .timeout(const Duration(seconds: 25));
      if (res.statusCode >= 400) return [];
      final all = _parseJsonLdEvents(res.body, source);
      if (all.isEmpty) return [];

      final cityKey = source.city.toLowerCase();
      return all.where((e) {
        if (cityKey.isEmpty) return true;
        final text =
            '${e.city} ${e.address} ${e.title} ${e.venueName}'.toLowerCase();
        return text.contains(cityKey);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  List<NightEvent> _parseJsonLdEvents(String html, TrackedVenue source) {
    final events = <NightEvent>[];
    final scriptRx = RegExp(
      '<script[^>]*type=[\\\'"]application/ld\\+json[\\\'"][^>]*>([\\s\\S]*?)</script>',
      caseSensitive: false,
    );

    int idx = 0;
    for (final m in scriptRx.allMatches(html)) {
      final raw = (m.group(1) ?? '').trim();
      if (raw.isEmpty) continue;

      dynamic data;
      try {
        data = jsonDecode(raw);
      } catch (_) {
        continue;
      }

      final stack = <dynamic>[data];
      while (stack.isNotEmpty) {
        final node = stack.removeLast();
        if (node is List) {
          stack.addAll(node);
          continue;
        }
        if (node is! Map) continue;

        final map = Map<String, dynamic>.from(node);
        final type = (map['@type'] ?? '').toString().toLowerCase();
        if (type == 'event' || type.contains('event')) {
          final ev = _jsonLdToNightEvent(map, source, idx);
          if (ev != null) {
            events.add(ev);
            idx++;
          }
        }
        final graph = map['@graph'];
        if (graph is List) stack.addAll(graph);
        for (final v in map.values) {
          if (v is List || v is Map) stack.add(v);
        }
      }
    }
    return events;
  }

  NightEvent? _jsonLdToNightEvent(
      Map<String, dynamic> node, TrackedVenue source, int idx) {
    final title = _extractText(node['name']) ?? _extractText(node['headline']);
    if (title == null || title.trim().isEmpty) return null;

    final rawStart = node['startDate'] ?? node['doorTime'] ?? node['startTime'];
    final start = _parseDateValue(rawStart);
    final image = _extractImageUrl(node['image']);

    final location = node['location'];
    final parsedVenueName = _extractVenueName(location);
    final venueName = parsedVenueName.isNotEmpty
        ? parsedVenueName
        : (_extractText(node['organizer']) ?? source.name);
    final schemaAddress = _extractAddress(location);
    final schemaCity = _extractCity(location);
    final trackedAddress = _addressFromTrackedVenue(venueName);
    final address = schemaAddress.isNotEmpty
        ? schemaAddress
        : (trackedAddress.isNotEmpty ? trackedAddress : source.address);

    var link = _extractText(node['url']) ?? source.url;
    if (link.startsWith('/')) {
      link = Uri.parse(source.url).resolve(link).toString();
    }

    return NightEvent(
      id: 'web_${source.name.hashCode}_${title.hashCode}_${start?.millisecondsSinceEpoch ?? idx}',
      title: title.trim(),
      venueName: venueName,
      category: SpotCategory.serata,
      eventType: 'PARTY',
      city: schemaCity.isNotEmpty ? schemaCity : source.city,
      address: address,
      imageUrl: image,
      start: start,
      externalLink: link,
      prConfirmed: false,
      nightScore: 66,
    );
  }

  DateTime? _parseDateValue(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) return DateTime.tryParse(raw)?.toLocal();
    return DateTime.tryParse(raw.toString())?.toLocal();
  }

  String? _extractImageUrl(dynamic image) {
    if (image is String && image.startsWith('http')) {
      return _upgradeImgUrl(image);
    }
    if (image is List) {
      for (final item in image) {
        final found = _extractImageUrl(item);
        if (found != null) return found;
      }
    }
    if (image is Map) {
      final url = image['url'] ?? image['contentUrl'] ?? image['src'];
      if (url is String && url.startsWith('http')) return _upgradeImgUrl(url);
    }
    return null;
  }

  String _extractVenueName(dynamic location) {
    if (location is String) return location;
    if (location is Map) {
      final name = _extractText(location['name']);
      if (name != null && name.isNotEmpty) return name;
      final inner = location['location'];
      if (inner is Map) {
        final nested = _extractText(inner['name']);
        if (nested != null && nested.isNotEmpty) return nested;
      }
    }
    return '';
  }

  String _extractAddress(dynamic location) {
    if (location is! Map) return '';
    final addr = location['address'];
    if (addr is String) return addr;
    if (addr is Map) {
      final street = _extractText(addr['streetAddress']) ?? '';
      final city = _extractText(addr['addressLocality']) ?? '';
      if (street.isNotEmpty && city.isNotEmpty) return '$street, $city';
      return street.isNotEmpty ? street : city;
    }
    return '';
  }

  String _extractCity(dynamic location) {
    if (location is! Map) return '';
    final addr = location['address'];
    if (addr is Map) {
      return _extractText(addr['addressLocality']) ?? '';
    }
    return '';
  }

  String? _extractText(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is Map) {
      final keys = ['name', 'text', 'title', '@value'];
      for (final key in keys) {
        final v = value[key];
        if (v is String && v.isNotEmpty) return v;
      }
    }
    return value.toString();
  }

  Future<List<NightEvent>> _scrapeVenue(TrackedVenue venue) async {
    final res = await http
        .get(Uri.parse(venue.url), headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode >= 400) return [];
    final body = res.body;
    final imgPool = _extractImgUrls(body);

    final ndMatch = RegExp(
      r'<script id="__NEXT_DATA__" type="application/json">([\s\S]*?)</script>',
    ).firstMatch(body);

    if (ndMatch != null) {
      try {
        final events = _parseVenueNextData(ndMatch.group(1)!, venue, imgPool);
        if (events.isNotEmpty) return events;
      } catch (_) {}
    }
    return _parseVenueText(body, venue, imgPool);
  }

  List<NightEvent> _parseVenueNextData(
      String jsonStr, TrackedVenue venue, List<String> imgPool) {
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final pp = _dig(data, ['props', 'pageProps']);
    if (pp is! Map<String, dynamic>) return [];

    List<dynamic>? raw;
    for (final p in [
      ['venue', 'events'],
      ['venue', 'nextEvents'],
      ['events'],
      ['upcomingEvents'],
      ['data', 'events'],
    ]) {
      final f = _dig(pp, p);
      if (f is List && f.isNotEmpty) {
        raw = f;
        break;
      }
    }
    raw ??= _findEventsList(pp);
    if (raw == null || raw.isEmpty) return [];

    final events = <NightEvent>[];
    int imgIdx = 0;
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      final ev = _xceedItemToNightEvent(item, venue, imgPool, imgIdx++);
      if (ev != null) events.add(ev);
    }
    return events;
  }

  NightEvent? _xceedItemToNightEvent(Map<String, dynamic> e, TrackedVenue venue,
      List<String> imgPool, int idx) {
    final title = e['name']?.toString() ?? e['title']?.toString();
    if (title == null || title.isEmpty) return null;

    final id = e['id']?.toString() ??
        e['slug']?.toString() ??
        'xceed_${title.hashCode}';

    final rawDate = e['startDate'] ?? e['startTime'] ?? e['date'];
    DateTime? start;
    if (rawDate is String) start = DateTime.tryParse(rawDate);
    if (rawDate is int) {
      start = DateTime.fromMillisecondsSinceEpoch(rawDate * 1000);
    }

    String? img;
    for (final key in [
      'coverImageUrl',
      'imageUrl',
      'image',
      'thumbnail',
      'cover',
      'coverImage',
      'poster',
      'flyer'
    ]) {
      final v = e[key];
      if (v is String && v.startsWith('http')) {
        img = _upgradeImgUrl(v);
        break;
      }
      if (v is Map) {
        final u = v['url'] ?? v['src'] ?? v['original'];
        if (u is String && u.startsWith('http')) {
          img = _upgradeImgUrl(u);
          break;
        }
      }
    }
    if (img == null && e['images'] is List) {
      for (final im in e['images'] as List) {
        if (im is String && im.startsWith('http')) {
          img = _upgradeImgUrl(im);
          break;
        }
        if (im is Map) {
          final u = im['url'] ?? im['src'];
          if (u is String) {
            img = _upgradeImgUrl(u);
            break;
          }
        }
      }
    }
    img ??= idx < imgPool.length ? _upgradeImgUrl(imgPool[idx]) : null;

    return NightEvent(
      id: 'xceed_$id',
      title: title,
      venueName: venue.name,
      category: SpotCategory.serata,
      eventType: 'PARTY',
      city: venue.city,
      address: venue.address,
      imageUrl: img,
      start: start,
      externalLink: venue.url,
      prConfirmed: true,
      nightScore: 78,
    );
  }

  List<NightEvent> _parseVenueText(
      String html, TrackedVenue venue, List<String> imgPool) {
    final text = _stripTags(html);
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final dateRx = RegExp(
      r'(Lun|Mar|Mer|Gio|Ven|Sab|Dom)\s+(\d{1,2})\s+'
      r'(Gen|Feb|Mar|Apr|Mag|Giu|Lug|Ago|Set|Ott|Nov|Dic)[,\s]*(\d{1,2}:\d{2}(?:am|pm))?',
      caseSensitive: false,
    );

    final events = <NightEvent>[];
    int imgIdx = 0;

    for (int i = 0; i < lines.length; i++) {
      if (!dateRx.hasMatch(lines[i])) continue;
      final start = _parseItalianDate(lines[i]);

      String? title;
      for (int j = i + 1; j < i + 5 && j < lines.length; j++) {
        if (!dateRx.hasMatch(lines[j]) && lines[j].length > 3) {
          title = lines[j];
          break;
        }
      }
      if (title == null) continue;

      final img =
          imgIdx < imgPool.length ? _upgradeImgUrl(imgPool[imgIdx++]) : null;
      events.add(NightEvent(
        id: 'xceed_${venue.name}_${title.hashCode}_${start?.millisecondsSinceEpoch ?? 0}',
        title: title,
        venueName: venue.name,
        category: SpotCategory.serata,
        eventType: 'PARTY',
        city: venue.city,
        address: venue.address,
        imageUrl: img,
        start: start,
        externalLink: venue.url,
        prConfirmed: true,
        nightScore: 75,
      ));
    }
    return events;
  }

  // ─── Qualità immagine ─────────────────────────────────────────────────────
  /// Prova ad aumentare la risoluzione sostituendo parametri comuni nei CDN URL.
  static String _upgradeImgUrl(String url) {
    // Rimuove parametri di ridimensionamento piccoli (es. w=200, h=200)
    return url
        .replaceAllMapped(
          RegExp(r'[?&](?:w|width)=\d+'),
          (_) => '',
        )
        .replaceAllMapped(
          RegExp(r'[?&](?:h|height)=\d+'),
          (_) => '',
        )
        // Sostituisce formati lossy con l'originale dove possibile
        .replaceAll('_small.', '_large.')
        .replaceAll('_thumb.', '_original.')
        .replaceAll('/small/', '/large/')
        .replaceAll('/thumbnail/', '/original/');
  }

  // ─── Parsing data italiana ────────────────────────────────────────────────
  static DateTime? _parseItalianDate(String text) {
    const months = {
      'gen': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'mag': 5,
      'giu': 6,
      'lug': 7,
      'ago': 8,
      'set': 9,
      'ott': 10,
      'nov': 11,
      'dic': 12,
    };
    final rx = RegExp(
      r'(?:Lun|Mar|Mer|Gio|Ven|Sab|Dom)[,\s]+(\d{1,2})\s+'
      r'(Gen|Feb|Mar|Apr|Mag|Giu|Lug|Ago|Set|Ott|Nov|Dic)'
      r'(?:[,\s]+(\d{1,2}):(\d{2})(am|pm))?',
      caseSensitive: false,
    );
    final m = rx.firstMatch(text);
    if (m == null) return null;

    final day = int.parse(m.group(1)!);
    final month = months[m.group(2)!.toLowerCase()] ?? 1;
    int year = DateTime.now().year;
    int hour = 22, minute = 0;

    if (m.group(3) != null) {
      hour = int.parse(m.group(3)!);
      minute = int.parse(m.group(4)!);
      final ampm = m.group(5)!.toLowerCase();
      if (ampm == 'pm' && hour != 12) hour += 12;
      if (ampm == 'am' && hour == 12) hour = 0;
    }

    final now = DateTime.now();
    if (month < now.month || (month == now.month && day < now.day)) year++;
    return DateTime(year, month, day, hour, minute);
  }

  // ─── Utilities ────────────────────────────────────────────────────────────
  static List<String> _extractImgUrls(String html) {
    final urls = <String>[];
    final seen = <String>{};

    void add(String url) {
      final clean = url.trim();
      if (clean.isEmpty || seen.contains(clean)) {
        return;
      }
      if (clean.contains('logo') ||
          clean.contains('icon') ||
          clean.contains('avatar') ||
          clean.contains('placeholder') ||
          clean.contains('spinner') ||
          clean.contains('loading')) {
        return;
      }
      seen.add(clean);
      urls.add(clean);
    }

    // 1) Next.js Image component: /_next/image?url=ENCODED_CDN_URL&w=N&q=N
    //    Decode the original CDN URL (full quality, no size cap).
    final nextImgRx = RegExp(r'''/_next/image\?url=([^&"'\s>]+)''');
    for (final m in nextImgRx.allMatches(html)) {
      try {
        final decoded = Uri.decodeComponent(m.group(1)!);
        if (decoded.startsWith('http')) add(_upgradeImgUrl(decoded));
      } catch (_) {}
    }

    // 2) Immagini assolute in src / data-src / srcset
    final attrRx = RegExp(
        r'''(?:src|data-src|data-lazy-src|srcset)=["'](https?://[^"'\s>]+)["']''',
        caseSensitive: false);
    for (final m in attrRx.allMatches(html)) {
      final raw = m.group(1) ?? '';
      // Prendi solo il primo URL da srcset
      final url = raw.split(' ').first;
      if (url.startsWith('http')) add(_upgradeImgUrl(url));
    }

    // 3) URL xceed/CDN in JSON stringato dentro il HTML
    final cdnRx = RegExp(
        r'"(https?://(?:[a-z0-9\-]+\.)?(?:xceed|cloudfront|imgix|fastly|cloudinary|twimg)[^"\\]+)"');
    for (final m in cdnRx.allMatches(html)) {
      try {
        final decoded =
            m.group(1)!.replaceAll(r'\u002F', '/').replaceAll(r'\/', '/');
        if (decoded.endsWith('.jpg') ||
            decoded.endsWith('.jpeg') ||
            decoded.endsWith('.webp') ||
            decoded.endsWith('.png')) {
          add(_upgradeImgUrl(decoded));
        }
      } catch (_) {}
    }

    return urls;
  }

  dynamic _dig(dynamic data, List<String> path) {
    dynamic cur = data;
    for (final key in path) {
      if (cur is Map<String, dynamic> && cur.containsKey(key)) {
        cur = cur[key];
      } else {
        return null;
      }
    }
    return cur;
  }

  List<dynamic>? _findEventsList(dynamic node, {int depth = 0}) {
    if (depth > 7) return null;
    if (node is List && node.isNotEmpty) {
      final first = node.firstOrNull;
      if (first is Map &&
          (first.containsKey('name') || first.containsKey('title')) &&
          (first.containsKey('startDate') ||
              first.containsKey('date') ||
              first.containsKey('startTime'))) {
        return node;
      }
    }
    if (node is Map<String, dynamic>) {
      for (final v in node.values) {
        final found = _findEventsList(v, depth: depth + 1);
        if (found != null) return found;
      }
    }
    return null;
  }

  String _stripTags(String html) => html
      .replaceAll(RegExp(r'<script[\s\S]*?</script>', caseSensitive: false), '')
      .replaceAll(RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), '')
      .replaceAll(RegExp(r'<[^>]+>'), '\n')
      .replaceAll(RegExp(r'&nbsp;'), ' ')
      .replaceAll(RegExp(r'&amp;'), '&')
      .replaceAll(RegExp(r'&#?\w+;'), '')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n');
}

class ScraperException implements Exception {
  final String message;
  ScraperException(this.message);
  @override
  String toString() => message;
}
