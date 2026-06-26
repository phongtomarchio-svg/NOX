import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';

/// Bottom sheet per cambiare luogo: cerca qualsiasi città/posto o scegli dalle mete.
Future<void> showLocationPicker(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: AppTheme.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => const _LocationSheet(),
  );
}

class _LocationSheet extends StatefulWidget {
  const _LocationSheet();
  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  final _ctrl = TextEditingController();
  String _q = '';
  bool _searching = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<City> get _matches {
    final q = _q.trim().toLowerCase();
    if (q.isEmpty) return kCities;
    return kCities.where((c) => c.name.toLowerCase().contains(q) || c.region.toLowerCase().contains(q)).toList();
  }

  bool get _exact => kCities.any((c) => c.name.toLowerCase() == _q.trim().toLowerCase());

  Future<void> _selectCustom(String name) async {
    setState(() => _searching = true);
    // breve ricerca (geolocalizzazione persone/locali nel nuovo posto)
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final cur = AppState.I.city;
    AppState.I.city = City(_capitalize(name), 'Ricerca', cur.lat, cur.lng);
    Navigator.pop(context);
  }

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: AppTheme.textMuted.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Dove sei stasera?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: AppTheme.surfaceHi, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                const Icon(Icons.search, color: AppTheme.textMuted, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    autocorrect: false,
                    cursorColor: AppTheme.primary,
                    textInputAction: TextInputAction.search,
                    onChanged: (v) => setState(() => _q = v),
                    onSubmitted: (v) { if (v.trim().isNotEmpty && !_exact) _selectCustom(v.trim()); },
                    decoration: const InputDecoration(
                      hintText: 'Cerca una città o un posto…',
                      border: InputBorder.none, isCollapsed: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                if (_searching)
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary)),
              ]),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (_q.trim().isNotEmpty && !_exact)
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _searching ? null : () => _selectCustom(_q.trim()),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: AppTheme.sea),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(children: [
                          const Icon(Icons.travel_explore, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(child: Text('Vai a "${_q.trim()}"',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                          const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                        ]),
                      ),
                    ),
                  ..._matches.map((c) {
                    final selected = c.name == AppState.I.city.name;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () { AppState.I.city = c; Navigator.pop(context); },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: selected ? AppTheme.primary.withValues(alpha: 0.18) : AppTheme.surfaceHi,
                            borderRadius: BorderRadius.circular(16),
                            border: selected ? Border.all(color: AppTheme.primary, width: 1.5) : null,
                          ),
                          child: Row(children: [
                            Text(selected ? '📍' : '🏖️', style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 12),
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                              Text(c.region, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                            ]),
                            const Spacer(),
                            if (selected) const Icon(Icons.check_circle, color: AppTheme.primary, size: 20),
                          ]),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
