import '../models/category.dart';
import '../models/event.dart';
import 'citta_data.dart';
import 'serate_data.dart';

String _img(String id) =>
    'https://images.unsplash.com/$id?auto=format&fit=crop&w=800&q=70';

/// PR che ha caricato la serata (le serate vengono aggiunte dai PR).
const _prById = {
  '1': 'Marco V.',
  '3': 'Andrea T.',
  '8': 'Giorgia L.',
  '2': 'Marco V.',
  '4': 'Sara P.',
  '9': 'Sara P.',
  '6': 'Luca M.',
  '11': 'Luca M.',
};
String? prOf(String eventId) => _prById[eventId];

/// Dati demo (Catania e dintorni) per mostrare l'app senza backend.
final List<NightEvent> _demoBase = [
  // ─── Serata / club ───
  NightEvent(
    id: '1',
    title: 'Opening Season — House Night',
    venueName: 'Rooftop Etna',
    category: SpotCategory.serata,
    eventType: 'PARTY',
    musicType: 'HOUSE',
    priceMin: 15,
    priceMax: 20,
    nightScore: 88,
    rating: 4.7,
    prConfirmed: true,
    imageUrl: _img('photo-1566737236500-c8ac43014a67'),
    lat: 37.5079,
    lng: 15.083,
    distanceM: 320,
    start: DateTime.now().copyWith(hour: 23, minute: 0),
  ),
  NightEvent(
    id: '3',
    title: 'Underground Techno',
    venueName: 'Tunnel Club',
    category: SpotCategory.serata,
    eventType: 'DJ_SET',
    musicType: 'TECHNO',
    priceMin: 12,
    nightScore: 81,
    rating: 4.5,
    prConfirmed: false,
    imageUrl: _img('photo-1492684223066-81342ee5ff30'),
    lat: 37.5021,
    lng: 15.0876,
    distanceM: 1200,
    start: DateTime.now().copyWith(hour: 23, minute: 59),
  ),
  NightEvent(
    id: '8',
    title: 'Reggaeton Night',
    venueName: 'La Movida',
    category: SpotCategory.serata,
    eventType: 'PARTY',
    musicType: 'REGGAETON',
    priceMin: 10,
    nightScore: 70,
    rating: 4.2,
    prConfirmed: true,
    imageUrl: _img('photo-1545128485-c400e7702796'),
    lat: 37.5036,
    lng: 15.0915,
    distanceM: 1500,
    start: DateTime.now().copyWith(hour: 23, minute: 30),
  ),

  // ─── Aperitivo ───
  NightEvent(
    id: '4',
    title: 'Aperitivo & Live Music',
    venueName: 'Aperitivo Centrale',
    category: SpotCategory.aperitivo,
    eventType: 'APERITIVO',
    musicType: 'LIVE',
    priceMin: 8,
    nightScore: 63,
    rating: 4.6,
    prConfirmed: true,
    imageUrl: _img('photo-1551024709-8f23befc6f87'),
    lat: 37.5024,
    lng: 15.0873,
    distanceM: 650,
    start: DateTime.now().copyWith(hour: 19, minute: 0),
  ),
  NightEvent(
    id: '9',
    title: 'Spritz al Tramonto',
    venueName: 'Terrazza Bellini',
    category: SpotCategory.aperitivo,
    eventType: 'APERITIVO',
    priceMin: 10,
    nightScore: 58,
    rating: 4.4,
    prConfirmed: false,
    imageUrl: _img('photo-1514362545857-3bc16c4c7d1b'),
    lat: 37.5048,
    lng: 15.0866,
    distanceM: 800,
    start: DateTime.now().copyWith(hour: 18, minute: 30),
  ),

  // ─── Ristoranti ───
  NightEvent(
    id: '5',
    title: 'Cena di Pesce sul Porto',
    venueName: 'Trattoria del Mare',
    category: SpotCategory.ristorante,
    eventType: 'DINNER',
    priceMin: 30,
    priceMax: 45,
    nightScore: 0,
    rating: 4.8,
    prConfirmed: true,
    imageUrl: _img('photo-1414235077428-338989a2e8c0'),
    lat: 37.4998,
    lng: 15.0934,
    distanceM: 2100,
    start: DateTime.now().copyWith(hour: 20, minute: 30),
  ),
  NightEvent(
    id: '10',
    title: 'Pizza Gourmet',
    venueName: 'Forno Antico',
    category: SpotCategory.ristorante,
    eventType: 'DINNER',
    priceMin: 15,
    priceMax: 25,
    nightScore: 0,
    rating: 4.5,
    prConfirmed: false,
    imageUrl: _img('photo-1513104890138-7c749659a591'),
    lat: 37.5012,
    lng: 15.0848,
    distanceM: 900,
    start: DateTime.now().copyWith(hour: 20, minute: 0),
  ),

  // ─── Beach ───
  NightEvent(
    id: '2',
    title: 'Beach Party al Tramonto',
    venueName: 'Marina Beach Club',
    category: SpotCategory.beach,
    eventType: 'POOL_PARTY',
    musicType: 'COMMERCIAL',
    priceMin: 10,
    priceMax: 25,
    nightScore: 74,
    rating: 4.6,
    prConfirmed: true,
    imageUrl: _img('photo-1507525428034-b723cf961d3e'),
    lat: 37.4655,
    lng: 15.0884,
    distanceM: 4800,
    start: DateTime.now().copyWith(hour: 18, minute: 0),
  ),

  // ─── Barche ───
  NightEvent(
    id: '6',
    title: 'Aperitivo in Barca',
    venueName: 'Sunset Sailing',
    category: SpotCategory.barca,
    eventType: 'OTHER',
    priceMin: 40,
    priceMax: 60,
    nightScore: 0,
    rating: 4.9,
    prConfirmed: true,
    imageUrl: _img('photo-1502933691298-84fc14542831'),
    lat: 37.4889,
    lng: 15.0975,
    distanceM: 3200,
    start: DateTime.now().copyWith(hour: 18, minute: 30),
  ),
  NightEvent(
    id: '11',
    title: 'Tour in Gommone — Riviera dei Ciclopi',
    venueName: 'Blue Boat',
    category: SpotCategory.barca,
    eventType: 'OTHER',
    priceMin: 35,
    nightScore: 0,
    rating: 4.7,
    prConfirmed: false,
    imageUrl: _img('photo-1544551763-46a013bb70d5'),
    lat: 37.5587,
    lng: 15.1652,
    distanceM: 9500,
    start: DateTime.now().copyWith(hour: 10, minute: 0),
  ),

  // ─── Escursioni ───
  NightEvent(
    id: '7',
    title: 'Escursione Etna al Tramonto',
    venueName: 'Etna Experience',
    category: SpotCategory.escursione,
    eventType: 'OTHER',
    priceMin: 50,
    priceMax: 70,
    nightScore: 0,
    rating: 4.9,
    prConfirmed: true,
    imageUrl: _img('photo-1469474968028-56623f02e42e'),
    lat: 37.751,
    lng: 14.993,
    distanceM: 28000,
    start: DateTime.now().copyWith(hour: 16, minute: 0),
  ),
  NightEvent(
    id: '12',
    title: 'Trekking Gole dell\'Alcantara',
    venueName: 'Sicily Outdoor',
    category: SpotCategory.escursione,
    eventType: 'OTHER',
    priceMin: 30,
    nightScore: 0,
    rating: 4.6,
    prConfirmed: false,
    imageUrl: _img('photo-1551632811-561732d1e306'),
    lat: 37.8722,
    lng: 15.1736,
    distanceM: 42000,
    start: DateTime.now().copyWith(hour: 9, minute: 0),
  ),
];

/// Feed completo: spot base + serate reali + schede turistiche (ristoranti,
/// attrazioni, aperitivi, spiagge) di ogni città.
final List<NightEvent> demoEvents = [
  ..._demoBase,
  ...serateEvents,
  ...cittaSpots
];

/// Indirizzi (vie) dei locali principali.
const kVenueAddresses = <String, String>{
  // Catania
  'Rooftop Etna': 'Via Etnea 320, Catania',
  'Tunnel Club': 'Viale Africa 12, Catania',
  'La Movida': 'Via Pacini 18, Catania',
  'Aperitivo Centrale': 'Piazza Università 5, Catania',
  'Terrazza Bellini': 'Via Perrotta 6, Catania',
  'Trattoria del Mare': 'Via Dusmet 9, Catania',
  'Forno Antico': 'Via Gisira 20, Catania',
  'Marina Beach Club': 'Lungomare Kennedy, Catania',
  'Afrobar': 'Viale Presidente Kennedy, 47, Catania',
  'Afrobar (TicketSMS)': 'Viale Presidente Kennedy, 47, Catania',
  'Bellatrix Club': 'Via Acicastello, 40, Catania',
  'Lua Beach': 'Viale Presidente Kennedy, 1, Catania',
  'Sunset Sailing': 'Porto di Ognina, pontile 3, Catania',
  // Gallipoli
  'Parco Gondar': 'Litoranea per Santa Maria di Leuca, Gallipoli',
  // Riccione
  'Cocoricò': 'Via Chieti 44, Riccione',
  'Villa delle Rose': 'Via Adriatica 8, Misano Adriatico',
  'Peter Pan': 'Viale Torino 17, Riccione',
  'Space Riccione': 'Lungomare della Repubblica, Riccione',
  'Samsara Beach': 'Lungomare della Libertà, Riccione',
  // Milano Marittima
  'Papeete Beach': 'Lungomare Grazia Deledda 4, Milano Marittima',
  'Villa Papeete': 'Viale Romagna 27, Milano Marittima',
  'Pineta Club': 'Viale Matteotti, Milano Marittima',
  'Donna Rosa': 'Viale Gramsci 1, Milano Marittima',
  // Forte dei Marmi
  'Twiga': 'Viale Roma 2, Forte dei Marmi',
  'La Capannina': 'Viale della Repubblica 16, Forte dei Marmi',
  // Porto Cervo
  'Billionaire': 'Via dei Mufloni, Porto Cervo',
  'Phi Beach': 'Forte Cappellini, Baja Sardinia',
  'Nikki Beach': 'Strada Liscia di Vacca, Porto Cervo',
  'Sottovento': 'Località Sottovento, Porto Cervo',
  // Lampedusa
  'Spiaggia dei Conigli': 'Riserva Isola dei Conigli, Lampedusa',
  'Royal Club': 'Via Roma, Lampedusa',
  "O'scià Club": 'Porto Vecchio, Lampedusa',
  'Bar dell\'Amicizia': 'Via Vittorio Emanuele 80, Lampedusa',
  'Ristorante Gemelli': 'Via Cala Pisana 2, Lampedusa',
  // altre
  'Praja': 'Lungomare Galileo Galilei, Baia Verde, Gallipoli',
  'Mondello': 'Lungomare di Mondello, Palermo',
  'Bam Bar': 'Via di Giovanni 45, Taormina',
  'Mercati Generali': 'SS 417 Catania-Gela, Catania',
  'Seven Apples': 'Viale Roma 108, Forte dei Marmi',
  // Capri / Taormina
  'Anema e Core': 'Via Sella Orta 39, Capri',
  'Teatro Antico': 'Via del Teatro Greco, Taormina',
  'Morgana Club': 'Scesa Morgana 4, Taormina',
  'Bay Club': 'Spiaggia di Mazzarò, Taormina',
};

/// Indirizzo da mostrare: campo evento → mappa locali → nome locale.
String addressOf(NightEvent e) {
  if (e.address.isNotEmpty) return e.address;
  return kVenueAddresses[e.venueName] ??
      (e.venueName.isNotEmpty ? e.venueName : '—');
}

/// Affollamento "live" demo del locale: 0-100 deterministico per evento.
/// Restituisce 0 per eventi provenienti da siti esterni (id inizia con 'xceed_').
int crowdLevel(String eventId) {
  if (eventId.startsWith('xceed_')) return 0;
  final seed = eventId.codeUnits.fold<int>(0, (a, b) => a + b);
  return 35 + (seed * 37) % 60; // 35..94
}

/// Quante persone "ci sono ora" (demo).
int crowdPeople(String eventId) =>
    40 + (eventId.codeUnits.fold<int>(0, (a, b) => a + b) * 17) % 600;

/// Etichetta affollamento.
String crowdLabel(int level) {
  if (level >= 80) return 'Pienissimo';
  if (level >= 55) return 'Vivace';
  return 'Tranquillo';
}

/// Gli spot demo base (senza città) appartengono a Catania.
bool _isBase(NightEvent e) => e.city.isEmpty;

/// Eventi/locali da mostrare per la città selezionata:
/// - se la città ha locali propri (es. Gallipoli) → mostra SOLO quelli;
/// - Catania → mostra gli spot base;
/// - posto cercato senza dati → fallback sugli spot base (per non restare vuoto).
List<NightEvent> eventsForCity(List<NightEvent> all, String city) {
  final specific = all.where((e) => e.city == city).toList();
  if (specific.isNotEmpty) {
    return city == 'Catania' ? [...all.where(_isBase), ...specific] : specific;
  }
  return all.where(_isBase).toList();
}
