import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../models/category.dart';
import '../../models/event.dart';

/// Se sei PR/admin apre la pubblicazione, altrimenti chiede il codice PR
/// (il potere PR lo concede il CEO).
void goPublishEvent(BuildContext context) {
  if (AppState.I.isPr) {
    context.push('/event/new');
  } else {
    showBecomePrSheet(context);
  }
}

/// Sheet "Diventa PR": inserisci il codice fornito dal CEO/founder.
void showBecomePrSheet(BuildContext context) {
  final code = TextEditingController();
  showModalBottomSheet(
    context: context,
    backgroundColor: AppTheme.bg,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Diventa PR 📢', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('La pubblicazione delle serate è riservata ai PR autorizzati. '
            'Inserisci il codice che ti ha dato l\'organizzazione.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
        const SizedBox(height: 16),
        TextField(
          controller: code,
          textCapitalization: TextCapitalization.characters,
          cursorColor: AppTheme.primary,
          decoration: InputDecoration(
            hintText: 'Codice PR (es. NOX-PR)',
            prefixIcon: const Icon(Icons.vpn_key),
            filled: true, fillColor: AppTheme.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              if (AppState.I.redeemCode(code.text)) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Sei ${AppState.I.isAdmin ? "Admin (CEO)" : "PR"}! Ora puoi pubblicare 🎉'),
                  behavior: SnackBarBehavior.floating));
                if (AppState.I.isPr) context.push('/event/new');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Codice non valido'), behavior: SnackBarBehavior.floating));
              }
            },
            child: const Text('Sblocca'),
          ),
        ),
      ]),
    ),
  );
}

/// Flusso "Pubblica serata" per i PR: la serata creata entra nel feed della città.
class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});
  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _pr = TextEditingController();
  final _title = TextEditingController();
  final _venue = TextEditingController();
  final _address = TextEditingController();
  final _music = TextEditingController();
  final _age = TextEditingController(text: '18-35');
  double _priceMin = 10, _priceMax = 25;
  DateTime _date = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 23, minute: 0);
  City _city = AppState.I.city;
  SpotCategory _cat = SpotCategory.serata;
  String? _image;
  final _photoUrl = TextEditingController();

  // Capabilities offerte dal locale (le sceglie il PR).
  bool _saltaFila = true;
  bool _tavolo = true;
  bool _prive = true;

  static const _cats = [
    SpotCategory.serata, SpotCategory.concerto, SpotCategory.aperitivo, SpotCategory.beach,
    SpotCategory.barca, SpotCategory.ristorante, SpotCategory.escursione, SpotCategory.attrazione,
  ];
  static const _photos = [
    'photo-1566737236500-c8ac43014a67', 'photo-1492684223066-81342ee5ff30',
    'photo-1470229722913-7c0e2dbbafd3', 'photo-1516450360452-9312f5e86fc7',
    'photo-1507525428034-b723cf961d3e', 'photo-1551024709-8f23befc6f87',
  ];

  @override
  void initState() {
    super.initState();
    _pr.text = AppState.I.userName;
  }

  @override
  void dispose() {
    for (final c in [_pr, _title, _venue, _address, _music, _age, _photoUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  int _ageBand(String s) {
    final m = RegExp(r'(\d+)').firstMatch(s);
    final min = m == null ? 18 : int.parse(m.group(1)!);
    return min;
  }

  String _bandLabel(int min) => min <= 18 ? '18-25' : min <= 24 ? '22-30' : '25-40';

  void _publish() {
    if (_title.text.trim().isEmpty || _venue.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Inserisci almeno titolo e locale'), behavior: SnackBarBehavior.floating));
      return;
    }
    final dt = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    final url = _photoUrl.text.trim();
    final isDisco = _cat == SpotCategory.serata;
    final e = NightEvent(
      id: 'pr${DateTime.now().millisecondsSinceEpoch}',
      title: _title.text.trim(),
      venueName: _venue.text.trim(),
      category: _cat,
      eventType: 'PARTY',
      musicType: _music.text.trim().isEmpty ? null : _music.text.trim(),
      priceMin: _priceMin.round(),
      priceMax: _priceMax.round(),
      nightScore: 75,
      rating: 0,
      prConfirmed: true,
      imageUrl: url.isNotEmpty ? url : _image,
      start: dt,
      lat: _city.lat,
      lng: _city.lng,
      city: _city.name,
      targetAge: _age.text.trim(),
      ageBand: _bandLabel(_ageBand(_age.text)),
      address: _address.text.trim(),
      saltaFila: _saltaFila,
      tavolo: _tavolo,
      prive: isDisco && _prive, // privé solo per discoteche
    );
    AppState.I.addEvent(e, _pr.text.trim().isEmpty ? 'PR' : _pr.text.trim());
    AppState.I.pushNotif('Serata pubblicata', '${e.title} · ${e.venueName} è online', emoji: '📢');
    context.pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Serata pubblicata nel feed! 🎉'), behavior: SnackBarBehavior.floating));
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: _date,
        firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  @override
  Widget build(BuildContext context) {
    const days = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];
    return Scaffold(
      appBar: AppBar(title: const Text('Pubblica serata', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
        children: [
          const Text('Sei un PR? Pubblica la tua serata 📢', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Comparirà nel feed e nella mappa della città.', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 18),
          // Foto
          const Text('Foto della serata', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final url = 'https://images.unsplash.com/${_photos[i]}?auto=format&fit=crop&w=300&q=70';
                final sel = _image == url;
                return GestureDetector(
                  onTap: () => setState(() => _image = url),
                  child: Container(
                    width: 110,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: sel ? AppTheme.primary : Colors.transparent, width: 2.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(url, fit: BoxFit.cover, cacheWidth: 220,
                          errorBuilder: (_, __, ___) => Container(color: AppTheme.surfaceHi)),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _photoUrl,
              cursorColor: AppTheme.primary,
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() {}),
              decoration: _dec('Oppure incolla URL di una foto qualsiasi', Icons.link),
            ),
          ),
          if (_photoUrl.text.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(_photoUrl.text.trim(), fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                          color: AppTheme.surfaceHi,
                          alignment: Alignment.center,
                          child: const Text('URL foto non valido', style: TextStyle(color: AppTheme.textMuted)))),
                ),
              ),
            ),
          _field(_title, 'Titolo serata', Icons.title),
          _field(_venue, 'Locale', Icons.location_city),
          _field(_address, 'Indirizzo', Icons.map),
          _field(_pr, 'Nome PR / organizzatore', Icons.badge),
          const SizedBox(height: 6),
          _label('Categoria'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: _cats.map((c) {
            final sel = c == _cat;
            return GestureDetector(
              onTap: () => setState(() => _cat = c),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: sel ? AppTheme.navy : AppTheme.surface,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: sel ? AppTheme.navy : AppTheme.navy.withValues(alpha: 0.1)),
                ),
                child: Text('${c.emoji} ${c.label}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: sel ? Colors.white : AppTheme.navy)),
              ),
            );
          }).toList()),
          const SizedBox(height: 16),
          _label('Cosa offre il locale'),
          const SizedBox(height: 4),
          _capSwitch('Salta fila', 'Pass con QR per saltare la coda', Icons.bolt,
              _saltaFila, (v) => setState(() => _saltaFila = v)),
          _capSwitch('Tavolo', 'Prenotazione tavolo', Icons.table_bar,
              _tavolo, (v) => setState(() => _tavolo = v)),
          _capSwitch(
              'Privé',
              _cat == SpotCategory.serata ? 'Area privé riservata' : 'Solo per le discoteche',
              Icons.celebration,
              _cat == SpotCategory.serata && _prive,
              _cat == SpotCategory.serata ? (v) => setState(() => _prive = v) : null),
          const SizedBox(height: 16),
          DropdownButtonFormField<City>(
            initialValue: _city,
            isExpanded: true,
            decoration: _dec('Città', Icons.place_outlined),
            items: kCities.map((c) => DropdownMenuItem(value: c, child: Text('${c.name} · ${c.region}'))).toList(),
            onChanged: (c) => setState(() => _city = c ?? _city),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _picker(Icons.calendar_today, 'Giorno', days[_date.weekday - 1], _pickDate)),
            const SizedBox(width: 12),
            Expanded(child: _picker(Icons.access_time, 'Ora', _time.format(context), _pickTime)),
          ]),
          const SizedBox(height: 12),
          _field(_music, 'Genere musicale (es. House, Techno)', Icons.music_note),
          _field(_age, 'Target età (es. 18-35)', Icons.cake),
          const SizedBox(height: 8),
          _label('Prezzo: €${_priceMin.round()} – €${_priceMax.round()}'),
          RangeSlider(
            values: RangeValues(_priceMin, _priceMax), min: 0, max: 150, divisions: 30,
            labels: RangeLabels('€${_priceMin.round()}', '€${_priceMax.round()}'),
            onChanged: (v) => setState(() { _priceMin = v.start; _priceMax = v.end; }),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
        decoration: const BoxDecoration(color: AppTheme.surface, border: Border(top: BorderSide(color: Color(0x14000000)))),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(onPressed: _publish, icon: const Icon(Icons.campaign), label: const Text('Pubblica serata')),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(controller: c, cursorColor: AppTheme.primary, decoration: _dec(hint, icon)),
      );

  Widget _label(String t) => Text(t, style: const TextStyle(fontWeight: FontWeight.w700));

  Widget _capSwitch(String title, String sub, IconData icon, bool value, ValueChanged<bool>? onChanged) {
    final disabled = onChanged == null;
    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppTheme.primary,
        secondary: Icon(icon, color: AppTheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(sub, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      ),
    );
  }

  InputDecoration _dec(String hint, IconData icon) => InputDecoration(
        hintText: hint, prefixIcon: Icon(icon),
        filled: true, fillColor: AppTheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      );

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
}
