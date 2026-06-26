import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../models/event.dart';
import 'prive_data.dart';

/// Crea un privé: locale, orario, punto d'incontro, descrizione, posti e requisiti.
/// Se passato un [event], il privé è pre-compilato su quella serata.
class CreatePriveScreen extends StatefulWidget {
  final NightEvent? event;
  const CreatePriveScreen({super.key, this.event});
  @override
  State<CreatePriveScreen> createState() => _CreatePriveScreenState();
}

class _CreatePriveScreenState extends State<CreatePriveScreen> {
  final _title = TextEditingController();
  final _venue = TextEditingController();
  final _address = TextEditingController();
  final _meeting = TextEditingController();
  final _desc = TextEditingController();

  DateTime _date = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 23, minute: 0);

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    if (e != null) {
      _title.text = 'Privé · ${e.title}';
      _venue.text = e.venueName;
      _address.text = e.city;
      if (e.start != null) {
        _date = e.start!;
        _time = TimeOfDay(hour: e.start!.hour, minute: e.start!.minute);
      }
      _meeting.text = 'All\'ingresso di ${e.venueName}';
    }
  }
  int _spots = 6;
  RangeValues _ageRange = const RangeValues(20, 32);
  String _gender = 'misto'; // 'misto' | 'M' | 'F'
  bool _verified = false;
  int _minBudget = 0;

  @override
  void dispose() {
    for (final c in [_title, _venue, _address, _meeting, _desc]) {
      c.dispose();
    }
    super.dispose();
  }

  String _whenLabel() {
    const giorni = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];
    return '${giorni[_date.weekday - 1]} · ${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
  }

  void _create() {
    if (_title.text.trim().isEmpty || _venue.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Inserisci almeno titolo e locale'), behavior: SnackBarBehavior.floating));
      return;
    }
    final p = Prive(
      id: 'mp${DateTime.now().millisecondsSinceEpoch}',
      title: _title.text.trim(),
      host: AppState.I.userName,
      venue: _venue.text.trim(),
      address: _address.text.trim(),
      when: _whenLabel(),
      meetingPoint: _meeting.text.trim(),
      description: _desc.text.trim(),
      vibe: const [],
      spotsTaken: 1,
      spotsTotal: _spots,
      req: PriveReq(
        minAge: _ageRange.start.round(),
        maxAge: _ageRange.end.round(),
        gender: _gender == 'misto' ? null : _gender,
        verified: _verified,
        minBudget: _minBudget,
      ),
    );
    AppState.I.createPrive(p);
    context.pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Privé creato! 🎉'), behavior: SnackBarBehavior.floating));
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: _date,
        firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 60)));
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crea il tuo privé')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
        children: [
          if (widget.event != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppTheme.coralPink),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                const Icon(Icons.celebration, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Privé per questa serata',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    Text('${widget.event!.title} · ${widget.event!.venueName}',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
                  ]),
                ),
              ]),
            ),
          ],
          _field(_title, 'Titolo', 'Es. Tavolo VIP cerca 2 ragazze', Icons.title),
          _field(_venue, 'Locale', 'Es. Rooftop Etna', Icons.location_city),
          _field(_address, 'Indirizzo', 'Via, numero, città', Icons.map),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: _picker(Icons.calendar_today, 'Giorno',
                ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'][_date.weekday - 1], _pickDate)),
            const SizedBox(width: 12),
            Expanded(child: _picker(Icons.access_time, 'Ora', _time.format(context), _pickTime)),
          ]),
          const SizedBox(height: 14),
          _field(_meeting, 'Punto d\'incontro', 'Dove e a che ora vedersi prima', Icons.pin_drop),
          _field(_desc, 'Descrizione', 'Racconta com\'è la serata…', Icons.notes, lines: 3),
          const SizedBox(height: 8),
          _label('Posti totali: $_spots'),
          Slider(value: _spots.toDouble(), min: 2, max: 20, divisions: 18, label: '$_spots',
              onChanged: (v) => setState(() => _spots = v.round())),
          const Divider(height: 28),
          const Text('Requisiti per entrare', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          _label('Età: ${_ageRange.start.round()}–${_ageRange.end.round()} anni'),
          RangeSlider(values: _ageRange, min: 18, max: 60, divisions: 42,
              labels: RangeLabels('${_ageRange.start.round()}', '${_ageRange.end.round()}'),
              onChanged: (v) => setState(() => _ageRange = v)),
          const SizedBox(height: 6),
          _label('Genere ammesso'),
          const SizedBox(height: 8),
          Row(children: [
            _genderChip('Misto', 'misto'),
            const SizedBox(width: 8),
            _genderChip('Solo ragazze', 'F'),
            const SizedBox(width: 8),
            _genderChip('Solo ragazzi', 'M'),
          ]),
          const SizedBox(height: 10),
          _label('Budget minimo: €$_minBudget'),
          Slider(value: _minBudget.toDouble(), min: 0, max: 150, divisions: 15, label: '€$_minBudget',
              onChanged: (v) => setState(() => _minBudget = v.round())),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Solo profili verificati'),
            value: _verified,
            onChanged: (v) => setState(() => _verified = v),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
        decoration: const BoxDecoration(
          color: AppTheme.surface, border: Border(top: BorderSide(color: Color(0x14000000)))),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _create,
            icon: const Icon(Icons.celebration),
            label: const Text('Pubblica il privé'),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String hint, IconData icon, {int lines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          maxLines: lines,
          cursorColor: AppTheme.primary,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: lines == 1 ? Icon(icon) : null,
            filled: true,
            fillColor: AppTheme.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      );

  Widget _label(String t) => Text(t, style: const TextStyle(fontWeight: FontWeight.w700));

  Widget _picker(IconData icon, String label, String value, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(icon, size: 15, color: AppTheme.primary), const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted))]),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
        ),
      );

  Widget _genderChip(String label, String value) => Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _gender = value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _gender == value ? AppTheme.primary : AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(label, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                    color: _gender == value ? Colors.white : AppTheme.textMuted)),
          ),
        ),
      );
}
