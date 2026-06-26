import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../models/category.dart';
import '../../models/event.dart';
import '../../services/venue_scraper.dart';
import '../../widgets/animations.dart';
import '../../widgets/venue_event_card.dart';

/// Cerca eventi dai siti configurati (xceed.me, ticketsms ecc.).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';
  SpotCategory _cat = SpotCategory.tutti;
  bool _loading = false;
  String? _error;
  List<NightEvent> _results = [];

  @override
  void initState() {
    super.initState();
    final cached = AppState.I.siteEvents;
    if (cached.isNotEmpty) {
      _results = List.of(cached);
    } else {
      _fetch();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final city = AppState.I.city.name;
      final all = await VenueScraper.instance.fetchAll(city: city);
      AppState.I.setSiteEvents(all);
      if (!mounted) return;
      setState(() {
        _results = all;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  List<NightEvent> get _filtered {
    final q = _query.trim().toLowerCase();
    return _results.where((e) {
      if (_cat != SpotCategory.tutti && e.category != _cat) return false;
      if (q.isEmpty) return true;
      return e.title.toLowerCase().contains(q) ||
          e.venueName.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final venues = VenueScraper.trackedVenues
        .where(
            (v) => v.city.toLowerCase() == AppState.I.city.name.toLowerCase())
        .map((v) => v.name)
        .join(' · ');

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          // ── Barra ricerca ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            child: Row(children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(children: [
                    const Icon(Icons.search,
                        color: AppTheme.textMuted, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        autofocus: true,
                        cursorColor: AppTheme.primary,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: const InputDecoration(
                          hintText: 'Cerca eventi, locali…',
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() {
                          _ctrl.clear();
                          _query = '';
                        }),
                        child: const Icon(Icons.close,
                            color: AppTheme.textMuted, size: 18),
                      ),
                  ]),
                ),
              ),
            ]),
          ),

          // ── Info siti ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
            child: Row(children: [
              const Icon(Icons.language, size: 13, color: AppTheme.textMuted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(venues,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textMuted)),
              ),
              if (_loading)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppTheme.primary),
                )
              else
                GestureDetector(
                  onTap: _fetch,
                  child: const Icon(Icons.refresh,
                      size: 16, color: AppTheme.primary),
                ),
            ]),
          ),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              itemCount: SpotCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = SpotCategory.values[i];
                final sel = c == _cat;
                return GestureDetector(
                  onTap: () => setState(() => _cat = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: sel ? AppTheme.navy : AppTheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: sel
                            ? AppTheme.navy
                            : AppTheme.navy.withValues(alpha: 0.10),
                      ),
                    ),
                    child: Text(
                      '${c.emoji} ${c.label}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: sel ? Colors.white : AppTheme.navy,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1, color: Color(0x0A000000)),
          const SizedBox(height: 4),

          Expanded(child: _body(filtered)),
        ]),
      ),
    );
  }

  Widget _body(List<NightEvent> events) {
    if (_loading && _results.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(color: AppTheme.primary),
          SizedBox(height: 14),
          Text(
            'Scarico eventi dai siti…',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
        ]),
      );
    }

    if (_error != null && _results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🌐', style: TextStyle(fontSize: 42)),
            const SizedBox(height: 10),
            Text(_error!,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _fetch,
              icon: const Icon(Icons.refresh),
              label: const Text('Riprova'),
            ),
          ]),
        ),
      );
    }

    if (events.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('🔍', style: TextStyle(fontSize: 42)),
          SizedBox(height: 10),
          Text('Nessun risultato', style: TextStyle(color: AppTheme.textMuted)),
        ]),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
      itemCount: events.length,
      itemBuilder: (_, i) => FadeInUp(
        key: ValueKey(events[i].id),
        delayMs: i * 50,
        child: VenueEventCard(
          event: events[i],
          onTap: () => context.push('/event', extra: events[i]),
        ),
      ),
    );
  }
}
