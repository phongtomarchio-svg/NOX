import 'package:flutter/foundation.dart';
import '../features/chat/chat_data.dart';
import '../features/prive/prive_data.dart';
import '../models/event.dart';

/// Una città selezionabile con il suo centro mappa.
class City {
  final String name;
  final String region;
  final double lat;
  final double lng;
  const City(this.name, this.region, this.lat, this.lng);
}

/// Città disponibili (demo) — mete estive italiane.
const kCities = <City>[
  City('Catania', 'Sicilia', 37.5079, 15.083),
  City('Gallipoli', 'Puglia', 40.0556, 17.9925),
  City('Taormina', 'Sicilia', 37.8526, 15.2876),
  City('Riccione', 'Romagna', 44.0001, 12.6566),
  City('Milano Marittima', 'Romagna', 44.2667, 12.35),
  City('Forte dei Marmi', 'Toscana', 43.9576, 10.1646),
  City('Porto Cervo', 'Sardegna', 41.1289, 9.535),
  City('Capri', 'Campania', 40.5532, 14.2222),
  City('San Vito Lo Capo', 'Sicilia', 38.1740, 12.7360),
  City('Lampedusa', 'Sicilia', 35.5052, 12.6176),
  City('Siracusa', 'Sicilia', 37.0755, 15.2866),
  City('Palermo', 'Sicilia', 38.1157, 13.3615),
];

/// Stato globale minimale dell'app (senza librerie esterne).
/// Sessione utente, città selezionata, preferiti e biglietti acquistati.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState I = AppState._();

  bool loggedIn = false;
  String uid = '';
  String userName = 'Gianmarco';

  // Ruolo: 'user' (default) | 'pr' (può pubblicare serate) | 'admin' (CEO/founder).
  // Il potere PR lo concede il CEO (via codice o, in produzione, dal Manager web).
  String role = 'user';

  // TEMP (test): PR sbloccato per TUTTI così proviamo la pubblicazione.
  // ⚠️ Rimettere a false prima della produzione.
  static const bool prUnlockedForAll = true;
  bool get isPr => prUnlockedForAll || role == 'pr' || role == 'admin';
  bool get isAdmin => role == 'admin';
  bool redeemCode(String code) {
    final c = code.trim().toUpperCase();
    if (c == 'NOX-CEO') {
      role = 'admin';
      notifyListeners();
      return true;
    }
    if (c == 'NOX-PR') {
      role = 'pr';
      notifyListeners();
      return true;
    }
    return false;
  }

  String cognome = '';
  String username = '';
  String email = '';
  String phone = '';
  String birthDate = ''; // gg/mm/aaaa
  List<String> interests = [];
  bool phoneVerified = false;

  void register({
    required String name,
    String cognome = '',
    String username = '',
    String email = '',
    String phone = '',
    String birthDate = '',
    List<String> interests = const [],
    String avatarPhoto = '',
    String avatarEmoji = '',
    bool phoneVerified = false,
    City? city,
  }) {
    applySession(
      name: name,
      cognome: cognome,
      username: username,
      email: email,
      phone: phone,
      birthDate: birthDate,
      interests: interests,
      avatarPhoto: avatarPhoto,
      avatarEmoji: avatarEmoji,
      phoneVerified: phoneVerified,
      city: city,
    );
  }

  /// Imposta sessione da Firebase (uid + profilo Firestore).
  void applySession({
    String uid = '',
    required String name,
    String cognome = '',
    String username = '',
    String email = '',
    String phone = '',
    String birthDate = '',
    List<String> interests = const [],
    String avatarPhoto = '',
    String avatarEmoji = '',
    bool phoneVerified = false,
    String role = 'user',
    City? city,
  }) {
    this.uid = uid;
    userName = name.isEmpty ? 'Ospite' : name;
    this.cognome = cognome;
    this.username = username;
    this.email = email;
    this.phone = phone;
    this.birthDate = birthDate;
    this.interests = List.of(interests);
    this.phoneVerified = phoneVerified;
    if (avatarPhoto.isNotEmpty) {
      this.avatarPhoto = avatarPhoto;
      this.avatarEmoji = '';
    } else if (avatarEmoji.isNotEmpty) {
      this.avatarEmoji = avatarEmoji;
      this.avatarPhoto = '';
    }
    this.role = role;
    if (city != null) _city = city;
    loggedIn = true;
    notifyListeners();
  }

  void clearSession() {
    uid = '';
    loggedIn = false;
    userName = '';
    cognome = '';
    username = '';
    email = '';
    phone = '';
    birthDate = '';
    interests = [];
    phoneVerified = false;
    avatarPhoto = '';
    avatarEmoji = '';
    role = 'user';
    notifyListeners();
  }

  void logout() {
    clearSession();
  }

  // Foto profilo: url foto oppure emoji (se entrambe vuote, iniziale).
  String avatarPhoto = '';
  String avatarEmoji = '';
  void setAvatarPhoto(String url) {
    avatarPhoto = url;
    avatarEmoji = '';
    notifyListeners();
  }

  void setAvatarEmoji(String e) {
    avatarEmoji = e;
    avatarPhoto = '';
    notifyListeners();
  }

  // Profilo (usato per i requisiti dei Privé).
  int age = 25;
  String gender = 'M'; // 'M' | 'F'
  bool verified = true;
  int budget = 50; // € a serata

  // Social: follower, seguiti, foto pubblicate.
  int followers = 248;
  int following = 173;
  final List<String> posts = [];
  void addPost(String url) {
    posts.insert(0, url);
    notifyListeners();
  }

  void removePost(String url) {
    posts.remove(url);
    notifyListeners();
  }

  void updateProfile({int? age, String? gender, int? budget, bool? verified}) {
    if (age != null) this.age = age;
    if (gender != null) this.gender = gender;
    if (budget != null) this.budget = budget;
    if (verified != null) this.verified = verified;
    notifyListeners();
  }

  final Set<String> joinedPrives = {};
  void togglePrive(String id) {
    joinedPrives.contains(id) ? joinedPrives.remove(id) : joinedPrives.add(id);
    notifyListeners();
  }

  // Post caricati dall'utente nel feed Live
  final List<UserLive> userLive = [];
  void addUserLive(String image, String caption) {
    userLive.insert(0, UserLive(image, caption, _now()));
    posts.insert(0, image); // appare anche nella bacheca del profilo
    notifyListeners();
  }

  /// Pubblica un "Real" (BeReal): foto dietro + foto davanti (PiP). Percorsi
  /// locali o URL. Compare nel feed Live con il badge "ADESSO".
  void addUserReal(String back, String front, String caption) {
    userLive.insert(0, UserLive(back, caption, _now(), frontImage: front));
    posts.insert(0, back);
    notifyListeners();
  }

  // Like del feed Live
  final Set<String> likedLive = {};
  bool isLiked(String id) => likedLive.contains(id);
  void toggleLike(String id) {
    likedLive.contains(id) ? likedLive.remove(id) : likedLive.add(id);
    notifyListeners();
  }

  // Check-in: "sono qui ora" su un locale (uno alla volta)
  String? checkedIn;
  void toggleCheckIn(String eventId) {
    checkedIn = checkedIn == eventId ? null : eventId;
    notifyListeners();
  }

  // Galleria foto/video aggiunte dagli utenti su una serata (per evento)
  final Map<String, List<String>> _eventGallery = {};
  List<String> eventGallery(String id) => _eventGallery[id] ?? const [];
  void addEventPhoto(String id, String url) {
    (_eventGallery[id] ??= []).insert(0, url);
    notifyListeners();
  }

  // Commenti scritti dall'utente nel feed Live (per post)
  final Map<String, List<String>> _liveComments = {};
  List<String> liveComments(String id) => _liveComments[id] ?? const [];
  void addLiveComment(String id, String text) {
    (_liveComments[id] ??= []).add(text);
    notifyListeners();
  }

  // Persone seguite
  final Set<String> followingPeople = {};
  bool isFollowing(String id) => followingPeople.contains(id);
  void toggleFollow(String id) {
    followingPeople.contains(id)
        ? followingPeople.remove(id)
        : followingPeople.add(id);
    notifyListeners();
  }

  // Serate pubblicate dai PR (compaiono nel feed)
  final List<NightEvent> createdEvents = [];

  // ─── Eventi dai siti esterni (xceed.me, ticketsms ecc.) ─────────────────
  final List<NightEvent> siteEvents = [];
  bool siteEventsLoaded = false;

  void setSiteEvents(List<NightEvent> events) {
    siteEvents
      ..clear()
      ..addAll(events);
    siteEventsLoaded = true;
    notifyListeners();
  }

  /// Tutti gli eventi: creati + demo/firebase + siti.
  List<NightEvent> allEvents(String city) {
    final demo = createdEvents;
    final fromSites = siteEvents
        .where((e) => e.city.toLowerCase() == city.toLowerCase())
        .toList();
    final ids = fromSites.map((e) => e.id).toSet();
    return [...demo, ...fromSites.where((e) => !ids.contains(e.id) || true)];
  }

  final Map<String, String> _eventPr = {};
  void addEvent(NightEvent e, String prName) {
    createdEvents.insert(0, e);
    _eventPr[e.id] = prName;
    notifyListeners();
  }

  String? eventPr(String id) => _eventPr[id];

  final List<Prive> createdPrives = [];
  Prive createPrive(Prive p) {
    createdPrives.insert(0, p);
    notifyListeners();
    return p;
  }

  final List<Reservation> reservations = [];
  void addReservation(Reservation r) {
    reservations.insert(0, r);
    notifyListeners();
  }

  // Chat: thread per persona (seed lazy dai dati demo).
  final Map<String, List<ChatMessage>> _chats = {};
  List<ChatMessage> thread(String personId) =>
      _chats.putIfAbsent(personId, () => List.of(seedThread(personId)));

  String _now() {
    final d = DateTime.now();
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  void sendMessage(String personId, String text) {
    thread(personId).add(ChatMessage(text, true, _now()));
    notifyListeners();
  }

  void receiveMessage(String personId, String text) {
    thread(personId).add(ChatMessage(text, false, _now()));
    notifyListeners();
  }

  // Notifiche in-app
  final List<AppNotif> notifications = [];
  int unread = 0;
  void pushNotif(String title, String body, {String emoji = '💬'}) {
    notifications.insert(0, AppNotif(title, body, emoji, _now()));
    unread++;
    notifyListeners();
  }

  void markNotifsRead() {
    if (unread == 0) return;
    unread = 0;
    notifyListeners();
  }

  ChatMessage? lastMessage(String personId) {
    final t = thread(personId);
    return t.isEmpty ? null : t.last;
  }

  City _city = kCities.first;
  City get city => _city;
  set city(City c) {
    _city = c;
    notifyListeners();
  }

  final Set<String> _saved = {};
  Set<String> get saved => _saved;
  bool isSaved(String id) => _saved.contains(id);
  void toggleSaved(String id) {
    _saved.contains(id) ? _saved.remove(id) : _saved.add(id);
    notifyListeners();
  }

  /// Biglietti/prenotazioni confermati: titolo evento -> riepilogo.
  final List<TicketOrder> tickets = [];
  void addTicket(TicketOrder o) {
    tickets.insert(0, o);
    notifyListeners();
  }

  // Gruppi
  final List<Group> groups = [];
  Group createGroup(String name, List<String> memberIds) {
    final g = Group(
      id: 'g${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      memberIds: memberIds,
    );
    groups.insert(0, g);
    notifyListeners();
    return g;
  }

  Group? groupById(String id) {
    for (final g in groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  void sendGroupMessage(String groupId, String text) {
    groupById(groupId)?.messages.add(ChatMessage(text, true, _now()));
    notifyListeners();
  }

  void login(String name) {
    userName = name.isEmpty ? 'Ospite' : name;
    loggedIn = true;
    notifyListeners();
  }
}

/// Un momento caricato dall'utente nel feed Live.
/// Se [frontImage] è valorizzato, è un "Real" (foto doppia BeReal).
class UserLive {
  final String image; // foto principale (dietro)
  final String caption;
  final String time;
  final String? frontImage; // foto frontale (PiP) — solo per i Real
  UserLive(this.image, this.caption, this.time, {this.frontImage});
}

/// Una notifica in-app.
class AppNotif {
  final String title;
  final String body;
  final String emoji;
  final String time;
  AppNotif(this.title, this.body, this.emoji, this.time);
}

/// Un gruppo creato dall'utente.
class Group {
  final String id;
  final String name;
  final List<String> memberIds;
  final List<ChatMessage> messages;
  Group({required this.id, required this.name, required this.memberIds})
      : messages = [];
}

/// Una prenotazione ristorante/tavolo confermata (demo).
class Reservation {
  final String venueName;
  final DateTime dateTime;
  final int people;
  final String notes;
  final String code;
  Reservation({
    required this.venueName,
    required this.dateTime,
    required this.people,
    required this.notes,
    required this.code,
  });
}

/// Un ordine biglietto confermato (demo).
class TicketOrder {
  final String eventTitle;
  final String venueName;
  final String tier;
  final int qty;
  final double total;
  final DateTime purchasedAt;
  final String code;
  TicketOrder({
    required this.eventTitle,
    required this.venueName,
    required this.tier,
    required this.qty,
    required this.total,
    required this.code,
  }) : purchasedAt = DateTime.now();
}
