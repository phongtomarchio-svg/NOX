import '../models/category.dart';
import '../models/event.dart';

String _img(String id) => 'https://images.unsplash.com/$id?auto=format&fit=crop&w=800&q=70';

/// Coordinate delle località delle serate.
const cityCoords = <String, List<double>>{
  'Gallipoli': [40.0556, 17.9925],
  'Riccione': [44.0001, 12.6566],
  'Milano Marittima': [44.2667, 12.35],
  'Forte dei Marmi': [43.9576, 10.1646],
  'Porto Cervo': [41.1289, 9.535],
  'Capri': [40.5532, 14.2222],
  'Taormina': [37.8526, 15.2876],
  'San Vito Lo Capo': [38.1740, 12.7360],
  'Lampedusa': [35.5052, 12.6176],
};

/// Riga grezza di una serata.
class _Row {
  final String city, venue, title, date, age, spesa, genre, type, crowd;
  /// Categoria esplicita (verificata): se presente, vince sull'euristica `_cat`.
  final SpotCategory? cat;
  const _Row(this.city, this.venue, this.title, this.date, this.age, this.spesa, this.genre, this.type, this.crowd, {this.cat});
}

const _rows = <_Row>[
  // Gallipoli — Parco Gondar (lineup reale 2026)
  _Row('Gallipoli', 'Parco Gondar', 'Ozuna — Brutal Italy', '26/06/2026', '18-35', 'medio-alta', 'Reggaeton', 'Concerto internazionale', '8000-15000'),
  _Row('Gallipoli', 'Parco Gondar', 'Anuel AA — Brutal Italy', '10/07/2026', '18-35', 'medio-alta', 'Latin Trap', 'Concerto internazionale', '10000-18000'),
  _Row('Gallipoli', 'Parco Gondar', 'Icons — Enrico Sangiuliano', '18/07/2026', '20-40', 'medio', 'Techno', 'Festival elettronico', '5000-12000'),
  _Row('Gallipoli', 'Parco Gondar', 'Kid Yugi', '20/07/2026', '16-30', 'media', 'Rap Italiano', 'Live Urban', '4000-10000'),
  _Row('Gallipoli', 'Parco Gondar', 'Gemitaiz — Elsewhere Tour', '26/07/2026', '18-35', 'media', 'Rap Italiano', 'Live Tour', '5000-12000'),
  _Row('Gallipoli', 'Parco Gondar', 'Myke Towers', '31/07/2026', '18-35', 'medio-alta', 'Latin Urban', 'Concerto', '7000-15000'),
  _Row('Gallipoli', 'Parco Gondar', 'Noyz Narcos', '01/08/2026', '18-35', 'media', 'Rap Hardcore', 'Live Urban', '5000-10000'),
  _Row('Gallipoli', 'Parco Gondar', 'Blanco', '02/08/2026', '16-35', 'media', 'Pop Urban', 'Concerto Mainstream', '8000-15000'),
  _Row('Gallipoli', 'Parco Gondar', 'Voglio Tornare Negli Anni 90', '04/08/2026', '20-45', 'media', 'Dance 90s', 'Festival Revival', '6000-12000'),
  _Row('Gallipoli', 'Parco Gondar', 'Elrow XXL', '08/08/2026', '20-40', 'alta', 'House / Tech House', 'Festival internazionale', '10000-20000'),
  _Row('Gallipoli', 'Parco Gondar', 'Mace · OK Giorgio · Francamente', '10/08/2026', '18-35', 'media', 'Elettronica Urban', 'Festival', '4000-10000'),
  _Row('Gallipoli', 'Parco Gondar', 'Tony Pitony — Estatony', '11/08/2026', '18-30', 'media', 'Urban', 'Party Live', '3000-8000'),
  _Row('Gallipoli', 'Parco Gondar', 'Sfera Ebbasta', '14/08/2026', '16-35', 'medio-alta', 'Trap', 'Main Event Ferragosto', '12000-25000'),
  _Row('Gallipoli', 'Parco Gondar', 'Indira Paganotto — VRTX', '14/08/2026', '20-40', 'alta', 'Hard Techno', 'Festival Techno', '7000-15000'),
  _Row('Gallipoli', 'Parco Gondar', 'Noche De Travesura', '15/08/2026', '18-35', 'medio', 'Reggaeton', 'Latin Party', '5000-12000'),

  // Riccione
  _Row('Riccione', 'Villa delle Rose', 'Notte alla Villa delle Rose', '', '20-40', 'medio-alta', 'House / Tech House', 'VIP Premium', ''),
  _Row('Riccione', 'Cocoricò', 'Cocoricò — Techno Night', '', '20-40', 'medio-alta', 'Techno', 'Techno Internazionale', ''),
  _Row('Riccione', 'Space Riccione', 'Space — EDM Night', '', '18-35', 'medio', 'EDM Commerciale', 'Commerciale EDM', ''),
  _Row('Riccione', 'Samsara Beach', 'Samsara Beach Party', '', '18-35', 'medio', 'Commercial', 'Beach Party', ''),
  _Row('Riccione', 'Peter Pan', 'Peter Pan — House Glamour', '', '20-40', 'medio-alta', 'House', 'House Glamour', ''),

  // Milano Marittima
  _Row('Milano Marittima', 'Papeete Beach', 'Papeete Beach — Movida', '', '18-35', 'medio', 'Commercial', 'Beach Party', ''),
  _Row('Milano Marittima', 'Villa Papeete', 'Villa Papeete — Premium', '', '20-40', 'medio-alta', 'House', 'Premium Club', ''),
  _Row('Milano Marittima', 'Pineta Club', 'Pineta Club — VIP', '', '25-50', 'alta', 'House', 'VIP Club', ''),
  _Row('Milano Marittima', 'Donna Rosa', 'Donna Rosa — Premium', '', '25-45', 'alta', 'Lounge', 'Premium', ''),

  // Forte dei Marmi
  _Row('Forte dei Marmi', 'Twiga', 'Twiga — VIP Luxury', '', '25-50', 'alta', 'House', 'VIP Luxury', ''),
  _Row('Forte dei Marmi', 'Beach Club', 'Beach Club — VIP', '', '25-50', 'alta', 'Lounge', 'VIP & Imprenditori', ''),
  _Row('Forte dei Marmi', 'La Capannina', 'La Capannina — Storica', '', '25-60', 'medio-alta', 'Live', 'Clientela Storica', '', cat: SpotCategory.serata),

  // Porto Cervo
  _Row('Porto Cervo', 'Phi Beach', 'Phi Beach — Sunset', '', '25-45', 'alta', 'House', 'Sunset / Yacht', ''),
  _Row('Porto Cervo', 'Sottovento', 'Sottovento — Luxury', '', '25-45', 'alta', 'House', 'Luxury Nightlife', ''),
  _Row('Porto Cervo', 'Billionaire', 'Billionaire — Ultra VIP', '', '25-55', 'alta', 'Lounge', 'Celebrities', ''),
  _Row('Porto Cervo', 'Nikki Beach', 'Nikki Beach — Luxury', '', '25-45', 'alta', 'House', 'Beach Luxury', ''),

  // Capri
  _Row('Capri', 'Anema e Core', 'Anema e Core — Nightclub', '', '25-60', 'alta', 'Live', 'Luxury Entertainment', '', cat: SpotCategory.serata),
  _Row('Capri', 'Taverna Anema e Core', 'Taverna — Live Music', '', '25-60', 'alta', 'Live', 'Live Music', '', cat: SpotCategory.serata),
  _Row('Capri', 'La Piazzetta', 'La Piazzetta — Social', '', '25-60', 'alta', 'Lounge', 'Social Nightlife', ''),

  // Taormina
  _Row('Taormina', 'Teatro Antico', 'Concerti al Teatro Antico', '', '25-60', 'medio-alta', 'Live', 'Concerti Internazionali', ''),
  _Row('Taormina', 'Morgana Club', 'Morgana — Luxury Club', '', '20-45', 'medio-alta', 'House', 'Luxury Club', ''),
  _Row('Taormina', 'Bay Club', 'Bay Club — Beach', '', '18-35', 'medio', 'Commercial', 'Beach Club', ''),

  // San Vito Lo Capo
  _Row('San Vito Lo Capo', 'Cous Cous Fest', 'Cous Cous Fest', '', '', 'media', 'Live', 'Festival Gastronomico', ''),
  _Row('San Vito Lo Capo', 'Spiaggia', 'Concerti in Spiaggia', '', '18-60', 'media', 'Live', 'Live Music', ''),
  _Row('San Vito Lo Capo', 'After Beach', 'After Beach Party', '', '18-35', 'media', 'Commercial', 'Beach Party', ''),

  // Lampedusa
  _Row('Lampedusa', 'Cala Croce', 'Cala Croce — Beach Party', '', '18-35', 'media', 'Commercial', 'Beach Party', ''),
  _Row('Lampedusa', 'Tabaccara', 'Tabaccara — Sunset Party', '', '20-40', 'medio', 'House', 'Sunset Experience', ''),
  _Row('Lampedusa', 'Porto Vecchio', 'Porto Vecchio — Live', '', '18-45', 'media', 'Live', 'Live Music', ''),
];

DateTime? _date(String s) {
  if (s.isEmpty) return null;
  final p = s.split('/');
  if (p.length != 3) return null;
  return DateTime(int.parse(p[2]), int.parse(p[1]), int.parse(p[0]), 22, 0);
}

String _bucket(String age) {
  final m = RegExp(r'(\d+)').firstMatch(age);
  if (m == null) return 'Tutte le età';
  final min = int.parse(m.group(1)!);
  if (min <= 18) return '18-25';
  if (min <= 24) return '22-30';
  return '25-40';
}

List<int?> _price(String spesa) {
  final s = spesa.toLowerCase();
  if (s.contains('medio-alta') || s.contains('media-alta') || s.contains('media alta')) return [35, 60];
  if (s.contains('alta')) return [50, 100];
  if (s.contains('medio') || s.contains('media')) return [20, 35];
  return [null, null];
}

SpotCategory _cat(String type, String genre) {
  final t = '$type $genre'.toLowerCase();
  if (t.contains('beach') || t.contains('sunset')) return SpotCategory.beach;
  if (t.contains('gastronomic') || t.contains('cous')) return SpotCategory.ristorante;
  // Concerti di artisti (live), distinti dalle serate in discoteca/festival electronic.
  if (t.contains('concerto') || t.contains('live') || t.contains('main event')) return SpotCategory.concerto;
  return SpotCategory.serata;
}

String _image(SpotCategory cat, String genre) {
  final g = genre.toLowerCase();
  if (cat == SpotCategory.beach) return _img('photo-1507525428034-b723cf961d3e');
  if (g.contains('techno') || g.contains('house') || g.contains('edm') || g.contains('elettronic')) {
    return _img('photo-1516450360452-9312f5e86fc7');
  }
  if (g.contains('rap') || g.contains('trap') || g.contains('reggaeton') || g.contains('urban') || g.contains('latin') || g.contains('pop')) {
    return _img('photo-1470229722913-7c0e2dbbafd3');
  }
  return _img('photo-1492684223066-81342ee5ff30');
}

int _score(String crowd) {
  if (crowd.isEmpty) return 78;
  final m = RegExp(r'(\d+)').firstMatch(crowd.replaceAll('.', ''));
  final n = m == null ? 0 : int.parse(m.group(1)!);
  if (n >= 12000) return 95;
  if (n >= 8000) return 90;
  if (n >= 5000) return 85;
  return 80;
}

/// Serate reali pronte per il feed.
final List<NightEvent> serateEvents = () {
  var i = 0;
  return _rows.map((r) {
    i++;
    final cat = r.cat ?? _cat(r.type, r.genre);
    final price = _price(r.spesa);
    final coords = cityCoords[r.city] ?? [37.5, 15.08];
    return NightEvent(
      id: 's$i',
      title: r.title,
      venueName: r.venue,
      category: cat,
      eventType: r.type,
      musicType: r.genre,
      priceMin: price[0],
      priceMax: price[1],
      nightScore: (cat == SpotCategory.serata || cat == SpotCategory.concerto) ? _score(r.crowd) : 0,
      rating: 4.6,
      prConfirmed: true,
      imageUrl: _image(cat, r.genre),
      start: _date(r.date),
      lat: coords[0],
      lng: coords[1],
      city: r.city,
      targetAge: r.age,
      ageBand: _bucket(r.age),
      spesa: r.spesa,
      crowd: r.crowd,
    );
  }).toList();
}();
