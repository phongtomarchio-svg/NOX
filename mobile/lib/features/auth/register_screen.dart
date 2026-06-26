import 'dart:async';
import 'dart:io';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/theme.dart';
import '../../services/auth_service.dart';
import '../../services/phone_verification_service.dart';

/// Onboarding registrazione in 4 step (stile social).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nome = TextEditingController();
  final _cognome = TextEditingController();
  final _nickname = TextEditingController();
  final _email = TextEditingController();
  final _telefono = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  final _picker = ImagePicker();

  int _step = 0;
  bool _obscurePwd = true;
  bool _obscureConfirm = true;
  bool _codeSent = false;
  bool _phoneVerified = false;
  bool _loading = false;
  String? _error;
  Timer? _resendTimer;
  int _resendSeconds = 0;

  String _birthDate = '';
  String _avatarPhoto = '';
  String _avatarEmoji = '🙂';
  Country _selectedCountry = Country.parse('IT');
  final Set<String> _interests = {};

  static const _interestOptions = [
    'Techno',
    'House',
    'Latino',
    'Commerciale',
    'Live Music',
    'Festival',
    'Aperitivi',
    'Beach Party',
    'Hip Hop',
    'Food',
  ];

  static const _emojiOptions = ['🙂', '😎', '🥳', '🔥', '🪩', '🍹', '🎧', '⛵'];

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final c in [
      _nome,
      _cognome,
      _nickname,
      _email,
      _telefono,
      _otp,
      _password,
      _confirm,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    if (_step == 0) {
      setState(() => _loading = true);
      final err = await _validateStepAccount();
      if (!mounted) return;
      setState(() => _loading = false);
      if (err != null) {
        setState(() => _error = err);
        return;
      }
      setState(() => _step = 1);
      return;
    }

    if (_step == 1) {
      if (!_phoneVerified) {
        setState(() =>
            _error = 'Verifica il numero di telefono prima di continuare.');
        return;
      }
      setState(() => _step = 2);
      return;
    }

    if (_step == 2) {
      final err = _validateStepProfile();
      if (err != null) {
        setState(() => _error = err);
        return;
      }
      setState(() => _step = 3);
      return;
    }

    await _submit();
  }

  Future<String?> _validateStepAccount() async {
    if (_nome.text.trim().isEmpty ||
        _nickname.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        _password.text.isEmpty ||
        _confirm.text.isEmpty) {
      return 'Compila tutti i campi obbligatori.';
    }
    if (_password.text != _confirm.text) return 'Le password non coincidono.';
    if (_password.text.length < 6) return 'Password minimo 6 caratteri.';

    final nick = _nickname.text.trim().toLowerCase();
    final available = await AuthService.instance.isNicknameAvailable(nick);
    if (!available) return 'Nickname già in uso.';
    return null;
  }

  String? _validateStepProfile() {
    if (_birthDate.isEmpty) return 'Seleziona la data di nascita.';
    if (_interests.isEmpty) return 'Seleziona almeno un interesse.';
    return null;
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final result = await AuthService.instance.register(
      nome: _nome.text.trim(),
      cognome: _cognome.text.trim(),
      nickname: _nickname.text.trim().toLowerCase(),
      email: _email.text.trim(),
      telefono: _fullPhone,
      password: _password.text,
      birthDate: _birthDate,
      avatarPhoto: _avatarPhoto,
      avatarEmoji: _avatarPhoto.isEmpty ? _avatarEmoji : '',
      interests: _interests.toList(),
      phoneVerified: true,
    );

    if (!mounted) return;
    setState(() => _loading = false);
    if (result != null) {
      setState(() => _error = result);
      return;
    }
    context.go('/');
  }

  Future<void> _sendPhoneCode() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    final local = _normalizedLocalPhone;
    if (local.isEmpty) {
      setState(() => _error = 'Inserisci il numero di telefono locale.');
      return;
    }
    if (!_isPhonePlausibleForCountry(local)) {
      setState(() {
        _error =
            'Numero non valido per ${_selectedCountry.name}. Controlla cifre e formato.';
      });
      return;
    }
    final res = await PhoneVerificationService.instance.sendCode(_fullPhone);
    if (!mounted) return;
    if (!res.ok) {
      setState(() {
        _error = res.error;
        _resendSeconds =
            res.resendAfterSeconds > 0 ? res.resendAfterSeconds : 0;
      });
      if (_resendSeconds > 0) _startResendTimer();
      return;
    }
    setState(() {
      _codeSent = true;
      _phoneVerified = false;
      _resendSeconds = res.resendAfterSeconds > 0 ? res.resendAfterSeconds : 30;
    });
    _startResendTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Codice inviato via SMS'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _verifyPhoneCode() async {
    setState(() => _loading = true);
    final result = await PhoneVerificationService.instance
        .verifyCode(_fullPhone, _otp.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.ok) {
      setState(() => _error = result.error ?? 'Codice telefono non valido.');
      return;
    }
    setState(() {
      _error = null;
      _phoneVerified = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Numero verificato con successo'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = DateTime(now.year - 23, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year - 16, now.month, now.day),
      locale: const Locale('it'),
    );
    if (picked == null) return;
    final dd = picked.day.toString().padLeft(2, '0');
    final mm = picked.month.toString().padLeft(2, '0');
    setState(() => _birthDate = '$dd/$mm/${picked.year}');
  }

  Future<void> _pickAvatar(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (picked == null) return;
    final path = await _persistAvatar(picked);
    if (!mounted) return;
    setState(() {
      _avatarPhoto = path;
      _avatarEmoji = '';
    });
  }

  Future<String> _persistAvatar(XFile picked) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/avatars');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final target =
        File('${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(picked.path).copy(target.path);
    return target.path;
  }

  void _openCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      onSelect: (country) {
        setState(() {
          _selectedCountry = country;
          _codeSent = false;
          _phoneVerified = false;
          _resendSeconds = 0;
          _otp.clear();
        });
      },
    );
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
        return;
      }
      setState(() => _resendSeconds -= 1);
    });
  }

  bool _isPhonePlausibleForCountry(String localDigits) {
    final expectedLen =
        _selectedCountry.example.replaceAll(RegExp(r'[^0-9]'), '').length;
    if (expectedLen == 0) {
      return localDigits.length >= 6 && localDigits.length <= 14;
    }
    return (localDigits.length - expectedLen).abs() <= 2;
  }

  String get _normalizedLocalPhone =>
      _telefono.text.replaceAll(RegExp(r'[^0-9]'), '');

  String get _fullPhone {
    return '+${_selectedCountry.phoneCode}$_normalizedLocalPhone';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crea account',
            style: TextStyle(fontWeight: FontWeight.w800)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_step > 0) {
              setState(() => _step--);
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: (_step + 1) / 4,
                    minHeight: 8,
                    backgroundColor: AppTheme.surfaceHi,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _stepLabel(_step),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              children: [
                if (_step == 0) _accountStep(),
                if (_step == 1) _phoneStep(),
                if (_step == 2) _profileStep(),
                if (_step == 3) _reviewStep(),
                if (_error != null)
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.redAccent.withValues(alpha: 0.4)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.error_outline,
                          color: Colors.redAccent, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_error!,
                            style: const TextStyle(
                                color: Colors.redAccent, fontSize: 13)),
                      ),
                    ]),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: Color(0x14000000))),
        ),
        child: Row(
          children: [
            if (_step > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _loading ? null : () => setState(() => _step--),
                  child: const Text('Indietro'),
                ),
              ),
            if (_step > 0) const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: _loading ? null : _next,
                icon: _loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Icon(
                        _step == 3 ? Icons.celebration : Icons.arrow_forward),
                label: Text(_step == 3 ? 'Crea account' : 'Continua'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dati base',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _input(_nome, 'Nome *', Icons.person_outline)),
            const SizedBox(width: 10),
            Expanded(
                child: _input(_cognome, 'Cognome *', Icons.person_outline)),
          ]),
          _input(_nickname, 'Nickname *', Icons.alternate_email,
              keyboard: TextInputType.text),
          _input(_email, 'Email *', Icons.mail_outline,
              keyboard: TextInputType.emailAddress),
          _inputObscure(_password, 'Password *', _obscurePwd,
              () => setState(() => _obscurePwd = !_obscurePwd)),
          _inputObscure(_confirm, 'Conferma password *', _obscureConfirm,
              () => setState(() => _obscureConfirm = !_obscureConfirm)),
          const Text('Nickname: 3-20 caratteri (a-z, 0-9, _ .)',
              style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        ],
      );

  Widget _phoneStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Protezione account',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _openCountryPicker,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Text(_selectedCountry.flagEmoji,
                      style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${_selectedCountry.name} (+${_selectedCountry.phoneCode})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down,
                      color: AppTheme.textMuted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _input(_telefono, 'Numero (senza prefisso)', Icons.phone_outlined,
              keyboard: TextInputType.phone),
          const SizedBox(height: 2),
          Text(
            _selectedCountry.example.isNotEmpty
                ? 'Formato esempio: ${_selectedCountry.example}'
                : 'Inserisci il numero senza prefisso internazionale.',
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 2),
          Text('Numero completo: $_fullPhone',
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed:
                      (_loading || _resendSeconds > 0) ? null : _sendPhoneCode,
                  icon: const Icon(Icons.sms),
                  label: Text(_codeSent
                      ? (_resendSeconds > 0
                          ? 'Reinvia tra ${_resendSeconds}s'
                          : 'Reinvia codice')
                      : 'Invia codice'),
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                _phoneVerified ? Icons.verified : Icons.shield_outlined,
                color: _phoneVerified ? Colors.green : AppTheme.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_codeSent)
            Row(
              children: [
                Expanded(
                  child: _input(_otp, 'Codice OTP', Icons.verified_outlined,
                      keyboard: TextInputType.number),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _loading ? null : _verifyPhoneCode,
                  child: const Text('Verifica'),
                ),
              ],
            ),
        ],
      );

  Widget _profileStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profilo social',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickBirthDate,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: _dec('Data di nascita *', Icons.cake_outlined),
              child: Text(
                _birthDate.isEmpty ? 'Seleziona data' : _birthDate,
                style: TextStyle(
                  color:
                      _birthDate.isEmpty ? AppTheme.textMuted : AppTheme.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Foto profilo',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppTheme.sunset),
                  borderRadius: BorderRadius.circular(99),
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: const BoxDecoration(
                      color: AppTheme.surface, shape: BoxShape.circle),
                  child: ClipOval(child: _avatarPreview()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _pickAvatar(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galleria'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _pickAvatar(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: const Text('Camera'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Emoji avatar',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _emojiOptions.map((e) {
              final selected = _avatarPhoto.isEmpty && _avatarEmoji == e;
              return GestureDetector(
                onTap: () => setState(() {
                  _avatarEmoji = e;
                  _avatarPhoto = '';
                }),
                child: Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primary : AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 24)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          const Text('Interessi *',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _interestOptions.map((item) {
              final selected = _interests.contains(item);
              return GestureDetector(
                onTap: () => setState(() {
                  selected ? _interests.remove(item) : _interests.add(item);
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.navy : AppTheme.surface,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: selected
                          ? AppTheme.navy
                          : AppTheme.navy.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppTheme.navy,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );

  Widget _reviewStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Conferma profilo',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  CircleAvatar(
                      radius: 26, child: ClipOval(child: _avatarPreview())),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${_nome.text} ${_cognome.text}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('@${_nickname.text.toLowerCase()}',
                            style: const TextStyle(color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Text('📧 ${_email.text}'),
                Text('📱 $_fullPhone'),
                Text('🎂 $_birthDate'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _interests
                      .map((e) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceCool,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(e,
                                style: const TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w700)),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _avatarPreview() {
    if (_avatarPhoto.isNotEmpty) {
      if (_avatarPhoto.startsWith('http')) {
        return Image.network(_avatarPhoto, fit: BoxFit.cover);
      }
      return Image.file(File(_avatarPhoto), fit: BoxFit.cover);
    }
    return Center(
        child: Text(_avatarEmoji, style: const TextStyle(fontSize: 26)));
  }

  String _stepLabel(int step) {
    switch (step) {
      case 0:
        return '1/4 • Account';
      case 1:
        return '2/4 • Verifica telefono';
      case 2:
        return '3/4 • Profilo social';
      default:
        return '4/4 • Conferma';
    }
  }

  Widget _input(
    TextEditingController c,
    String hint,
    IconData icon, {
    TextInputType? keyboard,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: keyboard,
          autocorrect: false,
          cursorColor: AppTheme.primary,
          decoration: _dec(hint, icon),
        ),
      );

  Widget _inputObscure(
    TextEditingController c,
    String hint,
    bool obscure,
    VoidCallback toggle,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          obscureText: obscure,
          autocorrect: false,
          cursorColor: AppTheme.primary,
          decoration: _dec(hint, Icons.lock_outline).copyWith(
            suffixIcon: IconButton(
              onPressed: toggle,
              icon: Icon(
                obscure ? Icons.visibility_off : Icons.visibility,
                color: AppTheme.textMuted,
                size: 20,
              ),
            ),
          ),
        ),
      );

  InputDecoration _dec(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppTheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );
}
