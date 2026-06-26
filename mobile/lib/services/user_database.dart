import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Un account utente salvato nel database locale.
class UserAccount {
  final String id;
  final String nome;
  final String cognome;
  final String email;
  final String telefono;
  final String _passwordHash;
  final String createdAt;

  UserAccount({
    required this.id,
    required this.nome,
    required this.cognome,
    required this.email,
    required this.telefono,
    required String password,
    String? createdAt,
  })  : _passwordHash = _hash(password),
        createdAt = createdAt ?? DateTime.now().toIso8601String();

  UserAccount._fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        nome = j['nome'] as String,
        cognome = j['cognome'] as String,
        email = (j['email'] as String).toLowerCase(),
        telefono = j['telefono'] as String,
        _passwordHash = j['passwordHash'] as String,
        createdAt = j['createdAt'] as String;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'cognome': cognome,
        'email': email,
        'telefono': telefono,
        'passwordHash': _passwordHash,
        'createdAt': createdAt,
      };

  bool checkPassword(String password) => _passwordHash == _hash(password);

  /// Hash semplice (non crittografico) — sufficiente per demo locale.
  /// In produzione usare argon2/bcrypt lato backend.
  static String _hash(String password) {
    var h = 5381;
    for (final c in password.codeUnits) {
      h = ((h << 5) + h) ^ c;
      h &= 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }
}

/// Database utenti basato su SharedPreferences.
/// Tutti gli account registrati nell'app vengono salvati localmente in JSON.
class UserDatabase {
  UserDatabase._();
  static final UserDatabase instance = UserDatabase._();

  static const _key = 'nox_user_accounts';

  Future<List<UserAccount>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => UserAccount._fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<RegisterResult> register({
    required String nome,
    required String cognome,
    required String email,
    required String telefono,
    required String password,
  }) async {
    final all = await getAll();
    final normalEmail = email.trim().toLowerCase();

    if (normalEmail.isEmpty || password.isEmpty || nome.trim().isEmpty) {
      return RegisterResult.error('Compila tutti i campi obbligatori.');
    }
    if (!RegExp(r'^[\w\.\-]+@[\w\-]+\.\w+$').hasMatch(normalEmail)) {
      return RegisterResult.error('Email non valida.');
    }
    if (password.length < 6) {
      return RegisterResult.error('La password deve essere di almeno 6 caratteri.');
    }
    if (all.any((u) => u.email == normalEmail)) {
      return RegisterResult.error('Email già registrata. Accedi invece.');
    }

    final account = UserAccount(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      nome: nome.trim(),
      cognome: cognome.trim(),
      email: normalEmail,
      telefono: telefono.trim(),
      password: password,
    );

    all.add(account);
    await _save(all);
    return RegisterResult.ok(account);
  }

  Future<UserAccount?> login(String email, String password) async {
    final all = await getAll();
    final normalEmail = email.trim().toLowerCase();
    try {
      final user = all.firstWhere((u) => u.email == normalEmail);
      return user.checkPassword(password) ? user : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _save(List<UserAccount> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(accounts.map((u) => u.toJson()).toList()));
  }

  /// Utile per debug/admin: svuota il database.
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

class RegisterResult {
  final UserAccount? account;
  final String? error;
  RegisterResult.ok(this.account) : error = null;
  RegisterResult.error(this.error) : account = null;
  bool get isOk => account != null;
}
