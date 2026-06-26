import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../models/category.dart';
import '../../models/event.dart';
import '../../services/events_service.dart';
import '../../widgets/animations.dart';
import '../../widgets/spot_image.dart';
import '../chat/chat_data.dart';
import '../location/location_picker.dart';

/// Home "Dove andiamo stasera?": header animato, carosello in evidenza,
/// filtri per categoria e lista animata.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = EventsService();
  late Future<List<NightEvent>> _future;

  String _lastCity = '';
  int _lastCreated = 0;
  int _lastSiteCount = 0;

  @override
  void initState() {
    super.initState();
    _future = _service.today();
    _lastCity = AppState.I.city.name;
    _lastCreated = AppState.I.createdEvents.length;
    _lastSiteCount = AppState.I.siteEvents.length;
    AppState.I.addListener(_onState);
  }

  // Rebuild su cambio città o nuova serata pubblicata (non a ogni like/commento).
  void _onState() {
    final c = AppState.I.city.name;
    final created = AppState.I.createdEvents.length;
    final siteCount = AppState.I.siteEvents.length;
    if ((c != _lastCity ||
            created != _lastCreated ||
            siteCount != _lastSiteCount) &&
        mounted) {
      _lastCity = c;
      _lastCreated = created;
      _lastSiteCount = siteCount;
      setState(() {});
    }
  }

  @override
  void dispose() {
    AppState.I.removeListener(_onState);
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _future = _service.today());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: FutureBuilder<List<NightEvent>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppTheme.primary));
          }
          if (snap.hasError) {
            return _ErrorView(
                message: snap.error.toString(), onRetry: _refresh);
          }
          final city = AppState.I.city.name;
          final raw = <NightEvent>[
            ...AppState.I.createdEvents,
            ...AppState.I.siteEvents,
            ...(snap.data ?? const []),
          ];
          final all = _buildFeedEvents(raw, city);
          final stories = _buildStories(all);
          final liveNow = _buildLive(all);
          final reels = all.take(8).toList();

          return RefreshIndicator(
            onRefresh: _refresh,
            color: AppTheme.primary,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                    child: _instaTopBar(context, city, all.length)),
                SliverToBoxAdapter(child: _InstaStoriesRow(items: stories)),
                SliverToBoxAdapter(child: _InstaLiveRow(items: liveNow)),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(18, 10, 18, 8),
                    child: Row(
                      children: [
                        Icon(Icons.play_circle_fill,
                            color: AppTheme.primary, size: 20),
                        SizedBox(width: 8),
                        Text('Reel della notte',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 340,
                    child: PageView.builder(
                      controller: PageController(viewportFraction: 0.88),
                      itemCount: reels.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _InstaReelCard(
                          event: reels[i],
                          viewer: demoPeople[i % demoPeople.length],
                          onTap: () => context.push('/event', extra: reels[i]),
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(18, 14, 18, 10),
                    child: Row(
                      children: [
                        Icon(Icons.grid_view_rounded,
                            color: AppTheme.primary, size: 18),
                        SizedBox(width: 8),
                        Text('Post',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
                if (all.isEmpty)
                  const SliverToBoxAdapter(child: _EmptyCategory())
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => FadeInUp(
                          key: ValueKey('post-${all[i].id}'),
                          delayMs: i * 60,
                          child: _InstaPostCard(
                            event: all[i],
                            author: demoPeople[i % demoPeople.length],
                            onOpen: () => context.push('/event', extra: all[i]),
                          ),
                        ),
                        childCount: all.length,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<NightEvent> _buildFeedEvents(List<NightEvent> source, String city) {
    final cityKey = city.toLowerCase();
    final filtered = source.where((e) {
      if (e.city.isEmpty) return true;
      final c = e.city.toLowerCase();
      return c == cityKey || c.contains(cityKey) || cityKey.contains(c);
    }).toList();
    final seen = <String>{};
    final unique = filtered.where((e) {
      final key =
          '${e.title.toLowerCase()}|${e.venueName.toLowerCase()}|${e.start?.millisecondsSinceEpoch ?? 0}';
      return seen.add(key);
    }).toList()
      ..sort((a, b) {
        if (a.start == null && b.start == null) return 0;
        if (a.start == null) return 1;
        if (b.start == null) return -1;
        return a.start!.compareTo(b.start!);
      });
    return unique;
  }

  List<_StorySeed> _buildStories(List<NightEvent> events) {
    if (events.isEmpty) return const [];
    final users = demoPeople.take(12).toList();
    return List.generate(users.length, (i) {
      final ev = events[i % events.length];
      return _StorySeed(users[i], ev);
    });
  }

  List<_LiveSeed> _buildLive(List<NightEvent> events) {
    final online = demoPeople.where((p) => p.online).toList();
    if (events.isEmpty || online.isEmpty) return const [];
    final size = online.length < events.length ? online.length : events.length;
    return List.generate(size, (i) => _LiveSeed(online[i], events[i]));
  }

  Widget _instaTopBar(BuildContext context, String city, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            GestureDetector(
              onTap: () => showLocationPicker(context),
              behavior: HitTestBehavior.opaque,
              child: AnimatedBuilder(
                animation: AppState.I,
                builder: (_, __) => Row(children: [
                  const Text('📍 ', style: TextStyle(fontSize: 13)),
                  Text(AppState.I.city.name,
                      style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const Icon(Icons.keyboard_arrow_down,
                      size: 18, color: AppTheme.textMuted),
                ]),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => context.push('/chats'),
              child: Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.chat_bubble_outline,
                    size: 20, color: AppTheme.navy),
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/notifications'),
              child: AnimatedBuilder(
                animation: AppState.I,
                builder: (context, _) => Stack(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.notifications_none,
                        size: 20, color: AppTheme.navy),
                  ),
                  if (AppState.I.unread > 0)
                    Positioned(
                      right: 2,
                      top: 2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        decoration: const BoxDecoration(
                            color: AppTheme.accent, shape: BoxShape.circle),
                        child: Text('${AppState.I.unread}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w900)),
                      ),
                    ),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Text('nightlife • $city',
              style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1)),
          const SizedBox(height: 2),
          Row(
            children: [
              const Text('Stasera',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.navy,
                      height: 1)),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceCool,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text('$count post',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy)),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _StorySeed {
  final ChatPerson person;
  final NightEvent event;
  const _StorySeed(this.person, this.event);
}

class _LiveSeed {
  final ChatPerson person;
  final NightEvent event;
  const _LiveSeed(this.person, this.event);
}

class _InstaStoriesRow extends StatelessWidget {
  final List<_StorySeed> items;
  const _InstaStoriesRow({required this.items});
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 108,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final item = items[i];
            return GestureDetector(
              onTap: () => context.push('/event', extra: item.event),
              child: SizedBox(
                width: 74,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: AppTheme.sunset),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: CircleAvatar(
                        radius: 29,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 27,
                          backgroundImage: NetworkImage(item.person.photo),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('@${item.person.nick}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InstaLiveRow extends StatelessWidget {
  final List<_LiveSeed> items;
  const _InstaLiveRow({required this.items});
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 126,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          scrollDirection: Axis.horizontal,
          itemCount: items.length > 8 ? 8 : items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) {
            final item = items[i];
            return GestureDetector(
              onTap: () => context.push('/event', extra: item.event),
              child: Container(
                width: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: AppTheme.sunset),
                  boxShadow: Shadows.soft,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.red.shade600,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text('LIVE',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900)),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.person.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(item.event.venueName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InstaReelCard extends StatelessWidget {
  final NightEvent event;
  final ChatPerson viewer;
  final VoidCallback onTap;
  const _InstaReelCard(
      {required this.event, required this.viewer, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: Shadows.medium,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SpotImage(url: event.imageUrl, category: event.category),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.75),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              top: 14,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundImage: NetworkImage(viewer.photo),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('@${viewer.nick}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                  const Icon(Icons.more_horiz, color: Colors.white),
                ],
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.05)),
                  const SizedBox(height: 4),
                  Text('${event.venueName} • ${event.category.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstaPostCard extends StatelessWidget {
  final NightEvent event;
  final ChatPerson author;
  final VoidCallback onOpen;
  const _InstaPostCard(
      {required this.event, required this.author, required this.onOpen});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: Decos.card(radius: R.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            dense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            leading: CircleAvatar(backgroundImage: NetworkImage(author.photo)),
            title: Text('@${author.nick}',
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: Text(event.venueName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.more_horiz),
            onTap: onOpen,
          ),
          SizedBox(
            height: 280,
            width: double.infinity,
            child: SpotImage(url: event.imageUrl, category: event.category),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                Icon(Icons.favorite_border),
                SizedBox(width: 12),
                Icon(Icons.chat_bubble_outline),
                SizedBox(width: 12),
                Icon(Icons.send_outlined),
                Spacer(),
                Icon(Icons.bookmark_border),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: Text(
              '${author.name} sta seguendo ${event.title} ${event.category.emoji}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              event.address.isNotEmpty ? event.address : event.venueName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Stasera escono": persone + il locale dove vanno stasera (FOMO) → unisciti.
class _FriendsTonight extends StatelessWidget {
  final List<NightEvent> events;
  const _FriendsTonight({required this.events});
  @override
  Widget build(BuildContext context) {
    const night = {
      SpotCategory.serata,
      SpotCategory.concerto,
      SpotCategory.aperitivo,
      SpotCategory.beach,
      SpotCategory.barca
    };
    final spots = events.where((e) => night.contains(e.category)).toList();
    if (spots.isEmpty) return const SizedBox.shrink();
    final n =
        spots.length < demoPeople.length ? spots.length : demoPeople.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        child: Row(children: [
          const Text('🌙 Stasera escono',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const Spacer(),
          Text('${demoPeople.where((p) => p.online).length} online',
              style: const TextStyle(
                  color: Color(0xFF2BB673),
                  fontWeight: FontWeight.w700,
                  fontSize: 12)),
        ]),
      ),
      SizedBox(
        height: 152,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          itemCount: n,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final p = demoPeople[i];
            final e = spots[i % spots.length];
            return Container(
              width: 200,
              decoration: Decos.card(),
              clipBehavior: Clip.antiAlias,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                      child: Row(children: [
                        Stack(children: [
                          ClipOval(
                              child: Image.network(p.photo,
                                  width: 38,
                                  height: 38,
                                  fit: BoxFit.cover,
                                  cacheWidth: 76,
                                  errorBuilder: (_, __, ___) => Container(
                                      width: 38,
                                      height: 38,
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                              colors: AppTheme.coralPink),
                                          shape: BoxShape.circle),
                                      child: Text(p.emoji)))),
                          if (p.online)
                            Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                        color: const Color(0xFF2BB673),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: AppTheme.surface,
                                            width: 2)))),
                        ]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                                const Text('va a',
                                    style: TextStyle(
                                        color: AppTheme.textMuted,
                                        fontSize: 11)),
                              ]),
                        ),
                      ]),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.push('/event', extra: e),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(children: [
                            Text(e.category.emoji),
                            const SizedBox(width: 6),
                            Expanded(
                                child: Text(e.venueName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: AppTheme.navy))),
                          ]),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => _showMeetup(context, p, e),
                          style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              minimumSize: const Size(0, 36)),
                          child: const Text('Unisciti',
                              style: TextStyle(fontSize: 13)),
                        ),
                      ),
                    ),
                  ]),
            );
          },
        ),
      ),
      const SizedBox(height: 18),
    ]);
  }
}

/// Scheda dell'incontro: locale, posizione, chi c'è, info + conferma.
void _showMeetup(BuildContext context, ChatPerson p, NightEvent e) {
  final place = e.city.isNotEmpty ? e.city : AppState.I.city.name;
  final timeLabel = e.start != null
      ? 'Stasera · ${e.start!.hour.toString().padLeft(2, '0')}:${e.start!.minute.toString().padLeft(2, '0')}'
      : 'Stasera';
  showModalBottomSheet(
    context: context,
    backgroundColor: AppTheme.bg,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (ctx) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                            color: AppTheme.surfaceHi,
                            borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 14),
                // Foto locale
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(fit: StackFit.expand, children: [
                      if (e.imageUrl != null)
                        Image.network(e.imageUrl!,
                            fit: BoxFit.cover,
                            cacheWidth: 700,
                            errorBuilder: (_, __, ___) =>
                                Container(color: AppTheme.surfaceHi))
                      else
                        Container(color: AppTheme.surfaceHi),
                      const DecoratedBox(
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                            Colors.transparent,
                            Color(0xCC000000)
                          ],
                                  stops: [
                            0.4,
                            1
                          ]))),
                      Positioned(
                          left: 14,
                          right: 14,
                          bottom: 12,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${e.category.emoji} ${e.title}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800)),
                                Text(e.venueName,
                                    style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                        fontSize: 13)),
                              ])),
                    ]),
                  ),
                ),
                const SizedBox(height: 16),
                // Chi c'è
                const Text('Chi ci sarà',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: Decos.card(radius: R.md),
                  child: Row(children: [
                    ClipOval(
                        child: Image.network(p.photo,
                            width: 46,
                            height: 46,
                            fit: BoxFit.cover,
                            cacheWidth: 92,
                            errorBuilder: (_, __, ___) => Container(
                                width: 46,
                                height: 46,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                        colors: AppTheme.coralPink),
                                    shape: BoxShape.circle),
                                child: Text(p.emoji,
                                    style: const TextStyle(fontSize: 22))))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('${p.name}, ${p.age}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          Text(
                              p.online
                                  ? '🟢 online · ${p.distanceLabel} da te'
                                  : '${p.distanceLabel} da te',
                              style: const TextStyle(
                                  color: AppTheme.textMuted, fontSize: 12)),
                        ])),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.push('/person', extra: p.id);
                      },
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8)),
                      child: const Text('Profilo'),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                // Info locale
                const Text('Il locale',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 10),
                _meetInfo(Icons.place, 'Indirizzo',
                    e.address.isNotEmpty ? e.address : e.city),
                _meetInfo(Icons.location_city, 'Località', place),
                _meetInfo(Icons.access_time, 'Quando', timeLabel),
                if (e.musicType != null)
                  _meetInfo(Icons.music_note, 'Musica', e.musicType!),
                _meetInfo(Icons.euro, 'Prezzo', e.priceLabel),
                if (e.rating > 0)
                  _meetInfo(Icons.star, 'Valutazione',
                      '${e.rating.toStringAsFixed(1)} / 5'),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.push('/event', extra: e);
                          },
                          icon: const Icon(Icons.info_outline),
                          label: const Text('Vedi locale'))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: () => ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(
                                  content: Text('Apro le indicazioni…'),
                                  behavior: SnackBarBehavior.floating)),
                          icon: const Icon(Icons.directions),
                          label: const Text('Indicazioni'))),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.push('/chat', extra: p.id);
                          },
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: Text('Scrivi a ${p.name}'))),
                ]),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      AppState.I.pushNotif('Esci con ${p.name}',
                          'Vi vedete a ${e.venueName} · $timeLabel',
                          emoji: '🌙');
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                              'Ti sei unito a ${p.name} a ${e.venueName} 🎉'),
                          behavior: SnackBarBehavior.floating));
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Conferma e unisciti'),
                  ),
                ),
              ]),
        ),
      ),
    ),
  );
}

Widget _meetInfo(IconData icon, String label, String value) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(13),
      decoration: Decos.card(radius: R.md),
      child: Row(children: [
        Icon(icon, size: 19, color: AppTheme.primary),
        const SizedBox(width: 12),
        Text(label,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
        const Spacer(),
        Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
    );

/// Banner d'ingresso al feed verticale "Live stasera".
class _LiveBanner extends StatelessWidget {
  const _LiveBanner();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: PressableScale(
        onTap: () => context.push('/live'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF1A1030), Color(0xFF6E1E3A)]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: Shadows.medium,
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.play_circle_fill,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20)),
                        child: const Text('LIVE',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                                letterSpacing: 1)),
                      ),
                      const SizedBox(width: 8),
                      const Text('Stasera',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16)),
                    ]),
                    const SizedBox(height: 4),
                    Text(
                        'Guarda cosa sta succedendo adesso a ${AppState.I.city.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13)),
                  ]),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}

/// Striscia orizzontale "Persone vicino a te" (ordinate per distanza) → apre la chat.
class _NearbyPeopleStrip extends StatelessWidget {
  const _NearbyPeopleStrip();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
          child: Row(children: [
            const Text('💬 Persone vicino a te',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const Spacer(),
            GestureDetector(
              onTap: () => context.push('/chats'),
              child: const Text('Vedi tutte',
                  style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
            ),
          ]),
        ),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: demoPeople.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final p = demoPeople[i];
              return PressableScale(
                onTap: () => context.push('/chat', extra: p.id),
                child: SizedBox(
                  width: 64,
                  child: Column(children: [
                    Stack(children: [
                      Container(
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: AppTheme.coralPink),
                          shape: BoxShape.circle,
                        ),
                        child:
                            Text(p.emoji, style: const TextStyle(fontSize: 30)),
                      ),
                      if (p.online)
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2BB673),
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: AppTheme.bg, width: 2.5),
                            ),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 5),
                    Text(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Text(p.distanceLabel,
                        style: const TextStyle(
                            fontSize: 10, color: AppTheme.textMuted)),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.colors,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final accent = colors.first;
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        child: Column(children: [
          Container(
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.navy.withValues(alpha: 0.06)),
              boxShadow: Shadows.soft,
            ),
            child: Icon(icon, color: accent, size: 24),
          ),
          const SizedBox(height: 7),
          Text(label,
              style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.navy)),
        ]),
      ),
    );
  }
}

class _EmptyCategory extends StatelessWidget {
  const _EmptyCategory();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 50),
      child: Center(
        child: Column(children: [
          Text('🤷', style: TextStyle(fontSize: 40)),
          SizedBox(height: 10),
          Text('Niente in questa categoria stasera',
              style: TextStyle(color: AppTheme.textMuted)),
        ]),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  const _ErrorView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      const SizedBox(height: 120),
      const Icon(Icons.cloud_off, size: 48, color: AppTheme.textMuted),
      const SizedBox(height: 12),
      Center(
          child: Text('Backend non raggiungibile\n$message',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textMuted))),
      const SizedBox(height: 16),
      Center(
          child:
              FilledButton(onPressed: onRetry, child: const Text('Riprova'))),
    ]);
  }
}
