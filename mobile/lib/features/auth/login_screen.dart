import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../widgets/animations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  static const _bg =
      'https://images.unsplash.com/photo-1505228395891-9a51e7e86bf6?auto=format&fit=crop&w=1200&q=80';
  static const _aqua = Color(0xFF2DD4BF);
  static const _coral = Color(0xFFFF7A59);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    setState(() { _loading = true; _error = null; });

    final err = await AuthService.instance.login(
      _email.text.trim(),
      _password.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (err != null) {
      setState(() => _error = err);
      return;
    }
    context.go('/');
  }

  Future<void> _socialLogin(Future<String?> Function() fn) async {
    setState(() { _loading = true; _error = null; });
    final err = await fn();
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0E7C86), _aqua, _coral],
              ),
            ),
          ),
          Image.network(
            _bg,
            fit: BoxFit.cover,
            frameBuilder: (_, child, frame, wasSync) => AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 350),
              child: child,
            ),
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.88),
                ],
                stops: const [0, 0.4, 1],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(26, 0, 26, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  const FloatingY(child: FadeInUp(child: Text('🌙', style: TextStyle(fontSize: 54)))),
                  const SizedBox(height: 10),
                  const FadeInUp(
                    delayMs: 80,
                    child: Text(
                      'NOX',
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                  FadeInUp(
                    delayMs: 140,
                    child: Text(
                      'La tua guida alla città, ovunque tu sia.',
                      style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.9)),
                    ),
                  ),
                  const SizedBox(height: 48),

                  // ── Email ──────────────────────────────────────────────
                  FadeInUp(
                    delayMs: 180,
                    child: _field(
                      controller: _email,
                      hint: 'Email',
                      icon: Icons.mail_outline,
                      keyboard: TextInputType.emailAddress,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Password ───────────────────────────────────────────
                  FadeInUp(
                    delayMs: 220,
                    child: _field(
                      controller: _password,
                      hint: 'Password',
                      icon: Icons.lock_outline,
                      obscure: _obscure,
                      suffix: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                          color: Colors.white.withValues(alpha: 0.7),
                          size: 20,
                        ),
                      ),
                      onSubmitted: (_) => _login(),
                    ),
                  ),

                  // ── Errore ─────────────────────────────────────────────
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    FadeInUp(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(children: [
                          const Icon(Icons.error_outline, color: Colors.redAccent, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_error!,
                                style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                          ),
                        ]),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // ── Pulsante Accedi ────────────────────────────────────
                  FadeInUp(
                    delayMs: 260,
                    child: SizedBox(
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [_coral, _aqua]),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: _aqua.withValues(alpha: 0.4),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: FilledButton(
                          onPressed: _loading ? null : _login,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 17),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Accedi',
                                  style: TextStyle(
                                      fontSize: 17, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Divisore "oppure" ──────────────────────────────────
                  FadeInUp(
                    delayMs: 300,
                    child: Row(children: [
                      Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.3))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('oppure',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 13)),
                      ),
                      Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.3))),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // ── Social login ───────────────────────────────────────
                  FadeInUp(
                    delayMs: 340,
                    child: Column(children: [
                      Row(children: [
                        Expanded(child: _socialBtn(Icons.g_mobiledata, 'Google',
                            () => _socialLogin(AuthService.instance.signInWithGoogle))),
                        const SizedBox(width: 10),
                        Expanded(child: _socialBtn(Icons.apple, 'Apple',
                            () => _socialLogin(AuthService.instance.signInWithApple))),
                      ]),
                      const SizedBox(height: 10),
                      _socialBtn(Icons.facebook, 'Continua con Facebook',
                          () => _socialLogin(AuthService.instance.signInWithFacebook),
                          full: true),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // ── Link registrazione ─────────────────────────────────
                  FadeInUp(
                    delayMs: 380,
                    child: Center(
                      child: TextButton(
                        onPressed: () => context.push('/register'),
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w600),
                            children: const [
                              TextSpan(text: 'Nuovo qui?  '),
                              TextSpan(
                                text: 'Crea un account',
                                style: TextStyle(
                                    color: _aqua, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboard,
    Widget? suffix,
    ValueChanged<String>? onSubmitted,
  }) =>
      TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        cursorColor: _aqua,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
          prefixIcon: Icon(icon, color: Colors.white.withValues(alpha: 0.75)),
          suffixIcon: suffix,
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.15),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none),
        ),
      );

  Widget _socialBtn(IconData icon, String label, VoidCallback onTap,
          {bool full = false}) =>
      SizedBox(
        width: full ? double.infinity : null,
        child: OutlinedButton.icon(
          onPressed: _loading ? null : onTap,
          icon: Icon(icon, color: Colors.white, size: 22),
          label: Text(label,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );
}
