import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../models/event.dart';
import '../../services/firestore_service.dart';

/// Prenotazione tavolo al ristorante: data, ora, coperti e note.
class ReservationScreen extends StatefulWidget {
  final NightEvent event;
  const ReservationScreen({super.key, required this.event});
  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 30);
  int _people = 2;
  final _notes = TextEditingController();
  bool _saving = false;

  static const _noteChips = ['Tavolo all\'aperto', 'Vista mare', 'Allergie / intolleranze', 'Compleanno', 'Seggiolone'];

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 120)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  Future<void> _confirm() async {
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final dt = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    final code = 'RS-${Random().nextInt(900000) + 100000}';
    AppState.I.addReservation(Reservation(
      venueName: widget.event.venueName,
      dateTime: dt,
      people: _people,
      notes: _notes.text.trim(),
      code: code,
    ));
    // Persistenza su Firestore (fire-and-forget).
    FirestoreService.instance.createDoc('prenotazioni', {
      'tipo': 'tavolo',
      'code': code,
      'utente': AppState.I.userName,
      'locale': widget.event.venueName,
      'eventId': widget.event.id,
      'citta': widget.event.city,
      'coperti': _people,
      'quando': dt.toIso8601String(),
      'note': _notes.text.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    });
    setState(() => _saving = false);
    _showSuccess(code, dt);
  }

  void _showSuccess(String code, DateTime dt) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Tavolo prenotato! 🍽️', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('${widget.event.venueName} · $_people coperti',
              textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textMuted)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12)]),
            child: Column(children: [
              QrImageView(
                data: 'NIGHTLIFE-TAVOLO|$code|${widget.event.venueName}|$_people|${DateFormat('dd/MM HH:mm').format(dt)}',
                version: QrVersions.auto,
                size: 168,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppTheme.navy),
                dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppTheme.navy),
              ),
              const SizedBox(height: 10),
              Text(code, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2, color: AppTheme.navy)),
              const Text('Mostra il QR al ristorante', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ]),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Fatto'),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEE d MMM', 'it').format(_date);
    return Scaffold(
      appBar: AppBar(title: const Text('Prenota tavolo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
        children: [
          Text(widget.event.venueName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(widget.event.title, style: const TextStyle(color: AppTheme.textMuted)),
          const SizedBox(height: 22),
          Row(children: [
            Expanded(child: _pickField(Icons.calendar_today, 'Data', dateLabel, _pickDate)),
            const SizedBox(width: 12),
            Expanded(child: _pickField(Icons.access_time, 'Ora', _time.format(context), _pickTime)),
          ]),
          const SizedBox(height: 16),
          const Text('Coperti', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              const Icon(Icons.people_outline, color: AppTheme.primary),
              const SizedBox(width: 12),
              Text('$_people ${_people == 1 ? "persona" : "persone"}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              _round(Icons.remove, () { if (_people > 1) setState(() => _people--); }),
              const SizedBox(width: 14),
              _round(Icons.add, () { if (_people < 20) setState(() => _people++); }),
            ]),
          ),
          const SizedBox(height: 18),
          const Text('Note per il ristorante', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _noteChips.map((c) => ActionChip(
                  backgroundColor: AppTheme.surfaceHi,
                  side: BorderSide.none,
                  label: Text(c, style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    final t = _notes.text;
                    setState(() => _notes.text = t.isEmpty ? c : '$t, $c');
                  },
                )).toList(),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notes,
            maxLines: 3,
            cursorColor: AppTheme.primary,
            decoration: InputDecoration(
              hintText: 'Es. tavolo tranquillo, anniversario, intolleranza al glutine…',
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: Color(0x14000000))),
        ),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _saving ? null : _confirm,
            icon: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.event_available),
            label: Text(_saving ? 'Prenotazione…' : 'Conferma prenotazione'),
          ),
        ),
      ),
    );
  }

  Widget _pickField(IconData icon, String label, String value, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 16, color: AppTheme.primary),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            ]),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
        ),
      );

  Widget _round(IconData icon, VoidCallback onTap) => Material(
        color: AppTheme.surfaceHi,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(8), child: Icon(icon, size: 18, color: AppTheme.navy)),
        ),
      );
}
