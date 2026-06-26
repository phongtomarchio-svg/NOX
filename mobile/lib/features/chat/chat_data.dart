/// Un messaggio in chat.
class ChatMessage {
  final String text;
  final bool mine;
  final String time;
  const ChatMessage(this.text, this.mine, this.time);
}

/// Una persona vicina con cui chattare.
class ChatPerson {
  final String id;
  final String name;
  final String nick; // nickname/username univoco nell'app (senza @)
  final int age;
  final String emoji;
  final String photo; // foto profilo (Unsplash)
  final int distanceM; // distanza dal nostro posto
  final bool online;
  final String bio;
  final String instagram;
  final String tiktok;
  const ChatPerson({
    required this.id,
    required this.name,
    required this.nick,
    required this.age,
    required this.emoji,
    required this.photo,
    required this.distanceM,
    required this.online,
    required this.bio,
    this.instagram = '',
    this.tiktok = '',
  });

  String get distanceLabel {
    if (distanceM < 1000) return '$distanceM m';
    final km = distanceM / 1000;
    return km >= 10 ? '${km.round()} km' : '${km.toStringAsFixed(1)} km';
  }

  /// È "vicino" se entro 5 km dal nostro posto.
  bool get isNearby => distanceM <= 5000;
}

String _portrait(String id) => 'https://images.unsplash.com/$id?auto=format&fit=crop&w=400&q=70';

const _feedPhotos = [
  'photo-1566737236500-c8ac43014a67', 'photo-1507525428034-b723cf961d3e',
  'photo-1492684223066-81342ee5ff30', 'photo-1505228395891-9a51e7e86bf6',
  'photo-1551024709-8f23befc6f87', 'photo-1470229722913-7c0e2dbbafd3',
  'photo-1516450360452-9312f5e86fc7', 'photo-1502933691298-84fc14542831',
  'photo-1514362545857-3bc16c4c7d1b',
];

/// Foto della bacheca di una persona (demo, variano col seed).
List<String> peoplePosts(String id) {
  final seed = id.codeUnits.fold<int>(0, (a, b) => a + b);
  final n = 6 + (seed % 4); // 6..9 foto
  return List.generate(n, (i) =>
      'https://images.unsplash.com/${_feedPhotos[(seed + i) % _feedPhotos.length]}?auto=format&fit=crop&w=400&q=70');
}

/// Numero follower demo di una persona.
int peopleFollowers(String id) {
  final seed = id.codeUnits.fold<int>(0, (a, b) => a + b);
  return 320 + (seed * 137) % 9000;
}

/// Persone demo, ordinate per distanza crescente dal nostro posto.
final List<ChatPerson> demoPeople = [
  ChatPerson(id: 'u1', name: 'Sofia', nick: 'sofia_ct', age: 24, emoji: '👩🏻', photo: _portrait('photo-1494790108377-be9c29b29330'), distanceM: 120, online: true, bio: 'Cerco compagnia per un aperitivo 🍹', instagram: 'sofia.ct', tiktok: 'sofietta'),
  ChatPerson(id: 'u2', name: 'Matteo', nick: 'matt_exe', age: 27, emoji: '🧑🏻', photo: _portrait('photo-1500648767791-00dcc994a43e'), distanceM: 280, online: true, bio: 'Stasera techno al Tunnel, chi viene?', instagram: 'matt.exe', tiktok: 'matteo_dj'),
  ChatPerson(id: 'u3', name: 'Giulia', nick: 'giuli_sea', age: 23, emoji: '👩🏼', photo: _portrait('photo-1438761681033-6461ffad8d80'), distanceM: 540, online: false, bio: 'Amo il mare e i tramonti 🌅', instagram: 'giuli.sea'),
  ChatPerson(id: 'u4', name: 'Davide', nick: 'dave_ct', age: 29, emoji: '🧔🏻', photo: _portrait('photo-1507003211169-0a1dd7228f2d'), distanceM: 900, online: true, bio: 'Tavolo libero per stasera 🥂', instagram: 'dave.ct', tiktok: 'davide'),
  ChatPerson(id: 'u5', name: 'Chiara', nick: 'chiara_k', age: 25, emoji: '👩🏽', photo: _portrait('photo-1534528741775-53994a69daeb'), distanceM: 1500, online: false, bio: 'Nuova in città, fatemi da guida!', instagram: 'chiara.k'),
  ChatPerson(id: 'u6', name: 'Luca', nick: 'luca_boat', age: 26, emoji: '👨🏻', photo: _portrait('photo-1506794778202-cad84cf45f1d'), distanceM: 2300, online: true, bio: 'Barca domenica, 2 posti liberi ⛵', instagram: 'luca.boat', tiktok: 'lucasail'),
  // Persone più distanti (altre città) — per messaggiare anche da lontano.
  ChatPerson(id: 'u7', name: 'Aurora', nick: 'aurora_tao', age: 27, emoji: '👩🏼', photo: _portrait('photo-1524504388940-b1c1722653e1'), distanceM: 48000, online: true, bio: 'Da Taormina, ci si vede per il weekend? 🌊', instagram: 'aurora.tao'),
  ChatPerson(id: 'u8', name: 'Simone', nick: 'simo_me', age: 30, emoji: '🧑🏻', photo: _portrait('photo-1463453091185-61582044d556'), distanceM: 95000, online: false, bio: 'Messina. Scendo a Catania spesso 🚗', instagram: 'simo'),
  ChatPerson(id: 'u9', name: 'Martina', nick: 'marti_rome', age: 25, emoji: '👩🏻', photo: _portrait('photo-1517841905240-472988babdf9'), distanceM: 310000, online: true, bio: 'Roma, ma sempre in giro per festival 🎶', instagram: 'marti.rome', tiktok: 'martiii'),
]..sort((a, b) => a.distanceM.compareTo(b.distanceM));

ChatPerson personById(String id) => demoPeople.firstWhere((p) => p.id == id);

/// Cerca una persona dal nickname (con o senza @, case-insensitive).
ChatPerson? personByNick(String q) {
  final n = q.trim().replaceAll('@', '').toLowerCase();
  if (n.isEmpty) return null;
  for (final p in demoPeople) {
    if (p.nick.toLowerCase() == n) return p;
  }
  return null;
}

/// Persone che combaciano con la ricerca (nick o nome).
List<ChatPerson> searchPeople(String q) {
  final n = q.trim().replaceAll('@', '').toLowerCase();
  if (n.isEmpty) return [];
  return demoPeople
      .where((p) => p.nick.toLowerCase().contains(n) || p.name.toLowerCase().contains(n))
      .toList();
}

/// Ultimo messaggio demo per la lista chat (seed iniziale del thread).
List<ChatMessage> seedThread(String id) {
  switch (id) {
    case 'u1':
      return const [
        ChatMessage('Ciao! Vai da qualche parte stasera?', false, '21:04'),
        ChatMessage('Pensavo a un aperitivo in centro 🍹', false, '21:04'),
      ];
    case 'u2':
      return const [ChatMessage('Tunnel stasera? 🔊', false, '20:32')];
    case 'u4':
      return const [ChatMessage('Ho un tavolo libero, ti va?', false, '19:50')];
    default:
      return const [];
  }
}
