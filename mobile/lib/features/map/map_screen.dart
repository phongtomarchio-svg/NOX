import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../models/category.dart';
import '../../models/event.dart';
import '../../services/events_service.dart';
import '../location/location_picker.dart';

/// Mappa in stile Glovo: base chiara, pin custom con icona categoria,
/// e carosello di schede in basso sincronizzato con la mappa.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _service = EventsService();
  final _map = MapController();
  final _pager = PageController(viewportFraction: 0.82);
  List<NightEvent> _events = [];
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    final c = AppState.I.city;
    _lastCity = c.name;
    _service
        .nearby(c.lat, c.lng)
        .then((e) => mounted ? setState(() => _events = e) : null)
        .catchError((_) => <NightEvent>[]);
    AppState.I.addListener(_onCity);
  }

  String _lastCity = '';
  int _lastCreated = 0;
  int _lastSiteCount = 0;

  void _onCity() {
    final c = AppState.I.city;
    final created = AppState.I.createdEvents.length;
    final siteCount = AppState.I.siteEvents.length;

    // Aggiorna anche quando arrivano nuovi eventi dai siti
    if (siteCount != _lastSiteCount) {
      _lastSiteCount = siteCount;
      setState(() {});
      return;
    }

    if (c.name == _lastCity && created == _lastCreated) return;
    _lastCreated = created;
    if (c.name == _lastCity) {
      setState(() {});
      return;
    }
    _lastCity = c.name;
    _lastSiteCount = siteCount;
    _selected = 0;
    _map.move(LatLng(c.lat, c.lng), 13);
    if (_pager.hasClients) _pager.jumpToPage(0);
    setState(() {});
  }

  @override
  void dispose() {
    AppState.I.removeListener(_onCity);
    _pager.dispose();
    super.dispose();
  }

  // Coordinate fisse per i venue catanesi
  static const Map<String, (double, double)> _venueCoords = {
    'afrobar': (37.4717168, 15.0836857),
    'bellatrix': (37.5333832, 15.1158807),
    'lua beach': (37.4875069, 15.0843519),
    'lido jolly': (37.4509874, 15.0861989),
    'le capannine': (37.4414394, 15.0871045),
    'villa bellini': (37.5110114, 15.0835021),
  };

  static const Map<String, (double, double)> _addressCoords = {
    'viale presidente kennedy, 47': (37.4717168, 15.0836857),
    'via acicastello, 40': (37.5333832, 15.1158807),
    'via acicastello, 38': (37.5333832, 15.1158807),
    'viale presidente kennedy, 1': (37.4875069, 15.0843519),
    'viale presidente kennedy, 85': (37.4509874, 15.0861989),
  };

  bool _matchesSelectedCity(NightEvent e, String selectedCity) {
    final city = selectedCity.toLowerCase().trim();
    final eventCity = e.city.toLowerCase().trim();
    if (eventCity == city) return true;
    if (eventCity.isNotEmpty &&
        (eventCity.contains(city) || city.contains(eventCity))) {
      return true;
    }
    final searchable = '${e.city} ${e.address} ${e.venueName}'.toLowerCase();
    return searchable.contains(city);
  }

  NightEvent _addCoordsToSiteEvent(NightEvent e) {
    if (e.lat != null) return e;
    final key = e.venueName.toLowerCase();
    for (final entry in _venueCoords.entries) {
      if (key.contains(entry.key)) {
        return NightEvent(
          id: e.id,
          title: e.title,
          venueName: e.venueName,
          category: e.category,
          eventType: e.eventType,
          musicType: e.musicType,
          priceMin: e.priceMin,
          priceMax: e.priceMax,
          nightScore: e.nightScore,
          rating: e.rating,
          prConfirmed: e.prConfirmed,
          imageUrl: e.imageUrl,
          start: e.start,
          lat: entry.value.$1,
          lng: entry.value.$2,
          distanceM: e.distanceM,
          city: e.city,
          targetAge: e.targetAge,
          ageBand: e.ageBand,
          spesa: e.spesa,
          crowd: e.crowd,
          address: e.address,
          externalLink: e.externalLink,
          dateText: e.dateText,
        );
      }
    }
    final addressKey = e.address.toLowerCase();
    for (final entry in _addressCoords.entries) {
      if (addressKey.contains(entry.key)) {
        return NightEvent(
          id: e.id,
          title: e.title,
          venueName: e.venueName,
          category: e.category,
          eventType: e.eventType,
          musicType: e.musicType,
          priceMin: e.priceMin,
          priceMax: e.priceMax,
          nightScore: e.nightScore,
          rating: e.rating,
          prConfirmed: e.prConfirmed,
          imageUrl: e.imageUrl,
          start: e.start,
          lat: entry.value.$1,
          lng: entry.value.$2,
          distanceM: e.distanceM,
          city: e.city,
          targetAge: e.targetAge,
          ageBand: e.ageBand,
          spesa: e.spesa,
          crowd: e.crowd,
          address: e.address,
          externalLink: e.externalLink,
          dateText: e.dateText,
        );
      }
    }
    final c = AppState.I.city;
    return NightEvent(
      id: e.id,
      title: e.title,
      venueName: e.venueName,
      category: e.category,
      eventType: e.eventType,
      imageUrl: e.imageUrl,
      start: e.start,
      lat: c.lat,
      lng: c.lng,
      city: e.city,
      address: e.address,
      nightScore: e.nightScore,
      prConfirmed: e.prConfirmed,
      externalLink: e.externalLink,
      dateText: e.dateText,
    );
  }

  List<NightEvent> get _spots {
    final city = AppState.I.city.name;
    final siteEvs = AppState.I.siteEvents
        .where((e) => _matchesSelectedCity(e, city))
        .map(_addCoordsToSiteEvent)
        .toList();
    final combined = [...AppState.I.createdEvents, ..._events, ...siteEvs];
    final seen = <String>{};
    return combined.where((e) {
      if (e.lat == null) return false;
      return seen.add('${e.lat}_${e.lng}_${e.venueName}');
    }).toList();
  }

  /// Usa coordinate reali senza offset per mantenere la posizione precisa.
  LatLng _pos(NightEvent e, int _) {
    return LatLng(e.lat!, e.lng!);
  }

  /// Alone "heat" per un locale: più caldo = più grande e rosso.
  CircleMarker _heatCircle(LatLng p, int level) {
    final color = level >= 80
        ? AppTheme.accent
        : level >= 55
            ? AppTheme.amber
            : const Color(0xFF2BB673);
    return CircleMarker(
      point: p,
      radius: 22 + level * 0.5,
      useRadiusInMeter: false,
      color: color.withValues(alpha: 0.22),
      borderColor: color.withValues(alpha: 0.4),
      borderStrokeWidth: 1,
    );
  }

  void _select(int i, List<NightEvent> spots) {
    if (i < 0 || i >= spots.length) return;
    setState(() => _selected = i);
    final p = _pos(spots[i], i);
    _map.move(LatLng(p.latitude - 0.006, p.longitude),
        15); // offset: pin sopra le card
    if (_pager.hasClients) {
      _pager.animateToPage(i, duration: Motion.base, curve: Motion.curve);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppState.I.city;
    final spots = _spots;
    if (_selected >= spots.length) _selected = 0;

    // Loading overlay se siteEvents non sono ancora arrivati
    if (!AppState.I.siteEventsLoaded && spots.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(color: AppTheme.primary),
          SizedBox(height: 14),
          Text('Scarico eventi…', style: TextStyle(color: AppTheme.textMuted)),
        ]),
      );
    }

    return Stack(
      children: [
        FlutterMap(
          key: ValueKey(c.name), // ricrea la mappa quando cambia città
          mapController: _map,
          options: MapOptions(
            initialCenter: LatLng(c.lat, c.lng),
            initialZoom: 13,
            interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          ),
          children: [
            TileLayer(
              // CartoDB Positron: base minimal, grigio chiarissimo ed essenziale.
              urlTemplate:
                  'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              fallbackUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'app.nightlife',
              retinaMode: false,
              panBuffer: 0,
            ),
            // Heat-map: aloni colorati in base all'affollamento del locale.
            CircleLayer(
              circles: [
                for (var i = 0; i < spots.length; i++)
                  _heatCircle(_pos(spots[i], i),
                      spots[i].id.startsWith('xceed_') ? 60 : 50),
              ],
            ),
            MarkerLayer(
              markers: [
                for (var i = 0; i < spots.length; i++)
                  Marker(
                    point: _pos(spots[i], i),
                    width: 96,
                    height: 64,
                    alignment: Alignment.topCenter,
                    child: _GlovoPin(
                      event: spots[i],
                      selected: i == _selected,
                      onTap: () => _select(i, spots),
                    ),
                  ),
              ],
            ),
          ],
        ),

        // Pillola città in alto
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                GestureDetector(
                  onTap: () => showLocationPicker(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 11),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(R.pill),
                      border: Border.all(
                          color: AppTheme.navy.withValues(alpha: 0.06)),
                      boxShadow: Shadows.medium,
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.place,
                          size: 18, color: AppTheme.primary),
                      const SizedBox(width: 6),
                      Text(c.name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const Icon(Icons.keyboard_arrow_down,
                          size: 18, color: AppTheme.textMuted),
                    ]),
                  ),
                ),
                const Spacer(),
                _round(Icons.my_location,
                    () => _map.move(LatLng(c.lat, c.lng), 14)),
              ]),
            ),
          ),
        ),

        // Carosello schede in basso (Glovo-style)
        if (spots.isNotEmpty)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 132,
                child: PageView.builder(
                  controller: _pager,
                  itemCount: spots.length,
                  onPageChanged: (i) => _select(i, spots),
                  itemBuilder: (_, i) => _SpotCard(
                    event: spots[i],
                    onTap: () => context.push('/event', extra: spots[i]),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _round(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.navy.withValues(alpha: 0.06)),
            boxShadow: Shadows.medium,
          ),
          child: Icon(icon, size: 20, color: AppTheme.navy),
        ),
      );
}

/// Pin custom stile Glovo: bolla bianca con emoji categoria + puntina.
class _GlovoPin extends StatelessWidget {
  final NightEvent event;
  final bool selected;
  final VoidCallback onTap;
  const _GlovoPin(
      {required this.event, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scale = selected ? 1.15 : 1.0;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: scale,
        duration: Motion.fast,
        curve: Motion.curve,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? AppTheme.primary : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: selected
                      ? AppTheme.primary
                      : AppTheme.navy.withValues(alpha: 0.08)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 6,
                    offset: Offset(0, 3))
              ],
            ),
            child: Text(event.category.emoji,
                style: const TextStyle(fontSize: 18)),
          ),
          // puntina
          Transform.translate(
            offset: const Offset(0, -2),
            child: CustomPaint(
                size: const Size(12, 7),
                painter: _PinTip(selected ? AppTheme.primary : Colors.white)),
          ),
        ]),
      ),
    );
  }
}

class _PinTip extends CustomPainter {
  final Color color;
  _PinTip(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_PinTip old) => old.color != color;
}

/// Scheda del carosello in basso.
class _SpotCard extends StatelessWidget {
  final NightEvent event;
  final VoidCallback onTap;
  const _SpotCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: Decos.card(radius: R.lg),
          clipBehavior: Clip.antiAlias,
          child: Row(children: [
            SizedBox(
              width: 116,
              height: double.infinity,
              child: event.imageUrl == null
                  ? Container(
                      color: AppTheme.surfaceHi,
                      child: Center(
                          child: Text(event.category.emoji,
                              style: const TextStyle(fontSize: 30))))
                  : Image.network(event.imageUrl!,
                      fit: BoxFit.cover,
                      cacheWidth: 240,
                      errorBuilder: (_, __, ___) => Container(
                          color: AppTheme.surfaceHi,
                          child: Center(
                              child: Text(event.category.emoji,
                                  style: const TextStyle(fontSize: 30))))),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: AppTheme.surfaceCool,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text(
                            '${event.category.emoji} ${event.category.label}',
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.navy)),
                      ),
                      const SizedBox(height: 6),
                      Text(event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(event.venueName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: AppTheme.textMuted, fontSize: 12)),
                      const SizedBox(height: 6),
                      Row(children: [
                        if (event.rating > 0) ...[
                          const Icon(Icons.star,
                              size: 14, color: Color(0xFFFBBF24)),
                          const SizedBox(width: 3),
                          Text(event.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 12)),
                          const SizedBox(width: 10),
                        ],
                        Text(event.priceLabel,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: AppTheme.primary)),
                      ]),
                    ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
