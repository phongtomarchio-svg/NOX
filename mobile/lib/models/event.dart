import 'category.dart';

/// Spot serale/esperienza mostrato in home, mappa e dettaglio.
/// `fromJson` tollera sia /events/today (con `venue` annidato) sia /events/nearby.
class NightEvent {
  final String id;
  final String title;
  final String venueName;
  final SpotCategory category;
  final String eventType;
  final String? musicType;
  final int? priceMin;
  final int? priceMax;
  final int nightScore;
  final double rating;
  final bool prConfirmed;
  final String? imageUrl;
  final DateTime? start;
  final double? lat;
  final double? lng;
  final double? distanceM;
  final String city; // località (es. Gallipoli)
  final String targetAge; // fascia reale (es. 18-35)
  final String
      ageBand; // bucket per filtro (18-25 / 22-30 / 25-40 / Tutte le età)
  final String spesa; // target spesa (media / medio-alta / alta)
  final String crowd; // affluenza attesa (es. 8000-15000)
  final String address; // via/indirizzo del locale
  final String? externalLink; // link esterno (es. SerpApi / Google Events)
  final String? dateText; // testo data grezzo da fonte web

  // Capabilities decise dal PR/organizzatore quando aggiunge il locale.
  // null = non impostato → si usa il default per categoria (vedi getter `can*`).
  final bool? saltaFila;
  final bool? tavolo;
  final bool? prive;

  NightEvent({
    required this.id,
    required this.title,
    required this.venueName,
    this.category = SpotCategory.serata,
    required this.eventType,
    this.musicType,
    this.priceMin,
    this.priceMax,
    this.nightScore = 0,
    this.rating = 0,
    this.prConfirmed = false,
    this.imageUrl,
    this.start,
    this.lat,
    this.lng,
    this.distanceM,
    this.city = '',
    this.targetAge = '',
    this.ageBand = '',
    this.spesa = '',
    this.crowd = '',
    this.address = '',
    this.externalLink,
    this.dateText,
    this.saltaFila,
    this.tavolo,
    this.prive,
  });

  NightEvent copyWith({String? imageUrl}) => NightEvent(
        id: id,
        title: title,
        venueName: venueName,
        category: category,
        eventType: eventType,
        musicType: musicType,
        priceMin: priceMin,
        priceMax: priceMax,
        nightScore: nightScore,
        rating: rating,
        prConfirmed: prConfirmed,
        imageUrl: imageUrl ?? this.imageUrl,
        start: start,
        lat: lat,
        lng: lng,
        distanceM: distanceM,
        city: city,
        targetAge: targetAge,
        ageBand: ageBand,
        spesa: spesa,
        crowd: crowd,
        address: address,
        externalLink: externalLink,
        dateText: dateText,
        saltaFila: saltaFila,
        tavolo: tavolo,
        prive: prive,
      );

  /// Salta fila disponibile: scelta del PR, o default per categoria.
  bool get canSaltaFila =>
      saltaFila ??
      (category == SpotCategory.serata ||
          category == SpotCategory.concerto ||
          category == SpotCategory.beach);

  /// Prenotazione tavolo disponibile.
  bool get canTavolo =>
      tavolo ??
      (category == SpotCategory.serata ||
          category == SpotCategory.ristorante ||
          category == SpotCategory.aperitivo ||
          category == SpotCategory.beach ||
          category == SpotCategory.barca);

  /// Privé disponibile: solo discoteche, e solo se l'organizzatore lo offre.
  bool get canPrive => category == SpotCategory.serata && (prive ?? true);

  /// Nome da mostrare in grande.
  /// Per eventi esterni (scraping) mostriamo prima il titolo serata.
  String get displayName {
    if (externalLink != null && title.trim().isNotEmpty) return title.trim();
    if (venueName.trim().isNotEmpty) return venueName.trim();
    if (title.trim().isNotEmpty) return title.trim();
    return 'Senza nome';
  }

  /// Riga secondaria (descrizione/locale) mostrata solo se diversa dal nome.
  String get subtitle {
    if (externalLink != null) {
      final v = venueName.trim();
      if (v.isEmpty || v == displayName) return '';
      return v;
    }
    final t = title.trim();
    if (t.isEmpty || t == displayName) return '';
    return t;
  }

  String get priceLabel {
    if (priceMin == null && priceMax == null) return 'Gratis';
    if (priceMin != null && priceMax != null && priceMin != priceMax) {
      return '€$priceMin–$priceMax';
    }
    return '€${priceMin ?? priceMax}';
  }

  String? get distanceLabel {
    if (distanceM == null) return null;
    if (distanceM! < 1000) return '${distanceM!.round()} m';
    return '${(distanceM! / 1000).toStringAsFixed(1)} km';
  }

  /// Evento da SerpApi (Google Events) — fonte web, non verificato dal PR.
  factory NightEvent.fromSerpApi(Map<String, dynamic> j, String city) {
    final venue = j['venue'];
    final venueName = j['venue_name']?.toString() ??
        j['venueName']?.toString() ??
        (venue is Map ? venue['name']?.toString() : null) ??
        '';
    final addr = j['address'];
    final address = addr is List ? addr.join(', ') : (addr ?? '').toString();
    final title = (j['title'] ?? 'Evento').toString();
    final when = j['date_text']?.toString() ??
        j['dateText']?.toString() ??
        (j['date'] is Map ? (j['date'] as Map)['when']?.toString() : null) ??
        '';

    return NightEvent(
      id: j['id']?.toString() ?? 'serp_${title.hashCode}',
      title: title,
      venueName: venueName.isNotEmpty ? venueName : title,
      category: SpotCategory.serata,
      eventType: 'PARTY',
      imageUrl: (j['image_url'] ?? j['imageUrl'] ?? j['thumbnail'])?.toString(),
      city: j['city']?.toString() ?? city,
      address: address,
      dateText: when.isNotEmpty ? when : null,
      externalLink: (j['link'] ?? j['externalLink'])?.toString(),
      prConfirmed: false,
      nightScore: (j['night_score'] ?? j['nightScore'] ?? 55) as int,
    );
  }

  factory NightEvent.fromJson(Map<String, dynamic> j) {
    final venue = j['venue'] as Map<String, dynamic>?;
    DateTime? parseDate(dynamic v) =>
        v == null ? null : DateTime.tryParse(v.toString());
    return NightEvent(
      id: j['id'].toString(),
      title: (j['title'] ?? '').toString(),
      venueName: (venue?['name'] ?? j['venue_name'] ?? '').toString(),
      category: SpotCategoryX.fromKey(j['category']?.toString()),
      eventType: (j['eventType'] ?? j['event_type'] ?? 'OTHER').toString(),
      musicType: (j['musicType'] ?? j['music_type'])?.toString(),
      priceMin: j['priceMin'] ?? j['price_min'],
      priceMax: j['priceMax'] ?? j['price_max'],
      nightScore: (j['nightScore'] ?? j['night_score'] ?? 0) as int,
      rating: ((j['rating'] ?? 0) as num).toDouble(),
      prConfirmed: (j['prConfirmed'] ?? j['pr_confirmed'] ?? false) as bool,
      imageUrl: (j['imageUrl'] ?? j['image_url'])?.toString(),
      start: parseDate(j['startDatetime'] ?? j['start_datetime']),
      lat: (j['latitude'] as num?)?.toDouble(),
      lng: (j['longitude'] as num?)?.toDouble(),
      distanceM: (j['distance_m'] as num?)?.toDouble(),
      saltaFila: j['saltaFila'] ?? j['salta_fila'],
      tavolo: j['tavolo'],
      prive: j['prive'],
    );
  }
}
