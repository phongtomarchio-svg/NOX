// ignore_for_file: prefer_const_constructors
import '../models/category.dart';
import '../models/event.dart';
import 'serate_data.dart' show cityCoords;

String _img(String id) => 'https://images.unsplash.com/$id?auto=format&fit=crop&w=800&q=70';

/// Coordinate aggiuntive (oltre a quelle di serate).
const _extraCoords = <String, List<double>>{
  'Catania': [37.5079, 15.083],
  'Siracusa': [37.0755, 15.2866],
  'Palermo': [38.1157, 13.3615],
  'Rimini': [44.0594, 12.5683],
};

/// Una scheda turistica (ristorante, attrazione, aperitivo, spiaggia).
class _Spot {
  final String city, name, title, area, spesa, img;
  final SpotCategory cat;
  final double rating;
  const _Spot(this.city, this.cat, this.name, this.title, this.area, this.spesa, this.rating, this.img);
}

const _rist = SpotCategory.ristorante;
const _attr = SpotCategory.attrazione;
const _aper = SpotCategory.aperitivo;
const _beach = SpotCategory.beach;
const _disco = SpotCategory.serata;

/// Immagine di default per categoria (se la riga non ne specifica una).
String _catImg(SpotCategory c) {
  switch (c) {
    case SpotCategory.serata:
    case SpotCategory.concerto:
      return _img('photo-1516450360452-9312f5e86fc7');
    case SpotCategory.beach:
      return _img('photo-1507525428034-b723cf961d3e');
    case SpotCategory.ristorante:
      return _img('photo-1414235077428-338989a2e8c0');
    case SpotCategory.aperitivo:
      return _img('photo-1551024709-8f23befc6f87');
    case SpotCategory.attrazione:
      return _img('photo-1523906834658-6e24ef2386f9');
    default:
      return _img('photo-1492684223066-81342ee5ff30');
  }
}

final _spots = <_Spot>[
  // ─────────── Catania ───────────
  _Spot('Catania', _attr, 'Piazza del Duomo', 'Piazza del Duomo & Liotru', 'Centro storico', '', 4.7, _img('photo-1602343168117-bb8a12d7c2d6')),
  _Spot('Catania', _attr, 'La Pescheria', 'Mercato della Pescheria', 'Centro · mattina', '', 4.6, _img('photo-1488459716781-31db52582fe9')),
  _Spot('Catania', _attr, 'Castello Ursino', 'Castello Ursino', 'Centro storico', '', 4.4, _img('photo-1533929736458-ca588d08c8be')),
  _Spot('Catania', _rist, 'Trattoria del Cavaliere', 'Pasta alla Norma & street food', 'Via Etnea', 'media', 4.6, _img('photo-1414235077428-338989a2e8c0')),
  _Spot('Catania', _rist, 'Osteria Antica Marina', 'Pesce fresco alla Pescheria', 'Via Pardo', 'medio-alta', 4.7, _img('photo-1517248135467-4c7edcad34c4')),
  _Spot('Catania', _aper, 'Spritz in Piazza', 'Aperitivo in centro storico', 'Piazza Università', 'media', 4.5, _img('photo-1551024709-8f23befc6f87')),

  // ─────────── Gallipoli ───────────
  _Spot('Gallipoli', _attr, 'Centro Storico', 'Borgo antico sul mare', 'Isola', '', 4.7, _img('photo-1523906834658-6e24ef2386f9')),
  _Spot('Gallipoli', _attr, 'Castello Angioino', 'Castello sul porto', 'Porto', '', 4.5, _img('photo-1533929736458-ca588d08c8be')),
  _Spot('Gallipoli', _beach, 'Spiaggia della Purità', 'Spiaggia in centro storico', 'Riviera', '', 4.6, _img('photo-1507525428034-b723cf961d3e')),
  _Spot('Gallipoli', _rist, 'La Puritate', 'Crudo e pesce del Salento', 'Riviera', 'medio-alta', 4.7, _img('photo-1517248135467-4c7edcad34c4')),
  _Spot('Gallipoli', _aper, 'Aperitivo al tramonto', 'Spritz fronte mare', 'Riviera Sauro', 'media', 4.5, _img('photo-1514362545857-3bc16c4c7d1b')),

  // ─────────── Taormina ───────────
  _Spot('Taormina', _attr, 'Teatro Antico', 'Teatro greco-romano', 'Centro', '', 4.9, _img('photo-1602343168117-bb8a12d7c2d6')),
  _Spot('Taormina', _attr, 'Isola Bella', 'Riserva e spiaggia', 'Mazzarò', '', 4.8, _img('photo-1507525428034-b723cf961d3e')),
  _Spot('Taormina', _attr, 'Corso Umberto', 'Passeggiata e shopping', 'Centro', '', 4.6, _img('photo-1523906834658-6e24ef2386f9')),
  _Spot('Taormina', _rist, 'Osteria Nero d\'Avola', 'Cucina siciliana gourmet', 'Centro', 'alta', 4.8, _img('photo-1414235077428-338989a2e8c0')),

  // ─────────── Siracusa ───────────
  _Spot('Siracusa', _attr, 'Ortigia', 'Isola e centro storico', 'Ortigia', '', 4.9, _img('photo-1523906834658-6e24ef2386f9')),
  _Spot('Siracusa', _attr, 'Teatro Greco', 'Parco archeologico', 'Neapolis', '', 4.8, _img('photo-1602343168117-bb8a12d7c2d6')),
  _Spot('Siracusa', _attr, 'Fonte Aretusa', 'Fonte e lungomare', 'Ortigia', '', 4.6, _img('photo-1533929736458-ca588d08c8be')),
  _Spot('Siracusa', _rist, 'Trattoria di Ortigia', 'Pesce e specialità locali', 'Ortigia', 'media', 4.7, _img('photo-1517248135467-4c7edcad34c4')),
  _Spot('Siracusa', _aper, 'Aperitivo in Ortigia', 'Cocktail nei vicoli', 'Ortigia', 'media', 4.5, _img('photo-1551024709-8f23befc6f87')),

  // ─────────── Palermo ───────────
  _Spot('Palermo', _attr, 'Cattedrale di Palermo', 'Cattedrale arabo-normanna', 'Centro', '', 4.8, _img('photo-1602343168117-bb8a12d7c2d6')),
  _Spot('Palermo', _attr, 'Mercato di Ballarò', 'Mercato storico e street food', 'Albergheria', '', 4.6, _img('photo-1488459716781-31db52582fe9')),
  _Spot('Palermo', _attr, 'Teatro Massimo', 'Il più grande teatro d\'Italia', 'Centro', '', 4.7, _img('photo-1533929736458-ca588d08c8be')),
  _Spot('Palermo', _rist, 'Antica Focacceria', 'Pani ca meusa e arancine', 'Centro', 'media', 4.6, _img('photo-1414235077428-338989a2e8c0')),

  // ─────────── Capri ───────────
  _Spot('Capri', _attr, 'Grotta Azzurra', 'Giro in barca alla grotta', 'Mare', 'alta', 4.8, _img('photo-1507525428034-b723cf961d3e')),
  _Spot('Capri', _attr, 'Piazzetta di Capri', 'Salottino del mondo', 'Centro', '', 4.7, _img('photo-1523906834658-6e24ef2386f9')),
  _Spot('Capri', _rist, 'Ristorante con vista', 'Cucina caprese', 'Centro', 'alta', 4.7, _img('photo-1517248135467-4c7edcad34c4')),

  // ═══════════ LAMPEDUSA (tanti locali) ═══════════
  _Spot('Lampedusa', _beach, 'Spiaggia dei Conigli', 'Tra le spiagge più belle del mondo', 'Riserva', '', 4.9, _img('photo-1507525428034-b723cf961d3e')),
  _Spot('Lampedusa', _beach, 'Cala Pulcino', 'Caletta tra le rocce', 'Sud-ovest', '', 4.7, _img('photo-1505228395891-9a51e7e86bf6')),
  _Spot('Lampedusa', _beach, 'Spiaggia della Guitgia', 'Spiaggia centrale e vivace', 'Guitgia', '', 4.5, ''),
  _Spot('Lampedusa', _beach, 'Cala Croce', 'Acque cristalline vicino al porto', 'Centro', '', 4.6, ''),
  _Spot('Lampedusa', _beach, 'Cala Madonna', 'Baia tranquilla', 'Sud', '', 4.5, ''),
  _Spot('Lampedusa', _aper, 'Royal Club', 'Cocktail bar in Via Roma', 'Via Roma', 'media', 4.2, ''),
  _Spot('Lampedusa', _disco, "O'scià Club", 'Serate sul mare', 'Porto', 'medio', 4.1, ''),
  _Spot('Lampedusa', _aper, 'Bar dell\'Amicizia', 'Aperitivo storico in Via Roma', 'Via Roma', 'media', 4.4, ''),
  _Spot('Lampedusa', _aper, 'Lido Beach Bar', 'Cocktail al tramonto', 'Guitgia', 'media', 4.3, ''),
  _Spot('Lampedusa', _rist, 'Ristorante Gemelli', 'Pesce fresco dell\'isola', 'Via Cala Pisana', 'medio-alta', 4.7, ''),
  _Spot('Lampedusa', _rist, 'Trattoria Cavalluccio Marino', 'Cucina marinara', 'Cala Croce', 'medio', 4.6, ''),
  _Spot('Lampedusa', _attr, 'Tabaccara', 'Baia da cartolina (in barca)', 'Mare', '', 4.9, ''),
  _Spot('Lampedusa', _attr, 'Giro dell\'isola in barca', 'Cale e grotte', 'Porto', 'medio', 4.8, ''),

  // ═══════════ CATANIA (altri locali) ═══════════
  _Spot('Catania', _disco, 'Mercati Generali', 'Club storico fuori città', 'SS417', 'medio-alta', 4.5, ''),
  _Spot('Catania', _disco, 'Ce Soir', 'Disco-club elegante', 'Centro', 'medio-alta', 4.3, ''),
  _Spot('Catania', _disco, 'Afrobar', 'Live e dj set', 'Via Pacini', 'media', 4.2, ''),
  _Spot('Catania', _aper, 'Vermut', 'Aperitivo di tendenza', 'Via Gisira', 'media', 4.5, ''),
  _Spot('Catania', _aper, 'Razmataz', 'Cocktail bar in centro', 'Piazza Scammacca', 'media', 4.4, ''),
  _Spot('Catania', _beach, 'Le Capannine', 'Lido e beach club', 'Playa', 'medio', 4.3, ''),
  _Spot('Catania', _rist, 'Mm! Trattoria Moderna', 'Cucina catanese rivisitata', 'Via Coppola', 'medio', 4.6, ''),

  // ═══════════ GALLIPOLI (altri locali) ═══════════
  _Spot('Gallipoli', _disco, 'Praja', 'Il club simbolo del Salento', 'Baia Verde', 'medio-alta', 4.6, ''),
  _Spot('Gallipoli', _disco, 'Quartiere Latino', 'Reggaeton e commerciale', 'Baia Verde', 'media', 4.2, ''),
  _Spot('Gallipoli', _disco, 'Riobò', 'Beach club & serate', 'Baia Verde', 'media', 4.3, ''),
  _Spot('Gallipoli', _beach, 'Baia Verde', 'La spiaggia della movida', 'Baia Verde', '', 4.4, ''),
  _Spot('Gallipoli', _beach, 'Punta della Suina', 'Cala tra la pineta', 'Sud', '', 4.7, ''),
  _Spot('Gallipoli', _beach, 'Lido San Giovanni', 'Spiaggia attrezzata', 'Nord', '', 4.4, ''),
  _Spot('Gallipoli', _rist, 'Scjabal', 'Pesce e vista porto', 'Centro storico', 'medio-alta', 4.6, ''),

  // ═══════════ TAORMINA (altri locali) ═══════════
  _Spot('Taormina', _aper, 'Bam Bar', 'La granita più famosa', 'Via Di Giovanni', 'media', 4.8, ''),
  _Spot('Taormina', _disco, 'Morgana Lounge', 'Cocktail bar glamour', 'Scesa Morgana', 'medio-alta', 4.5, ''),
  _Spot('Taormina', _aper, 'Wunderbar', 'Storico caffè in piazza', 'Piazza IX Aprile', 'medio-alta', 4.5, ''),
  _Spot('Taormina', _beach, 'Lido Mazzarò', 'Spiaggia con cabinovia', 'Mazzarò', 'medio', 4.5, ''),
  _Spot('Taormina', _rist, 'Tischi Toschi', 'Cucina siciliana autentica', 'Centro', 'medio-alta', 4.7, ''),

  // ═══════════ SIRACUSA (altri locali) ═══════════
  _Spot('Siracusa', _aper, 'Cortile Verga', 'Cocktail nei cortili di Ortigia', 'Ortigia', 'media', 4.6, ''),
  _Spot('Siracusa', _aper, 'Biblios Cafè', 'Aperitivo letterario', 'Ortigia', 'media', 4.5, ''),
  _Spot('Siracusa', _beach, 'Fontane Bianche', 'Spiaggia caraibica', 'Sud', '', 4.6, ''),
  _Spot('Siracusa', _beach, 'Arenella', 'Mare vicino città', 'Sud', '', 4.4, ''),
  _Spot('Siracusa', _rist, 'Don Camillo', 'Alta cucina di pesce', 'Ortigia', 'alta', 4.8, ''),

  // ═══════════ PALERMO (altri locali) ═══════════
  _Spot('Palermo', _beach, 'Mondello', 'La spiaggia di Palermo', 'Mondello', '', 4.7, ''),
  _Spot('Palermo', _disco, 'Country Club', 'Disco e live', 'Addaura', 'medio-alta', 4.3, ''),
  _Spot('Palermo', _aper, 'Vucciria by night', 'Movida nel mercato storico', 'Vucciria', 'media', 4.4, ''),
  _Spot('Palermo', _aper, 'Bocum', 'Mixology bar', 'Via dei Cassari', 'media', 4.6, ''),
  _Spot('Palermo', _rist, 'Ferro di Cavallo', 'Trattoria popolare', 'Centro', 'media', 4.5, ''),

  // ═══════════ RICCIONE (altri locali) ═══════════
  _Spot('Riccione', _disco, 'Bollicine', 'Aperitivo & disco', 'Viale Ceccarini', 'medio-alta', 4.3, ''),
  _Spot('Riccione', _disco, 'Mamamia', 'Club commerciale', 'Misano', 'media', 4.2, ''),
  _Spot('Riccione', _beach, 'Marano Beach', 'Spiaggia & musica', 'Marano', 'media', 4.3, ''),
  _Spot('Riccione', _rist, 'Da Lele', 'Pesce dell\'Adriatico', 'Porto', 'medio-alta', 4.5, ''),

  // ═══════════ MILANO MARITTIMA (altri locali) ═══════════
  _Spot('Milano Marittima', _aper, 'Bobò', 'Aperitivo VIP', 'Rotonda 1° Maggio', 'medio-alta', 4.4, ''),

  // ═══════════ FORTE DEI MARMI (altri locali) ═══════════
  _Spot('Forte dei Marmi', _disco, 'Seven Apples', 'Disco storica della Versilia', 'Viale Roma', 'alta', 4.4, ''),
  _Spot('Forte dei Marmi', _beach, 'Bagno Piero', 'Beach club esclusivo', 'Lungomare', 'alta', 4.6, ''),

  // ═══════════ PORTO CERVO (altri locali) ═══════════
  _Spot('Porto Cervo', _disco, 'Ritual', 'Club nella roccia', 'Baja Sardinia', 'alta', 4.5, ''),
  _Spot('Porto Cervo', _rist, 'Il Pescatore', 'Pesce sul porto', 'Porticciolo', 'alta', 4.7, ''),

  // ═══════════ CAPRI (altri locali) ═══════════
  _Spot('Capri', _disco, 'Number Two', 'Disco-club dei vip', 'Via Camerelle', 'alta', 4.4, ''),
  _Spot('Capri', _beach, 'La Fontelina', 'Beach club ai Faraglioni', 'Faraglioni', 'alta', 4.8, ''),
];

/// Schede turistiche pronte per il feed (ristoranti, attrazioni, aperitivi, spiagge).
final List<NightEvent> cittaSpots = () {
  var i = 0;
  return _spots.map((s) {
    i++;
    final coords = cityCoords[s.city] ?? _extraCoords[s.city] ?? [37.5, 15.08];
    final price = s.spesa.contains('alta')
        ? [25, 60]
        : s.spesa.contains('media') || s.spesa.contains('medio')
            ? [12, 30]
            : <int?>[null, null];
    return NightEvent(
      id: 'c$i',
      title: s.title,
      venueName: s.name,
      category: s.cat,
      eventType: s.cat == _attr ? 'ATTRAZIONE' : 'OTHER',
      priceMin: price[0],
      priceMax: price[1],
      nightScore: 0,
      rating: s.rating,
      prConfirmed: false,
      imageUrl: s.img.isNotEmpty ? s.img : _catImg(s.cat),
      lat: coords[0],
      lng: coords[1],
      city: s.city,
      targetAge: 'Tutte le età',
      ageBand: 'Tutte le età',
      spesa: s.spesa,
    );
  }).toList();
}();
