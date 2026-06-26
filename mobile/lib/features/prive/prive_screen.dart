import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../widgets/animations.dart';
import 'prive_data.dart';

/// Tutti i privé: creati dall'utente in cima + demo.
List<Prive> allPrives() => [...AppState.I.createdPrives, ...demoPrives];

/// Ritorna null se l'utente è idoneo, altrimenti il motivo del rifiuto.
String? ineligibleReason(PriveReq r) {
  final s = AppState.I;
  if (s.age < r.minAge) return 'Età minima ${r.minAge} anni';
  if (s.age > r.maxAge) return 'Età massima ${r.maxAge} anni';
  if (r.gender != null && s.gender != r.gender) {
    return 'Riservato a ${r.gender == 'F' ? 'ragazze' : 'ragazzi'}';
  }
  if (r.verified && !s.verified) return 'Serve profilo verificato';
  if (s.budget < r.minBudget) return 'Budget minimo €${r.minBudget}';
  return null;
}

class PriveScreen extends StatefulWidget {
  const PriveScreen({super.key});
  @override
  State<PriveScreen> createState() => _PriveScreenState();
}

class _PriveScreenState extends State<PriveScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AnimatedBuilder(
        animation: AppState.I,
        builder: (context, _) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Privé', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1)),
                  ShaderMask(
                    shaderCallback: (r) => const LinearGradient(colors: AppTheme.sunset).createShader(r),
                    child: const Text('esci con gente nuova',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  const SizedBox(height: 6),
                  const Text('Unisciti a serate private di sconosciuti che cercano compagnia. Entri solo se hai i requisiti.',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => context.push('/prive/new'),
                      icon: const Icon(Icons.add),
                      label: const Text('Crea il tuo privé'),
                    ),
                  ),
                ]),
              ),
            ),
            Builder(builder: (context) {
              final prives = allPrives();
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => FadeInUp(delayMs: i * 70, child: _PriveCard(
                      prive: prives[i],
                      reason: ineligibleReason(prives[i].req),
                      joined: AppState.I.joinedPrives.contains(prives[i].id),
                      onJoin: () => _onJoin(prives[i]),
                      onTap: () => context.push('/prive/detail', extra: prives[i].id),
                    )),
                    childCount: prives.length,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _onJoin(Prive p) {
    final reason = ineligibleReason(p.req);
    if (reason != null) {
      _toast('Non idoneo: $reason');
      return;
    }
    AppState.I.togglePrive(p.id);
    if (AppState.I.joinedPrives.contains(p.id)) {
      _toast('Richiesta inviata a ${p.host} 🎉');
    }
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));
}

class _PriveCard extends StatelessWidget {
  final Prive prive;
  final String? reason;
  final bool joined;
  final VoidCallback onJoin;
  final VoidCallback onTap;
  const _PriveCard({required this.prive, required this.reason, required this.joined, required this.onJoin, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final eligible = reason == null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
      margin: const EdgeInsets.only(bottom: Sp.md),
      decoration: Decos.card(),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header con barra gradiente
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: AppTheme.coralPink),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(prive.title,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 2),
                Text('${prive.venue} · ${prive.when}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
              ]),
            ),
            _spots(prive.spotsTaken, prive.spotsTotal),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.person, size: 16, color: AppTheme.textMuted),
              const SizedBox(width: 6),
              Text('Host: ${prive.host}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            ]),
            const SizedBox(height: 12),
            // Requisiti
            const Text('Requisiti', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: _reqChips(prive.req)),
            const SizedBox(height: 14),
            if (!eligible)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppTheme.rose.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  const Icon(Icons.lock, size: 15, color: AppTheme.rose),
                  const SizedBox(width: 6),
                  Expanded(child: Text(reason!, style: const TextStyle(color: AppTheme.rose, fontSize: 12, fontWeight: FontWeight.w600))),
                ]),
              ),
            SizedBox(
              width: double.infinity,
              child: joined
                  ? OutlinedButton.icon(
                      onPressed: onJoin,
                      icon: const Icon(Icons.check, color: AppTheme.primary),
                      label: const Text('Richiesta inviata'))
                  : FilledButton.icon(
                      onPressed: eligible ? onJoin : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: eligible ? AppTheme.primary : AppTheme.textMuted.withValues(alpha: 0.3),
                      ),
                      icon: Icon(eligible ? Icons.group_add : Icons.lock),
                      label: Text(eligible ? 'Richiedi di unirti' : 'Requisiti non soddisfatti')),
            ),
          ]),
        ),
      ]),
      ),
    );
  }

  List<Widget> _reqChips(PriveReq r) {
    final chips = <String>[];
    chips.add('${r.minAge}–${r.maxAge} anni');
    if (r.gender != null) chips.add(r.gender == 'F' ? 'Solo ragazze' : 'Solo ragazzi');
    if (r.verified) chips.add('Verificato');
    if (r.minBudget > 0) chips.add('Budget €${r.minBudget}+');
    return chips
        .map((c) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: AppTheme.surfaceCool, borderRadius: BorderRadius.circular(20)),
              child: Text(c, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.navy)),
            ))
        .toList();
  }

  Widget _spots(int taken, int total) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.event_seat, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text('$taken/$total', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
        ]),
      );
}
