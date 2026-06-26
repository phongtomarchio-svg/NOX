import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../models/event.dart';
import '../../services/firestore_service.dart';

/// Pass "Salta fila": niente pagamento. Scegli quantità + nota e generi un
/// QR code da mostrare all'ingresso per saltare la coda.
class CheckoutScreen extends StatefulWidget {
  final NightEvent event;
  const CheckoutScreen({super.key, required this.event});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _qty = 1;
  bool _generating = false;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() => _generating = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    final code = 'NL-${Random().nextInt(900000) + 100000}';
    AppState.I.addTicket(TicketOrder(
      eventTitle: widget.event.title,
      venueName: widget.event.venueName,
      tier: 'Salta fila',
      qty: _qty,
      total: 0,
      code: code,
    ));
    // Persistenza su Firestore (fire-and-forget): l'organizzatore vede i pass.
    FirestoreService.instance.createDoc('pass', {
      'tipo': 'salta_fila',
      'code': code,
      'utente': AppState.I.userName,
      'locale': widget.event.venueName,
      'evento': widget.event.title,
      'eventId': widget.event.id,
      'citta': widget.event.city,
      'qty': _qty,
      'nota': _note.text.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    });
    AppState.I.pushNotif('Pass salta fila', '${widget.event.displayName} · ×$_qty', emoji: '🎟️');
    setState(() => _generating = false);
    _showSuccess(code);
  }

  void _showSuccess(String code) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(gradient: LinearGradient(colors: AppTheme.sea), shape: BoxShape.circle),
            child: const Icon(Icons.bolt, color: Colors.white, size: 34),
          ),
          const SizedBox(height: 16),
          const Text('Pass salta fila pronto!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('${widget.event.displayName} · ×$_qty',
              textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textMuted)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12)]),
            child: Column(children: [
              QrImageView(
                data: 'NIGHTLIFE|SALTAFILA|$code|${widget.event.venueName}|x$_qty',
                version: QrVersions.auto,
                size: 168,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppTheme.navy),
                dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square, color: AppTheme.navy),
              ),
              const SizedBox(height: 10),
              Text(code, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2, color: AppTheme.navy)),
              const Text('Mostra il QR all\'ingresso per saltare la fila', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ]),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(ctx); // chiude success
                Navigator.pop(context); // chiude schermata
              },
              child: const Text('Mostra nei miei pass'),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Salta fila')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          // Testata con immagine evento
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(fit: StackFit.expand, children: [
                if (widget.event.imageUrl != null)
                  Image.network(widget.event.imageUrl!, fit: BoxFit.cover, cacheWidth: 700,
                      errorBuilder: (_, __, ___) => Container(color: AppTheme.surfaceHi))
                else
                  Container(color: AppTheme.surfaceHi),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC000000)], stops: [0.4, 1]),
                  ),
                ),
                Positioned(
                  left: 14, right: 14, bottom: 12,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.event.displayName, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    if (widget.event.subtitle.isNotEmpty)
                      Text(widget.event.subtitle,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13)),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(children: [
              Icon(Icons.bolt, color: AppTheme.primary),
              SizedBox(width: 12),
              Expanded(child: Text('Pass gratuito: salti la fila all\'ingresso mostrando il QR.',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
            ]),
          ),
          const SizedBox(height: 18),
          Row(children: [
            const Text('Quante persone', style: TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            _stepBtn(Icons.remove, () { if (_qty > 1) setState(() => _qty--); }),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('$_qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            _stepBtn(Icons.add, () { if (_qty < 10) setState(() => _qty++); }),
          ]),
          const SizedBox(height: 20),
          const Text('Nota (facoltativa)', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            maxLines: 2,
            cursorColor: AppTheme.primary,
            decoration: InputDecoration(
              hintText: 'Es. nomi degli amici, richieste al PR…',
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: Color(0x14000000))),
        ),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _generating ? null : _generate,
            icon: _generating
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.qr_code_2),
            label: Text(_generating ? 'Genero…' : 'Genera pass salta fila'),
          ),
        ),
      ),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap) => Material(
        color: AppTheme.surfaceHi,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(8), child: Icon(icon, size: 20)),
        ),
      );
}
