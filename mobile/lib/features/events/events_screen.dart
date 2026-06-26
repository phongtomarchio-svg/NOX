import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../models/category.dart';
import '../../models/event.dart';
import '../../services/events_service.dart';
import '../../widgets/animations.dart';
import '../../widgets/event_card.dart';
import '../../widgets/venue_event_card.dart';
import 'create_event_screen.dart';

/// Fasce d'età per segmentare gli eventi.
const kAgeBands = ['Tutte le età', '18-25', '22-30', '25-40'];

/// Mappa demo (spot base) evento→fascia d'età.
const _ageBandById = {
  '1': '18-25', '8': '18-25', '2': '18-25',
  '4': '22-30', '9': '22-30', '10': '22-30',
  '3': '25-40', '6': '25-40', '5': '25-40', '11': '25-40',
  '7': 'Tutte le età', '12': 'Tutte le età',
};
String ageBandOf(NightEvent e) => e.ageBand.isNotEmpty ? e.ageBand : (_ageBandById[e.id] ?? 'Tutte le età');
String targetAgeOf(NightEvent e) => e.targetAge.isNotEmpty ? e.targetAge : ageBandOf(e);
String whenOf(NightEvent e) {
  if (e.start != null && e.city.isNotEmpty) return DateFormat('d MMM', 'it').format(e.start!);
  return 'In programma';
}

/// Sezione Eventi: agenda filtrabile per quando, fascia d'età e categoria.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _service = EventsService();
  late Future<List<NightEvent>> _future;
  String _age = 'Tutte le età';
  SpotCategory _cat = SpotCategory.tutti;

  String _lastCity = '';
  int _lastCreated = 0;

  @override
  void initState() {
    super.initState();
    _future = _service.today();
    _lastCity = AppState.I.city.name;
    _lastCreated = AppState.I.createdEvents.length;
    AppState.I.addListener(_onState);
  }

  void _onState() {
    final c = AppState.I.city.name;
    final created = AppState.I.createdEvents.length;
    if ((c != _lastCity || created != _lastCreated) && mounted) {
      _lastCity = c;
      _lastCreated = created;
      setState(() {});
    }
  }

  @override
  void dispose() {
    AppState.I.removeListener(_onState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      _content(context),
      Positioned(
        right: 18, bottom: 18,
        child: FloatingActionButton.extended(
          onPressed: () => goPublishEvent(context),
          backgroundColor: AppTheme.navy,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.campaign),
          label: const Text('Pubblica serata'),
        ),
      ),
    ]);
  }

  Widget _content(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: FutureBuilder<List<NightEvent>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }
          final city = AppState.I.city.name;
          final siteEvs = AppState.I.siteEvents
              .where((e) => e.city.toLowerCase() == city.toLowerCase())
              .toList();
          final combined = [...AppState.I.createdEvents, ...siteEvs];
          final seen = <String>{};
          final all = combined.where((e) => seen.add(e.id)).toList();
          final list = all.where((e) {
            if (_age != 'Tutte le età' && ageBandOf(e) != _age) return false;
            if (_cat != SpotCategory.tutti && e.category != _cat) return false;
            return true;
          }).toList()
            ..sort((a, b) => (a.start ?? DateTime(2100)).compareTo(b.start ?? DateTime(2100)));

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Eventi', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1)),
                    ShaderMask(
                      shaderCallback: (r) => const LinearGradient(colors: AppTheme.sunset).createShader(r),
                      child: const Text('scegli la tua vibe',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.place, size: 15, color: AppTheme.primary),
                      const SizedBox(width: 4),
                      Text(city, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.navy)),
                    ]),
                  ]),
                ),
              ),
              // Età
              SliverToBoxAdapter(child: _filterRow('Età', kAgeBands, _age, (v) => setState(() => _age = v), icon: '🎂')),
              // Categoria
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
                    itemCount: SpotCategory.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final c = SpotCategory.values[i];
                      final sel = c == _cat;
                      return _chip('${c.emoji} ${c.label}', sel, () => setState(() => _cat = c));
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
                  child: Text('${list.length} eventi trovati',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textMuted)),
                ),
              ),
              if (list.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 50),
                    child: Center(child: Text('Nessun evento con questi filtri', style: TextStyle(color: AppTheme.textMuted))),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => FadeInUp(
                        key: ValueKey('$_age-${list[i].id}'),
                        delayMs: i * 60,
                        child: list[i].id.startsWith('xceed_')
            ? VenueEventCard(event: list[i], onTap: () => context.push('/event', extra: list[i]))
            : _EventRow(event: list[i]),
                      ),
                      childCount: list.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterRow(String label, List<String> options, String selected, ValueChanged<String> onTap, {String? icon}) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
          child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textMuted)),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: options.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => _chip(
                icon != null && options[i] != 'Tutte le età' ? '$icon ${options[i]}' : options[i],
                options[i] == selected,
                () => onTap(options[i])),
          ),
        ),
      ]),
    );
  }

  Widget _chip(String text, bool sel, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.curve,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: sel ? AppTheme.navy : AppTheme.surface,
            borderRadius: BorderRadius.circular(R.pill),
            border: Border.all(color: sel ? AppTheme.navy : AppTheme.navy.withValues(alpha: 0.10)),
          ),
          child: Text(text,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: sel ? FontWeight.w700 : FontWeight.w600,
                  color: sel ? Colors.white : AppTheme.navy.withValues(alpha: 0.7))),
        ),
      );
}

/// Card evento con badge target età, data e affluenza.
class _EventRow extends StatelessWidget {
  final NightEvent event;
  const _EventRow({required this.event});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          _pill('🎂 ${targetAgeOf(event)}'),
          if (event.start != null && event.city.isNotEmpty) _pill('📅 ${whenOf(event)}'),
          if (event.crowd.isNotEmpty) _pill('👥 ${event.crowd}'),
          if (event.spesa.isNotEmpty) _pill('💶 ${event.spesa}'),
        ]),
      ),
      EventCard(event: event, onTap: () => context.push('/event', extra: event)),
    ]);
  }

  Widget _pill(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: AppTheme.surfaceCool, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: const TextStyle(color: AppTheme.navy, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}
