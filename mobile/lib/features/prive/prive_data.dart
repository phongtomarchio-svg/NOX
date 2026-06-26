/// Requisiti per entrare in un privé.
class PriveReq {
  final int minAge;
  final int maxAge;
  final String? gender; // 'M' | 'F' | null = misto
  final bool verified;
  final int minBudget;
  const PriveReq({
    this.minAge = 18,
    this.maxAge = 99,
    this.gender,
    this.verified = false,
    this.minBudget = 0,
  });
}

/// Un privé: serata privata creata da un host, aperta a sconosciuti selezionati.
class Prive {
  final String id;
  final String title;
  final String host;
  final String venue;
  final String address; // indirizzo del locale
  final String when; // giorno + orario
  final String meetingPoint; // dove e a che ora incontrarsi prima
  final String description;
  final List<String> vibe;
  final int spotsTaken;
  final int spotsTotal;
  final PriveReq req;
  const Prive({
    required this.id,
    required this.title,
    required this.host,
    required this.venue,
    required this.when,
    required this.spotsTaken,
    required this.spotsTotal,
    required this.req,
    this.address = '',
    this.meetingPoint = '',
    this.description = '',
    this.vibe = const [],
  });
}

const demoPrives = <Prive>[
  Prive(
    id: 'p1', title: 'Tavolo VIP — cerchiamo 2 ragazze', host: 'Luca & co.',
    venue: 'Rooftop Etna', address: 'Via Etnea 320, Catania', when: 'Stasera · 23:30',
    meetingPoint: 'Ingresso del Rooftop alle 23:15', vibe: ['House', 'Champagne', 'Rooftop'],
    description: 'Abbiamo un tavolo in zona privé con bottiglia. Cerchiamo 2 ragazze per completare il gruppo, gente solare e voglia di ballare.',
    spotsTaken: 4, spotsTotal: 6,
    req: PriveReq(minAge: 21, maxAge: 30, gender: 'F', verified: true, minBudget: 40),
  ),
  Prive(
    id: 'p2', title: 'Barca al tramonto, gruppo misto', host: 'Sara',
    venue: 'Sunset Sailing', address: 'Porto di Ognina, pontile 3', when: 'Dom · 18:30',
    meetingPoint: 'Pontile 3 del porto alle 18:00', vibe: ['Aperitivo', 'Mare', 'Chill'],
    description: 'Giro in barca al tramonto con aperitivo a bordo. Gruppo misto e tranquillo, si fa il bagno e si chiacchiera.',
    spotsTaken: 6, spotsTotal: 10,
    req: PriveReq(minAge: 23, maxAge: 38, verified: true, minBudget: 30),
  ),
  Prive(
    id: 'p3', title: 'Pre-serata in centro', host: 'Marco',
    venue: 'Aperitivo Centrale', address: 'Piazza Università, Catania', when: 'Ven · 20:00',
    meetingPoint: 'Sotto la statua in Piazza Università alle 19:45', vibe: ['Spritz', 'Social'],
    description: 'Ci troviamo per un paio di spritz e poi decidiamo insieme dove andare a ballare. Gente nuova benvenuta!',
    spotsTaken: 3, spotsTotal: 8,
    req: PriveReq(minAge: 18, maxAge: 28),
  ),
  Prive(
    id: 'p4', title: 'Solo ragazzi — tavolo techno', host: 'Andrea',
    venue: 'Tunnel Club', address: 'Viale Africa 12, Catania', when: 'Sab · 23:59',
    meetingPoint: 'Cassa del Tunnel alle 23:45', vibe: ['Techno', 'Underground'],
    description: 'Tavolo per la nottata techno. Cerchiamo ragazzi che reggono il ritmo fino all\'alba.',
    spotsTaken: 5, spotsTotal: 6,
    req: PriveReq(minAge: 20, maxAge: 35, gender: 'M', minBudget: 20),
  ),
];

