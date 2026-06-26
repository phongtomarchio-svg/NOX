import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/demo_data.dart';
import '../../models/category.dart';
import '../../models/event.dart';
import '../../widgets/animations.dart';
import '../../widgets/spot_image.dart';
import '../reservations/reservation_screen.dart';
import 'event_gallery.dart';
import 'reviews_section.dart';

/// Dettaglio spot: header immagine (Hero), info e azioni MVP.
class EventDetailScreen extends StatelessWidget {
  final NightEvent event;
  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final timeFmt = event.start != null ? DateFormat('EEE d MMM · HH:mm', 'it').format(event.start!) : '—';
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppTheme.bg,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),
            actions: [
              AnimatedBuilder(
                animation: AppState.I,
                builder: (_, __) {
                  final saved = AppState.I.isSaved(event.id);
                  return IconButton(
                    onPressed: () => AppState.I.toggleSaved(event.id),
                    icon: Icon(saved ? Icons.favorite : Icons.favorite_border,
                        color: saved ? AppTheme.rose : Colors.white),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(fit: StackFit.expand, children: [
                Hero(tag: 'spot-${event.id}', child: SpotImage(url: event.imageUrl, category: event.category)),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.black.withValues(alpha: 0.35), Colors.transparent, AppTheme.bg],
                      stops: const [0, 0.4, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 18, right: 18, bottom: 18,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.accent]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${event.category.emoji} ${event.category.label}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.white)),
                    ),
                    const SizedBox(height: 10),
                    Text(event.displayName,
                        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white, height: 1.05)),
                    if (event.subtitle.isNotEmpty)
                      Text(event.subtitle, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
                  ]),
                ),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    if (event.nightScore > 0) _stat('🔥 ${event.nightScore}', 'Night Score'),
                    if (event.rating > 0) _stat('⭐ ${event.rating.toStringAsFixed(1)}', 'Rating'),
                    _stat(event.priceLabel, 'Prezzo'),
                  ]),
                  const SizedBox(height: 16),
                  _CrowdCheckIn(eventId: event.id),
                  const SizedBox(height: 20),
                  _InfoRow(icon: Icons.access_time, label: 'Quando', value: timeFmt),
                  if (event.city.isNotEmpty)
                    _InfoRow(icon: Icons.location_city, label: 'Località', value: event.city),
                  _InfoRow(icon: Icons.signpost, label: 'Indirizzo', value: addressOf(event)),
                  if (event.musicType != null)
                    _InfoRow(icon: Icons.music_note, label: 'Musica', value: event.musicType!),
                  if (event.targetAge.isNotEmpty)
                    _InfoRow(icon: Icons.cake, label: 'Target età', value: event.targetAge),
                  if (event.spesa.isNotEmpty)
                    _InfoRow(icon: Icons.euro, label: 'Spesa media', value: event.spesa),
                  if (event.crowd.isNotEmpty)
                    _InfoRow(icon: Icons.groups, label: 'Affluenza attesa', value: '${event.crowd} persone'),
                  if (event.distanceLabel != null)
                    _InfoRow(icon: Icons.place, label: 'Distanza', value: event.distanceLabel!),
                  _InfoRow(
                    icon: event.prConfirmed ? Icons.verified : Icons.help_outline,
                    label: 'Stato',
                    value: event.prConfirmed ? 'Confermato dal PR' : 'Non confermato',
                  ),
                  if ((prOf(event.id) ?? AppState.I.eventPr(event.id)) != null)
                    _InfoRow(icon: Icons.badge, label: 'Serata aggiunta da',
                        value: 'PR ${prOf(event.id) ?? AppState.I.eventPr(event.id)}'),
                  const SizedBox(height: 20),
                  Row(children: [
                    _action(context, Icons.ios_share, 'Condividi', 'Link copiato negli appunti'),
                    _action(context, Icons.directions, 'Indicazioni', 'Apro le indicazioni…'),
                    _action(context, Icons.event, 'Calendario', 'Aggiunto al calendario'),
                  ]),
                  const SizedBox(height: 20),
                  const Divider(color: Color(0x14000000)),
                  const SizedBox(height: 14),
                  EventGallery(eventId: event.id),
                  const SizedBox(height: 22),
                  const Divider(color: Color(0x14000000)),
                  const SizedBox(height: 14),
                  ReviewsSection(eventId: event.id),
                  const SizedBox(height: 24),
                  // Azioni in base a cosa offre il locale (capabilities).
                  if (event.canSaltaFila) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context.push('/checkout', extra: event),
                        icon: const Icon(Icons.bolt),
                        label: const Text('Salta fila'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(children: [
                    Expanded(child: OutlinedButton.icon(
                      onPressed: () => _toast(context, 'Ti sei unito! 🎉'),
                      icon: const Icon(Icons.group_add), label: const Text('Unisciti'))),
                    if (event.canTavolo) ...[
                      const SizedBox(width: 12),
                      Expanded(child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ReservationScreen(event: event))),
                        icon: const Icon(Icons.table_bar), label: const Text('Tavolo'))),
                    ],
                  ]),
                  if (event.canPrive) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/prive/new', extra: event),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.rose,
                          side: const BorderSide(color: AppTheme.rose),
                        ),
                        icon: const Icon(Icons.celebration),
                        label: const Text('Crea un privé per questa serata'),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toast(BuildContext c, String m) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

  Widget _action(BuildContext context, IconData icon, String label, String msg) => Expanded(
        child: GestureDetector(
          onTap: () => _toast(context, msg),
          behavior: HitTestBehavior.opaque,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTheme.surfaceCool, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: AppTheme.primary, size: 22),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  Widget _stat(String value, String label) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: Decos.card(radius: R.md),
          child: Column(children: [
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
          ]),
        ),
      );
}

/// Affollamento "live" + check-in ("sono qui ora").
class _CrowdCheckIn extends StatelessWidget {
  final String eventId;
  const _CrowdCheckIn({required this.eventId});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.I,
      builder: (context, _) {
        final here = AppState.I.checkedIn == eventId;
        final level = (crowdLevel(eventId) + (here ? 6 : 0)).clamp(0, 100);
        final people = crowdPeople(eventId) + (here ? 1 : 0);
        final color = level >= 80 ? AppTheme.accent : level >= 55 ? AppTheme.amber : const Color(0xFF2BB673);
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: Decos.card(radius: R.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.local_fire_department, color: color, size: 20),
              const SizedBox(width: 6),
              const Text('Affollamento ora', style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(crowdLabel(level), style: TextStyle(color: color, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: level / 100, minHeight: 9,
                backgroundColor: AppTheme.surfaceHi, color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text('$people persone qui ora', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: here
                  ? FilledButton.icon(
                      onPressed: () => AppState.I.toggleCheckIn(eventId),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2BB673)),
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Sei qui ✓  ·  esci'))
                  : OutlinedButton.icon(
                      onPressed: () {
                        AppState.I.toggleCheckIn(eventId);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Check-in fatto! Sei nella lista di chi è qui 🎉'), behavior: SnackBarBehavior.floating));
                      },
                      icon: const Icon(Icons.place),
                      label: const Text('Sono qui · Check-in')),
            ),
          ]),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: AppTheme.textMuted)),
        const Spacer(),
        Flexible(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
