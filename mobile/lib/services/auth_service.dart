import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_state.dart';
import '../core/firebase_options.dart';

/// Autenticazione Firebase tramite REST API.
/// Nessun pacchetto SDK nativo — funziona su Windows, Edge, Android, iOS.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _authBase = 'https://identitytoolkit.googleapis.com/v1/accounts';
  static const _firestoreBase = 'https://firestore.googleapis.com/v1';
  static const _prefsUid = '_nox_uid';
  static const _prefsToken = '_nox_token';
  static const _prefsRefresh = '_nox_refresh';

  String get _apiKey => DefaultFirebaseOptions.apiKey;
  String get _projectId => DefaultFirebaseOptions.projectId;

  // uid e token tenuti in memoria per operazioni successive (es. update profilo)
  // ignore: unused_field
  String? _currentUid;
  // ignore: unused_field
  String? _currentToken;

  /// Ripristina sessione salvata all'avvio.
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString(_prefsUid);
    final token = prefs.getString(_prefsToken);
    final refresh = prefs.getString(_prefsRefresh);
    if (uid == null || token == null) return;
    _currentUid = uid;
    _currentToken = token;
    // Prova a ricaricare il profilo; se il token è scaduto usa il refresh.
    final ok = await _loadProfile(uid, token);
    if (!ok && refresh != null) {
      final newToken = await _refreshToken(refresh);
      if (newToken != null) {
        _currentToken = newToken;
        await prefs.setString(_prefsToken, newToken);
        await _loadProfile(uid, newToken);
      }
    }
  }

  // ─── Registrazione ──────────────────────────────────────────────────────────
  Future<String?> register({
    required String nome,
    required String cognome,
    required String nickname,
    required String email,
    required String telefono,
    required String password,
    required String birthDate,
    required String avatarPhoto,
    required String avatarEmoji,
    required List<String> interests,
    required bool phoneVerified,
  }) async {
    if (nome.trim().isEmpty ||
        nickname.trim().isEmpty ||
        email.trim().isEmpty ||
        password.isEmpty) {
      return 'Compila tutti i campi obbligatori.';
    }
    final nick = nickname.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9_.]{3,20}$').hasMatch(nick)) {
      return 'Nickname non valido (3-20, solo lettere, numeri, _ .)';
    }
    if (password.length < 6) return 'Password minimo 6 caratteri.';
    if (!phoneVerified) return 'Verifica prima il numero di telefono.';
    final available = await isNicknameAvailable(nick);
    if (!available) return 'Nickname già in uso.';

    final signUpRes = await http.post(
      Uri.parse('$_authBase:signUp?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'returnSecureToken': true,
      }),
    );

    final signUpData = jsonDecode(signUpRes.body) as Map<String, dynamic>;
    if (signUpRes.statusCode >= 400) {
      return _mapError(signUpData);
    }

    final uid = signUpData['localId'] as String;
    final idToken = signUpData['idToken'] as String;
    final refreshToken = signUpData['refreshToken'] as String;

    // Salva profilo su Firestore
    await _saveProfile(uid, idToken, {
      'nome': nome.trim(),
      'cognome': cognome.trim(),
      'nickname': nick,
      'email': email.trim().toLowerCase(),
      'telefono': telefono.trim(),
      'birthDate': birthDate.trim(),
      'avatarPhoto': avatarPhoto.trim(),
      'avatarEmoji': avatarEmoji.trim(),
      'interests': interests,
      'phoneVerified': phoneVerified,
      'role': 'user',
    });

    await _persistSession(uid, idToken, refreshToken);
    _currentUid = uid;
    _currentToken = idToken;
    AppState.I.applySession(
      uid: uid,
      name: nome.trim(),
      cognome: cognome.trim(),
      username: nick,
      email: email.trim(),
      phone: telefono.trim(),
      birthDate: birthDate.trim(),
      interests: interests,
      avatarPhoto: avatarPhoto.trim(),
      avatarEmoji: avatarEmoji.trim(),
      phoneVerified: phoneVerified,
    );
    return null;
  }

  /// Verifica unicità nickname su Firestore.
  Future<bool> isNicknameAvailable(String nickname,
      {String? excludingUid}) async {
    final nick = nickname.trim().toLowerCase();
    if (nick.isEmpty) return false;
    try {
      final uri = Uri.parse(
          '$_firestoreBase/projects/$_projectId/databases/(default)/documents:runQuery?key=$_apiKey');
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'structuredQuery': {
            'from': [
              {'collectionId': 'users'}
            ],
            'where': {
              'fieldFilter': {
                'field': {'fieldPath': 'nickname'},
                'op': 'EQUAL',
                'value': {'stringValue': nick}
              }
            },
            'limit': 1,
          }
        }),
      );
      if (res.statusCode >= 400) return true;
      final rows = jsonDecode(res.body);
      if (rows is! List) return true;
      for (final row in rows) {
        final doc = (row as Map?)?['document'];
        if (doc is! Map) continue;
        final name = (doc['name'] as String?) ?? '';
        if (excludingUid != null && name.endsWith('/$excludingUid')) continue;
        return false;
      }
      return true;
    } catch (_) {
      // Non bloccare registrazione se la check non è disponibile.
      return true;
    }
  }

  // ─── Login email/password ────────────────────────────────────────────────────
  Future<String?> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$_authBase:signInWithPassword?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'returnSecureToken': true,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 400) return _mapError(data);

    final uid = data['localId'] as String;
    final idToken = data['idToken'] as String;
    final refreshToken = data['refreshToken'] as String;

    await _persistSession(uid, idToken, refreshToken);
    _currentUid = uid;
    _currentToken = idToken;
    await _loadProfile(uid, idToken);
    return null;
  }

  // ─── Login social (stub — apre link nella console) ───────────────────────────
  /// Google, Apple, Facebook richiedono OAuth flow nel browser.
  /// Per ora mostrano un messaggio chiaro.
  Future<String?> signInWithGoogle() async =>
      'Login Google: abilita il provider nella console Firebase e aggiungi il Google Sign-In SDK.';

  Future<String?> signInWithApple() async =>
      'Login Apple disponibile solo su iOS/macOS con Apple Developer account.';

  Future<String?> signInWithFacebook() async =>
      'Login Facebook: completa la configurazione Meta Developers e abilita il provider su Firebase.';

  // ─── Logout ─────────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    _currentUid = null;
    _currentToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsUid);
    await prefs.remove(_prefsToken);
    await prefs.remove(_prefsRefresh);
    AppState.I.clearSession();
  }

  // ─── Helpers privati ─────────────────────────────────────────────────────────
  Future<void> _saveProfile(
      String uid, String idToken, Map<String, dynamic> fields) async {
    final encoded = fields.map((k, v) => MapEntry(k, _toFirestoreValue(v)));
    await http.patch(
      Uri.parse(
          '$_firestoreBase/projects/$_projectId/databases/(default)/documents/users/$uid?key=$_apiKey'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken',
      },
      body: jsonEncode({'fields': encoded}),
    );
  }

  Future<bool> _loadProfile(String uid, String idToken) async {
    final res = await http.get(
      Uri.parse(
          '$_firestoreBase/projects/$_projectId/databases/(default)/documents/users/$uid?key=$_apiKey'),
      headers: {'Authorization': 'Bearer $idToken'},
    );
    if (res.statusCode >= 400) return false;

    final doc = jsonDecode(res.body) as Map<String, dynamic>;
    final f = (doc['fields'] as Map<String, dynamic>?) ?? {};

    String str(String k) => ((f[k] as Map?)?['stringValue'] as String?) ?? '';
    bool boolVal(String k) =>
        ((f[k] as Map?)?['booleanValue'] as bool?) ??
        str(k).toLowerCase() == 'true';
    List<String> listStr(String k) {
      final arr = ((f[k] as Map?)?['arrayValue'] as Map?)?['values'] as List?;
      if (arr == null) return const [];
      return arr
          .map((v) => ((v as Map?)?['stringValue'] as String?) ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }

    AppState.I.applySession(
      uid: uid,
      name: str('nome').isNotEmpty ? str('nome') : 'Utente',
      cognome: str('cognome'),
      username: str('nickname'),
      email: str('email'),
      phone: str('telefono'),
      birthDate: str('birthDate'),
      interests: listStr('interests'),
      avatarPhoto: str('avatarPhoto'),
      avatarEmoji: str('avatarEmoji'),
      phoneVerified: boolVal('phoneVerified'),
      role: str('role').isNotEmpty ? str('role') : 'user',
    );
    return true;
  }

  Map<String, dynamic> _toFirestoreValue(dynamic value) {
    if (value is bool) return {'booleanValue': value};
    if (value is int) return {'integerValue': value.toString()};
    if (value is double) return {'doubleValue': value};
    if (value is List<String>) {
      return {
        'arrayValue': {
          'values': value.map((e) => {'stringValue': e}).toList(),
        }
      };
    }
    return {'stringValue': value?.toString() ?? ''};
  }

  Future<String?> _refreshToken(String refreshToken) async {
    final res = await http.post(
      Uri.parse('https://securetoken.googleapis.com/v1/token?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'grant_type': 'refresh_token', 'refresh_token': refreshToken}),
    );
    if (res.statusCode >= 400) return null;
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['id_token'] as String?;
  }

  Future<void> _persistSession(
      String uid, String idToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsUid, uid);
    await prefs.setString(_prefsToken, idToken);
    await prefs.setString(_prefsRefresh, refreshToken);
  }

  String _mapError(Map<String, dynamic> body) {
    final code = (body['error'] as Map?)?['message'] as String? ?? '';
    switch (code) {
      case 'EMAIL_EXISTS':
        return 'Email già registrata. Accedi invece.';
      case 'INVALID_EMAIL':
        return 'Email non valida.';
      case 'WEAK_PASSWORD : Password should be at least 6 characters':
      case 'WEAK_PASSWORD':
        return 'Password troppo debole (minimo 6 caratteri).';
      case 'EMAIL_NOT_FOUND':
      case 'INVALID_PASSWORD':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Email o password errata.';
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
        return 'Troppi tentativi. Riprova tra qualche minuto.';
      case 'USER_DISABLED':
        return 'Account disabilitato. Contatta il supporto.';
      default:
        return code.isNotEmpty ? code : 'Errore autenticazione.';
    }
  }
}
