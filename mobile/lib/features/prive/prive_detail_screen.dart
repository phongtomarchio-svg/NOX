import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../widgets/animations.dart';
import 'prive_data.dart';
import 'prive_screen.dart' show allPrives, ineligibleReason;

/// Dettaglio di un privé: tutte le info per incontrarsi (locale, orario,
/// punto d'incontro, descrizione, requisiti) + richiesta di partecipazione.
class PriveDetailScreen extends StatelessWidget {
  final String priveId;
  const PriveDetailScreen({super.key, required this.priveId});

  Prive? _find() {
    for (final p in allPrives()) {
      if (p.id == priveId) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dettaglio privé')),
      body: AnimatedBuilder(
        animation: AppState.I,
        builder: (context, _) {
          final p = _find();
          if (p == null) return const Center(child: Text('Privé non trovato'));
          final reason = ineligibleReason(p.req);
          final eligible = reason == null;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
            children: [
              // Titolo + posti
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppTheme.coralPink),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.person, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text('Host: ${p.host}', style: TextStyle(color: Colors.white.withValues(alpha: 0.95))),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(20)),
                      child: Text('${p.spotsTaken}/${p.spotsTotal} posti',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: 18),
              if (p.description.isNotEmpty) ...[
                FadeInUp(child: Text(p.description, style: const TextStyle(height: 1.45))),
                const SizedBox(height: 18),
              ],
              const Text('Dove e quando', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 10),
              _info(Icons.location_city, 'Locale', p.venue),
              if (p.address.isNotEmpty) _info(Icons.map, 'Indirizzo', p.address),
              _info(Icons.event, 'Quando', p.when),
              if (p.meetingPoint.isNotEmpty) _info(Icons.pin_drop, 'Punto d\'incontro', p.meetingPoint),
              const SizedBox(height: 18),
              const Text('Requisiti', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: _reqChips(p.req)),
              if (p.vibe.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text('Vibe', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: p.vibe.map((v) => Chip(
                      label: Text(v), backgroundColor: AppTheme.surfaceCool, side: BorderSide.none)).toList()),
              ],
              if (!eligible) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppTheme.rose.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    const Icon(Icons.lock, color: AppTheme.rose, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Non puoi unirti: $reason',
                        style: const TextStyle(color: AppTheme.rose, fontWeight: FontWeight.w600))),
                  ]),
                ),
              ],
            ],
          );
        },
      ),
      bottomSheet: AnimatedBuilder(
        animation: AppState.I,
        builder: (context, _) {
          final p = _find();
          if (p == null) return const SizedBox.shrink();
          final reason = ineligibleReason(p.req);
          final eligible = reason == null;
          final joined = AppState.I.joinedPrives.contains(p.id);
          return Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
            decoration: const BoxDecoration(
              color: AppTheme.surface, border: Border(top: BorderSide(color: Color(0x14000000)))),
            child: SizedBox(
              width: double.infinity,
              child: joined
                  ? OutlinedButton.icon(
                      onPressed: () => AppState.I.togglePrive(p.id),
                      icon: const Icon(Icons.check, color: AppTheme.primary),
                      label: const Text('Richiesta inviata — annulla'))
                  : FilledButton.icon(
                      onPressed: eligible
                          ? () {
                              AppState.I.togglePrive(p.id);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text('Richiesta inviata a ${p.host} 🎉'),
                                behavior: SnackBarBehavior.floating));
                            }
                          : null,
                      icon: Icon(eligible ? Icons.group_add : Icons.lock),
                      label: Text(eligible ? 'Richiedi di unirti' : 'Requisiti non soddisfatti')),
            ),
          );
        },
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: Decos.card(radius: R.md),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: AppTheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
      );

  List<Widget> _reqChips(PriveReq r) {
    final chips = <String>['${r.minAge}–${r.maxAge} anni'];
    if (r.gender != null) chips.add(r.gender == 'F' ? 'Solo ragazze' : 'Solo ragazzi');
    if (r.verified) chips.add('Verificato');
    if (r.minBudget > 0) chips.add('Budget €${r.minBudget}+');
    return chips.map((c) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(color: AppTheme.surfaceCool, borderRadius: BorderRadius.circular(20)),
          child: Text(c, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.navy)),
        )).toList();
  }
}
