import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config.dart';

class PhoneCodeResult {
  final bool ok;
  final String? error;
  final int resendAfterSeconds;
  const PhoneCodeResult({
    required this.ok,
    this.error,
    this.resendAfterSeconds = 0,
  });
}

class PhoneVerifyResult {
  final bool ok;
  final String? error;
  final int remainingAttempts;
  const PhoneVerifyResult({
    required this.ok,
    this.error,
    this.remainingAttempts = 0,
  });
}

class PhoneVerificationService {
  PhoneVerificationService._();
  static final PhoneVerificationService instance = PhoneVerificationService._();

  String _normalize(String raw) =>
      raw.replaceAll(RegExp(r'\s+'), '').replaceAll('-', '');

  Future<PhoneCodeResult> sendCode(String phoneRaw) async {
    final phone = _normalize(phoneRaw);
    if (!_isValidPhone(phone)) {
      return const PhoneCodeResult(
        ok: false,
        error: 'Inserisci un numero valido in formato internazionale (+39...).',
      );
    }
    try {
      final uri = Uri.parse('${AppConfig.apiBaseUrl}/auth/phone/send-code');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'phone': phone}),
          )
          .timeout(const Duration(seconds: 15));

      final data = _decodeBody(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return PhoneCodeResult(
          ok: true,
          resendAfterSeconds: _toInt(data['resendAfterSeconds']) ?? 30,
        );
      }
      return PhoneCodeResult(
        ok: false,
        error:
            _extractError(data) ?? 'Invio SMS non riuscito. Riprova tra poco.',
        resendAfterSeconds: _toInt(data['resendAfterSeconds']) ?? 0,
      );
    } on TimeoutException {
      return const PhoneCodeResult(
        ok: false,
        error: 'Timeout rete. Controlla la connessione e riprova.',
      );
    } catch (_) {
      return const PhoneCodeResult(
        ok: false,
        error: 'Servizio OTP non raggiungibile. Riprova tra poco.',
      );
    }
  }

  Future<PhoneVerifyResult> verifyCode(String phoneRaw, String codeRaw) async {
    final phone = _normalize(phoneRaw);
    final code = codeRaw.trim();
    if (!_isValidPhone(phone)) {
      return const PhoneVerifyResult(
        ok: false,
        error: 'Numero di telefono non valido.',
      );
    }
    if (!RegExp(r'^\d{4,8}$').hasMatch(code)) {
      return const PhoneVerifyResult(
        ok: false,
        error: 'Codice OTP non valido.',
      );
    }
    try {
      final uri = Uri.parse('${AppConfig.apiBaseUrl}/auth/phone/verify-code');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'phone': phone, 'code': code}),
          )
          .timeout(const Duration(seconds: 15));

      final data = _decodeBody(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final ok = data['ok'] == true;
        if (ok) return const PhoneVerifyResult(ok: true);
        return PhoneVerifyResult(
          ok: false,
          error: _extractError(data) ?? 'Codice non valido o scaduto.',
          remainingAttempts: _toInt(data['remainingAttempts']) ?? 0,
        );
      }
      return PhoneVerifyResult(
        ok: false,
        error: _extractError(data) ?? 'Verifica codice non riuscita.',
        remainingAttempts: _toInt(data['remainingAttempts']) ?? 0,
      );
    } on TimeoutException {
      return const PhoneVerifyResult(
        ok: false,
        error: 'Timeout rete durante verifica codice.',
      );
    } catch (_) {
      return const PhoneVerifyResult(
        ok: false,
        error: 'Servizio OTP non raggiungibile. Riprova tra poco.',
      );
    }
  }

  bool _isValidPhone(String phone) =>
      RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone);

  Map<String, dynamic> _decodeBody(String body) {
    if (body.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      return const {};
    } catch (_) {
      return const {};
    }
  }

  String? _extractError(Map<String, dynamic> data) {
    final message = data['message'];
    if (message is String && message.trim().isNotEmpty) return message;
    final error = data['error'];
    if (error is String && error.trim().isNotEmpty) return error;
    return null;
  }

  int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }
}
